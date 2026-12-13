// Landing con alta, sin dependencias (Node 26: TypeScript, node:http y node:sqlite).
// Sirve public/ y guarda las altas en SQLite. En laaabs-2 corre como el servicio "landing" de compose.yaml.
//   POST /api/alta  → crea o actualiza un alta (por email)
//   GET  /api/stats → recuentos agregados (sin datos personales)
// Variables: PORT (8788), LANDING_DB (web/landing/altas.db).
import { createServer, type IncomingMessage, type ServerResponse } from "node:http";
import { DatabaseSync } from "node:sqlite";
import { readFileSync } from "node:fs";
import { readFile, stat } from "node:fs/promises";
import { fileURLToPath } from "node:url";
import path from "node:path";
import { crearAdmin } from "./admin.ts";

const PUERTO = Number(process.env.PORT ?? 8788);
const PUBLIC = fileURLToPath(new URL("./public/", import.meta.url));
const RUTA_DB = process.env.LANDING_DB ?? fileURLToPath(new URL("./altas.db", import.meta.url));

const db = new DatabaseSync(RUTA_DB);
db.exec("PRAGMA journal_mode = WAL");
db.exec(readFileSync(new URL("./schema.sql", import.meta.url), "utf8"));

// Existing waitlists predate the community question.
if (!db.prepare("SELECT 1 FROM pragma_table_info('altas') WHERE name = 'comunidad'").get()) {
  db.exec("ALTER TABLE altas ADD COLUMN comunidad TEXT");
}

const ROLES = new Set(["profesional", "local", "eventos"]);
const PRO = new Set(["si", "quiza", "no"]);
const EMAIL = /^[^\s@]+@[^\s@]+\.[^\s@]{2,}$/;
const MAX_CUERPO = 16_384;
// Enlaces cortos por origen: kithbynova.com/n lleva a la waitlist con ?src=n, que se guarda en altas.origen.
const ORIGENES = new Set(["n", "cc", "ex", "st"]); // Nova, Claude Community, Exponential, st

const TIPOS: Record<string, string> = {
  ".html": "text/html; charset=utf-8", ".css": "text/css; charset=utf-8", ".js": "text/javascript; charset=utf-8",
  ".json": "application/json", ".svg": "image/svg+xml", ".png": "image/png", ".jpg": "image/jpeg",
  ".webp": "image/webp", ".ico": "image/x-icon", ".woff2": "font/woff2", ".txt": "text/plain; charset=utf-8",
};

const json = (res: ServerResponse, data: unknown, status = 200) => {
  res.writeHead(status, { "content-type": "application/json; charset=utf-8", "cache-control": "no-store" });
  res.end(JSON.stringify(data));
};
const texto = (v: unknown, max: number) => (typeof v === "string" ? v.trim().slice(0, max) : "");

async function leerJSON(req: IncomingMessage): Promise<Record<string, unknown> | null> {
  let total = 0;
  const trozos: Buffer[] = [];
  for await (const t of req) {
    total += (t as Buffer).length;
    if (total > MAX_CUERPO) return null;
    trozos.push(t as Buffer);
  }
  try {
    const v = JSON.parse(Buffer.concat(trozos).toString("utf8"));
    return v && typeof v === "object" && !Array.isArray(v) ? v : null;
  } catch {
    return null;
  }
}

const insertar = db.prepare(
  `INSERT INTO altas (email, nombre, rol, ciudad, busca, ofrece, pro, origen, comunidad)
   VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)
   ON CONFLICT(email) DO UPDATE SET
     nombre = excluded.nombre, rol = excluded.rol, ciudad = excluded.ciudad, busca = excluded.busca,
     ofrece = excluded.ofrece, pro = excluded.pro,
     comunidad = COALESCE(excluded.comunidad, altas.comunidad), actualizado = datetime('now')`,
);

async function alta(req: IncomingMessage, res: ServerResponse) {
  const body = await leerJSON(req);
  if (!body) return json(res, { ok: false, error: "JSON no válido" }, 400);
  // Honeypot: los bots rellenan el campo oculto. Respondemos ok sin guardar.
  if (texto(body.web, 200)) return json(res, { ok: true });

  const email = texto(body.email, 200).toLowerCase();
  const nombre = texto(body.nombre, 80);
  const rol = texto(body.rol, 20) || "profesional";
  const pro = texto(body.pro, 10);
  if (!EMAIL.test(email)) return json(res, { ok: false, error: "Revisa el email" }, 400);
  if (!nombre) return json(res, { ok: false, error: "Falta tu nombre" }, 400);
  if (!ROLES.has(rol)) return json(res, { ok: false, error: "Rol no válido" }, 400);
  if (pro && !PRO.has(pro)) return json(res, { ok: false, error: "Respuesta no válida" }, 400);
  if (body.acepto !== true) return json(res, { ok: false, error: "Necesitamos tu consentimiento" }, 400);

  const comunidad = texto(body.comunidad, 100);
  if (body.comunidad !== undefined && !comunidad) return json(res, { ok: false, error: "Indica tu comunidad" }, 400);
  insertar.run(email, nombre, rol, texto(body.ciudad, 80), texto(body.busca, 500), texto(body.ofrece, 500),
    pro || null, texto(body.origen, 40) || null, comunidad || null);
  json(res, { ok: true });
}

const consultaStats = db.prepare(
  `SELECT COUNT(*) AS altas, SUM(rol = 'profesional') AS profesionales, SUM(rol = 'local') AS locales,
          SUM(rol = 'eventos') AS eventos, SUM(pro = 'si') AS pro_si, SUM(pro = 'quiza') AS pro_quiza
   FROM altas`,
);

function stats(res: ServerResponse) {
  const fila = consultaStats.get() as Record<string, number | null>;
  const out: Record<string, number> = {};
  for (const [k, v] of Object.entries(fila)) out[k] = Number(v ?? 0);
  json(res, out);
}

async function estatico(pathname: string, res: ServerResponse, soloCabeceras: boolean) {
  let ruta = path.join(PUBLIC, decodeURIComponent(pathname));
  if (!ruta.startsWith(PUBLIC)) return json(res, { ok: false, error: "No encontrado" }, 404);
  try {
    if ((await stat(ruta)).isDirectory()) {
      if (!pathname.endsWith("/")) {
        res.writeHead(301, { location: `${pathname}/` });
        return res.end();
      }
      ruta = path.join(ruta, "index.html");
    }
    const datos = await readFile(ruta);
    res.writeHead(200, {
      "content-type": TIPOS[path.extname(ruta)] ?? "application/octet-stream",
      "cache-control": ruta.endsWith(".html") ? "no-cache" : "public, max-age=3600",
    });
    res.end(soloCabeceras ? undefined : datos);
  } catch {
    res.writeHead(404, { "content-type": "text/plain; charset=utf-8" });
    res.end("No encontrado");
  }
}

const admin = crearAdmin(db, process.env.LANDING_ADMIN_CLAVE ?? "");

const servidor = createServer(async (req, res) => {
  try {
    const { pathname } = new URL(req.url ?? "/", "http://landing");
    if (pathname === "/api/alta" && req.method === "POST") return await alta(req, res);
    if (pathname === "/api/stats" && req.method === "GET") return stats(res);
    if (pathname === "/salud") return json(res, { ok: true });
    if (admin(req, res, pathname)) return;
    if (pathname.startsWith("/api/")) return json(res, { ok: false, error: "No encontrado" }, 404);
    const corto = pathname.replace(/^\/|\/$/g, "").toLowerCase();
    if (ORIGENES.has(corto)) {
      res.writeHead(302, { location: `/mezcla/?src=${corto}`, "cache-control": "no-store" });
      return res.end();
    }
    if (req.method !== "GET" && req.method !== "HEAD") return json(res, { ok: false, error: "Método no permitido" }, 405);
    await estatico(pathname, res, req.method === "HEAD");
  } catch (e) {
    console.error(e);
    if (!res.headersSent) json(res, { ok: false, error: "Error del servidor, prueba otra vez" }, 500);
  }
});

servidor.listen(PUERTO, process.env.LANDING_HOST, () => console.log(`Landing en http://localhost:${PUERTO} (altas en ${RUTA_DB})`));
const parar = () => servidor.close(() => { db.close(); process.exit(0); });
process.on("SIGINT", parar);
process.on("SIGTERM", parar);
