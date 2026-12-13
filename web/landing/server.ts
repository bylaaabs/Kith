// Landing con alta, sin dependencias (Node 26: TypeScript, node:http y node:sqlite).
// Sirve public/ y guarda las altas en SQLite. En laaabs-2 corre como el servicio "landing" de compose.yaml.
//   POST /api/alta  → crea o actualiza un alta (por email)
//   GET  /api/stats → recuentos agregados (sin datos personales)
//   POST /api/evento → suma una visita o una apertura del formulario (sin datos personales ni cookies)
//   GET  /panel/ → página privada de la waitlist (gráficas, tabla y CSV) con LANDING_ADMIN_CLAVE; /admin/altas redirige aquí
// Variables: PORT (8788), LANDING_DB (web/landing/altas.db), LANDING_ADMIN_CLAVE (opcional: sin ella no hay panel ni admin).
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
// Comunidad de cada enlace corto: si el alta no trae utm_source, la comunidad sale del origen.
const COMUNIDAD_DE: Record<string, string> = { n: "Nova", cc: "Claude Community", ex: "Exponential", st: "Start", oai: "OpenAI" };
const ORIGENES = new Set(Object.keys(COMUNIDAD_DE));
// Las altas antiguas sin comunidad la toman de su origen, para que el panel la pueda contar.
{
  const rellenar = db.prepare("UPDATE altas SET comunidad = ? WHERE comunidad IS NULL AND origen = ?");
  for (const [origen, comunidad] of Object.entries(COMUNIDAD_DE)) rellenar.run(comunidad, origen);
}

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

const existe = db.prepare("SELECT 1 FROM altas WHERE email = ?");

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
  const nuevo = !existe.get(email);
  const origen = texto(body.origen, 40);
  insertar.run(email, nombre, rol, texto(body.ciudad, 80), texto(body.busca, 500), texto(body.ofrece, 500),
    pro || null, origen || null, comunidad || COMUNIDAD_DE[origen.toLowerCase()] || null);
  json(res, { ok: true, nuevo });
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

// Origen normalizado: corto, en minúsculas y sin caracteres raros, para que no entre texto libre en los contadores.
const origenLimpio = (v: unknown) => {
  const o = texto(v, 40).toLowerCase();
  return /^[a-z0-9][a-z0-9._-]{0,39}$/.test(o) ? o : "";
};

const TIPOS_EVENTO = new Set(["visita", "formulario"]);
const sumarEvento = db.prepare(
  `INSERT INTO eventos (dia, tipo, origen, n) VALUES (date('now'), ?, ?, 1)
   ON CONFLICT(dia, tipo, origen) DO UPDATE SET n = n + 1`,
);
// Freno barato contra bucles o bots: como mucho 120 eventos por IP y hora. La IP solo vive en memoria.
const porIP = new Map<string, number>();
setInterval(() => porIP.clear(), 3_600_000).unref();

async function evento(req: IncomingMessage, res: ServerResponse) {
  const body = await leerJSON(req);
  const tipo = texto(body?.tipo, 20);
  if (!TIPOS_EVENTO.has(tipo)) return json(res, { ok: false, error: "Evento no válido" }, 400);
  const ip = String(req.headers["x-forwarded-for"] ?? req.socket.remoteAddress ?? "").split(",")[0].trim();
  const vistos = (porIP.get(ip) ?? 0) + 1;
  porIP.set(ip, vistos);
  if (vistos <= 120) sumarEvento.run(tipo, origenLimpio(body?.origen));
  res.writeHead(204, { "cache-control": "no-store" });
  res.end();
}

const agrupado = (columna: string, dias = 0) => db.prepare(
  `SELECT COALESCE(NULLIF(TRIM(${columna}), ''), '') AS clave, COUNT(*) AS n FROM altas
   ${dias ? `WHERE creado >= datetime('now', '-${dias} days')` : ""} GROUP BY clave ORDER BY n DESC, clave LIMIT 12`,
);
const consultas = {
  resumen: db.prepare(
    `SELECT COUNT(*) AS total,
            SUM(creado >= datetime('now', '-1 day')) AS ultimas24h,
            SUM(creado >= datetime('now', '-7 days')) AS ultimos7d,
            SUM(creado >= datetime('now', '-30 days')) AS ultimos30d,
            SUM(actualizado > creado) AS actualizadas
     FROM altas`,
  ),
  porDia: db.prepare(
    `SELECT date(creado) AS dia, COUNT(*) AS n FROM altas
     WHERE creado >= date('now', '-29 days') GROUP BY dia`,
  ),
  eventosPorDia: db.prepare(
    `SELECT dia, tipo, SUM(n) AS n FROM eventos WHERE dia >= date('now', '-29 days') GROUP BY dia, tipo`,
  ),
  origen: agrupado("origen"),
  comunidad: agrupado("comunidad"),
  busca: agrupado("busca"),
  rol: agrupado("rol"),
  pro: agrupado("pro"),
};

function panel(res: ServerResponse) {
  const numero = (v: unknown) => Number(v ?? 0);
  const resumen = Object.fromEntries(
    Object.entries(consultas.resumen.get() as Record<string, unknown>).map(([k, v]) => [k, numero(v)]),
  );
  // Los 30 últimos días, también los que no tienen nada, para que la gráfica no salte huecos.
  const dias = Array.from({ length: 30 }, (_, i) => new Date(Date.now() - (29 - i) * 86_400_000).toISOString().slice(0, 10));
  const altas = new Map((consultas.porDia.all() as { dia: string; n: number }[]).map((f) => [f.dia, numero(f.n)]));
  const eventos = new Map<string, number>();
  for (const f of consultas.eventosPorDia.all() as { dia: string; tipo: string; n: number }[]) {
    eventos.set(`${f.dia}|${f.tipo}`, numero(f.n));
  }
  const porDia = dias.map((dia) => ({
    dia,
    altas: altas.get(dia) ?? 0,
    visitas: eventos.get(`${dia}|visita`) ?? 0,
    formularios: eventos.get(`${dia}|formulario`) ?? 0,
  }));
  const suma = (k: "altas" | "visitas" | "formularios") => porDia.reduce((t, d) => t + d[k], 0);
  const lista = (q: keyof typeof consultas) =>
    (consultas[q].all() as { clave: string; n: number }[]).map((f) => ({ clave: f.clave, n: numero(f.n) }));
  json(res, {
    ok: true,
    generado: new Date().toISOString(),
    ...resumen,
    porDia,
    embudo: { visitas: suma("visitas"), formularios: suma("formularios"), altas: suma("altas") },
    origen: lista("origen"),
    comunidad: lista("comunidad"),
    busca: lista("busca"),
    rol: lista("rol"),
    pro: lista("pro"),
  });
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
    const url = new URL(req.url ?? "/", "http://landing");
    let { pathname } = url;
    if (pathname === "/api/alta" && req.method === "POST") return await alta(req, res);
    if (pathname === "/api/stats" && req.method === "GET") return stats(res);
    if (pathname === "/api/evento" && req.method === "POST") return await evento(req, res);
    if (pathname === "/api/panel") return admin.proteger(req, res) && panel(res);
    if (/^\/panel(\/|\/index\.html)?$/.test(pathname)) {
      if (!admin.proteger(req, res)) return;
      if (pathname === "/panel") { res.writeHead(301, { location: "/panel/" }); return res.end(); }
      // Fuera de public/: así ninguna ruta estática puede servirlo sin la clave.
      res.writeHead(200, { "content-type": TIPOS[".html"], "cache-control": "no-store", "x-robots-tag": "noindex, nofollow" });
      return res.end(await readFile(new URL("./panel.html", import.meta.url)));
    }
    if (pathname === "/salud") return json(res, { ok: true });
    if (admin(req, res, pathname)) return;
    if (pathname.startsWith("/api/")) return json(res, { ok: false, error: "No encontrado" }, 404);
    const corto = pathname.replace(/^\/|\/$/g, "").toLowerCase();
    if (ORIGENES.has(corto)) {
      res.writeHead(302, { location: `/?src=${corto}`, "cache-control": "no-store" });
      return res.end();
    }
    // La landing vivía en /mezcla/: los enlaces viejos van a la raíz con su ?src= y utm_*.
    if (corto === "mezcla" || corto === "mezcla/index.html") {
      res.writeHead(301, { location: `/${url.search}` });
      return res.end();
    }
    if (corto === "legal") pathname = "/legal.html";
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
