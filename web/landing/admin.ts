// Acceso privado a la waitlist. Todo vive en /panel (server.ts sirve la página); aquí están la clave y los datos:
//   GET /api/panel/altas → filas de la tabla (JSON)      GET /panel/altas.csv → descarga para Excel
//   /admin/altas y /admin/altas.csv → redirigen a /panel/ y /panel/altas.csv (enlaces antiguos)
// Solo existe si LANDING_ADMIN_CLAVE tiene valor; se entra con usuario cualquiera y esa contraseña (Basic sobre HTTPS).
import type { IncomingMessage, ServerResponse } from "node:http";
import type { DatabaseSync } from "node:sqlite";
import { createHash, timingSafeEqual } from "node:crypto";

const MAX_FALLOS = 10;
const VENTANA_MS = 15 * 60_000;
const ORIGEN: Record<string, string> = { n: "Nova", cc: "Claude Community", ex: "Exponential", st: "Start", oai: "OpenAI", ie: "IE" };
const ROL: Record<string, string> = { profesional: "Profesional", local: "Local", eventos: "Eventos" };
const PRO: Record<string, string> = { si: "Sí", quiza: "Quizá", no: "No" };
const COLUMNAS = ["creado", "nombre", "email", "rol", "comunidad", "ciudad", "busca", "ofrece", "pro", "origen"] as const;
const TITULOS = ["Fecha (Madrid)", "Nombre", "Correo", "Tipo", "Comunidad", "Ciudad", "Busca", "Ofrece", "Pagaría Pro", "Origen"];

type Alta = Record<(typeof COLUMNAS)[number], string | null>;

const huella = (s: string) => createHash("sha256").update(s).digest();
const fechaMadrid = (utc: string | null) =>
  utc ? new Date(`${utc.replace(" ", "T")}Z`).toLocaleString("es-ES", { timeZone: "Europe/Madrid", dateStyle: "short", timeStyle: "short" }) : "";

// Detrás de Caddy la IP real es la última de X-Forwarded-For; si llega directo, la del socket.
export function ipDe(req: IncomingMessage) {
  const socket = req.socket.remoteAddress ?? "";
  const privada = /^(::ffff:)?(10\.|127\.|172\.(1[6-9]|2\d|3[01])\.|192\.168\.)|^::1$/.test(socket);
  const xff = String(req.headers["x-forwarded-for"] ?? "").split(",").map((s) => s.trim()).filter(Boolean);
  return privada && xff.length ? xff[xff.length - 1] : socket;
}

function legible(a: Alta, col: (typeof COLUMNAS)[number]) {
  const v = a[col] ?? "";
  if (col === "creado") return fechaMadrid(v);
  if (col === "rol") return ROL[v] ?? v;
  if (col === "pro") return PRO[v] ?? v;
  if (col === "origen") return ORIGEN[v] ?? v;
  return v;
}

// Excel ejecuta celdas que empiezan por = + - @: se anteponen con ' para que salgan como texto.
const celdaCSV = (v: string) => `"${(/^[=+\-@\t\r]/.test(v) ? `'${v}` : v).replace(/"/g, '""')}"`;

export function crearAdmin(db: DatabaseSync, clave: string) {
  const esperada = clave ? huella(clave) : null;
  const fallos = new Map<string, { n: number; desde: number }>();
  const todas = db.prepare(`SELECT ${COLUMNAS.join(", ")} FROM altas ORDER BY id DESC`);

  function autorizado(req: IncomingMessage) {
    const [tipo, valor] = String(req.headers.authorization ?? "").split(" ");
    if (tipo !== "Basic" || !valor || !esperada) return false;
    const dada = Buffer.from(valor, "base64").toString("utf8");
    return timingSafeEqual(huella(dada.slice(dada.indexOf(":") + 1)), esperada);
  }

  // Comprueba la clave con el mismo bloqueo por IP. Si no vale, responde (404 sin clave, 429 o 401) y devuelve false.
  // La usan /admin/altas y el panel de gráficas (/panel y /api/panel).
  function proteger(req: IncomingMessage, res: ServerResponse): boolean {
    const cabeceras = { "cache-control": "no-store", "x-robots-tag": "noindex, nofollow" };
    if (!esperada || req.method !== "GET") {
      res.writeHead(404, { "content-type": "text/plain; charset=utf-8", ...cabeceras });
      res.end("No encontrado");
      return false;
    }
    const ip = ipDe(req);
    const ahora = Date.now();
    const f = fallos.get(ip);
    if (f && ahora - f.desde > VENTANA_MS) fallos.delete(ip);
    if ((fallos.get(ip)?.n ?? 0) >= MAX_FALLOS) {
      res.writeHead(429, { "content-type": "text/plain; charset=utf-8", "retry-after": "900", ...cabeceras });
      res.end("Demasiados intentos. Prueba en 15 minutos.");
      return false;
    }
    if (!autorizado(req)) {
      const actual = fallos.get(ip) ?? { n: 0, desde: ahora };
      fallos.set(ip, { n: actual.n + 1, desde: actual.desde });
      res.writeHead(401, { "content-type": "text/plain; charset=utf-8", "www-authenticate": 'Basic realm="Kith waitlist", charset="UTF-8"', ...cabeceras });
      res.end("Hace falta la contraseña.");
      return false;
    }
    fallos.delete(ip);
    return true;
  }

  // Devuelve true si la ruta era suya (aunque responda 301/401/404/429).
  function admin(req: IncomingMessage, res: ServerResponse, pathname: string): boolean {
    const antiguo = { "/admin/altas": "/panel/", "/admin/altas/": "/panel/", "/admin/altas.csv": "/panel/altas.csv" }[pathname];
    if (antiguo) {
      res.writeHead(301, { location: antiguo, "cache-control": "no-store" });
      res.end();
      return true;
    }
    if (pathname !== "/panel/altas.csv" && pathname !== "/api/panel/altas") return false;
    if (!proteger(req, res)) return true;
    const cabeceras = { "cache-control": "no-store", "x-robots-tag": "noindex, nofollow" };
    const altas = todas.all() as Alta[];
    if (pathname.endsWith(".csv")) {
      const lineas = [TITULOS.map(celdaCSV).join(","), ...altas.map((a) => COLUMNAS.map((c) => celdaCSV(legible(a, c))).join(","))];
      res.writeHead(200, {
        "content-type": "text/csv; charset=utf-8",
        "content-disposition": `attachment; filename="kith-waitlist-${new Date().toISOString().slice(0, 10)}.csv"`,
        ...cabeceras,
      });
      res.end(`\ufeff${lineas.join("\r\n")}\r\n`); // BOM: Excel lee bien las tildes
      return true;
    }
    // Para la tabla del panel: valores crudos (la página los traduce) y la fecha en ISO para ordenar.
    const filas = altas.map((a) => ({
      creado: a.creado ? `${a.creado.replace(" ", "T")}Z` : "",
      nombre: a.nombre ?? "", email: a.email ?? "", rol: a.rol ?? "", comunidad: a.comunidad ?? "",
      ciudad: a.ciudad ?? "", busca: a.busca ?? "", ofrece: a.ofrece ?? "", pro: a.pro ?? "", origen: a.origen ?? "",
    }));
    res.writeHead(200, { "content-type": "application/json; charset=utf-8", ...cabeceras });
    res.end(JSON.stringify({ ok: true, altas: filas }));
    return true;
  }
  return Object.assign(admin, { proteger });
}
