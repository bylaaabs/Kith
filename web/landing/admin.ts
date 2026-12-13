// Página privada para ver la waitlist: /admin/altas (tabla) y /admin/altas.csv (descarga).
// Solo existe si LANDING_ADMIN_CLAVE tiene valor; se entra con usuario cualquiera y esa contraseña (Basic sobre HTTPS).
import type { IncomingMessage, ServerResponse } from "node:http";
import type { DatabaseSync } from "node:sqlite";
import { createHash, timingSafeEqual } from "node:crypto";

const MAX_FALLOS = 10;
const VENTANA_MS = 15 * 60_000;
const ORIGEN: Record<string, string> = { n: "Nova", cc: "Claude Community", ex: "Exponential" };
const ROL: Record<string, string> = { profesional: "Profesional", local: "Local", eventos: "Eventos" };
const PRO: Record<string, string> = { si: "Sí", quiza: "Quizá", no: "No" };
const COLUMNAS = ["creado", "nombre", "email", "rol", "comunidad", "ciudad", "busca", "ofrece", "pro", "origen"] as const;
const TITULOS = ["Fecha (Madrid)", "Nombre", "Correo", "Tipo", "Comunidad", "Ciudad", "Busca", "Ofrece", "Pagaría Pro", "Origen"];

type Alta = Record<(typeof COLUMNAS)[number], string | null>;

const huella = (s: string) => createHash("sha256").update(s).digest();
const escapar = (s: string) =>
  s.replace(/[&<>"']/g, (c) => ({ "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;", "'": "&#39;" })[c]!);
const fechaMadrid = (utc: string | null) =>
  utc ? new Date(`${utc.replace(" ", "T")}Z`).toLocaleString("es-ES", { timeZone: "Europe/Madrid", dateStyle: "short", timeStyle: "short" }) : "";

// Detrás de Caddy la IP real es la última de X-Forwarded-For; si llega directo, la del socket.
function ipDe(req: IncomingMessage) {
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

function pagina(altas: Alta[]) {
  const cuenta = (col: "rol" | "origen" | "comunidad") => {
    const m = new Map<string, number>();
    for (const a of altas) { const k = legible(a, col) || "Sin dato"; m.set(k, (m.get(k) ?? 0) + 1); }
    return [...m].sort((x, y) => y[1] - x[1]).map(([k, n]) => `<li>${escapar(k)} <b>${n}</b></li>`).join("");
  };
  const largo = new Set(["busca", "ofrece"]);
  const filas = altas.map((a) => `<tr>${COLUMNAS.map((c) => `<td${largo.has(c) ? ' class="largo"' : ""}>${escapar(legible(a, c))}</td>`).join("")}</tr>`).join("");
  return `<!doctype html><html lang="es"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1">
<meta name="robots" content="noindex"><title>Kith · Waitlist (${altas.length})</title><style>
body{margin:0;font:15px/1.45 -apple-system,system-ui,sans-serif;color:#14161a;background:#f6f6f3}
main{padding:24px 16px;max-width:1400px;margin:auto}h1{font-size:22px;margin:0 0 4px}
.total{font-size:44px;font-weight:700;margin:12px 0 4px;font-variant-numeric:tabular-nums}
.res{display:flex;flex-wrap:wrap;gap:12px 32px;margin:16px 0 20px}.res h2{font-size:12px;text-transform:uppercase;letter-spacing:.06em;color:#5b6170;margin:0 0 4px}
.res ul{list-style:none;margin:0;padding:0}a.csv{display:inline-block;margin-right:8px;padding:10px 14px;border-radius:8px;background:#1b4dff;color:#fff;text-decoration:none;font-weight:600}
.tabla{overflow-x:auto;background:#fff;border:1px solid #e3e3de;border-radius:10px;margin-top:16px}
table{border-collapse:collapse;width:100%}th,td{padding:9px 12px;text-align:left;vertical-align:top;border-bottom:1px solid #eeeee9}
th{font-size:12px;color:#5b6170;background:#fafaf7;white-space:nowrap}td{white-space:nowrap}td.largo{white-space:normal;min-width:220px;max-width:340px}
.vacio{padding:24px;color:#5b6170}a.graf{background:#fff;color:#1b4dff;border:1px solid #1b4dff}</style></head><body><main>
<h1>Waitlist de Kith</h1><div>Altas de kithbynova.com, la más nueva arriba.</div>
<div class="total">${altas.length}</div><div>personas apuntadas</div>
<div class="res"><div><h2>Tipo</h2><ul>${cuenta("rol")}</ul></div><div><h2>Origen</h2><ul>${cuenta("origen")}</ul></div><div><h2>Comunidad</h2><ul>${cuenta("comunidad")}</ul></div></div>
<a class="csv" href="/admin/altas.csv">Descargar CSV (Excel)</a> <a class="csv graf" href="/panel/">Ver gráficas</a>
<div class="tabla">${altas.length ? `<table><thead><tr>${TITULOS.map((t) => `<th>${t}</th>`).join("")}</tr></thead><tbody>${filas}</tbody></table>` : `<p class="vacio">Todavía no hay altas.</p>`}</div>
</main></body></html>`;
}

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

  // Devuelve true si la ruta era suya (aunque responda 401/404/429).
  function admin(req: IncomingMessage, res: ServerResponse, pathname: string): boolean {
    if (pathname !== "/admin/altas" && pathname !== "/admin/altas.csv") return false;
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
      res.end(`﻿${lineas.join("\r\n")}\r\n`); // BOM: Excel lee bien las tildes
      return true;
    }
    res.writeHead(200, {
      "content-type": "text/html; charset=utf-8",
      "content-security-policy": "default-src 'none'; style-src 'unsafe-inline'; frame-ancestors 'none'",
      ...cabeceras,
    });
    res.end(pagina(altas));
    return true;
  }
  return Object.assign(admin, { proteger });
}
