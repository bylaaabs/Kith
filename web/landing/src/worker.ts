// Landing: sirve public/ (Workers Static Assets) y guarda las altas en D1.
// POST /api/alta  → crea o actualiza un alta (por email)
// GET  /api/stats → recuentos agregados para la landing y el panel del pitch (sin datos personales)

interface Env {
  DB: D1Database;
  ASSETS: Fetcher;
}

const ROLES = new Set(["profesional", "local", "eventos"]);
const PRO = new Set(["si", "quiza", "no"]);
const EMAIL = /^[^\s@]+@[^\s@]+\.[^\s@]{2,}$/;

const json = (data: unknown, status = 200) =>
  new Response(JSON.stringify(data), {
    status,
    headers: { "content-type": "application/json; charset=utf-8", "cache-control": "no-store" },
  });

const texto = (v: unknown, max: number) => (typeof v === "string" ? v.trim().slice(0, max) : "");

async function alta(req: Request, env: Env) {
  let body: Record<string, unknown>;
  try {
    body = await req.json();
  } catch {
    return json({ ok: false, error: "JSON no válido" }, 400);
  }
  // Honeypot: los bots rellenan el campo oculto. Respondemos ok sin guardar.
  if (texto(body.web, 200)) return json({ ok: true });

  const email = texto(body.email, 200).toLowerCase();
  const nombre = texto(body.nombre, 80);
  const rol = texto(body.rol, 20) || "profesional";
  const pro = texto(body.pro, 10);
  if (!EMAIL.test(email)) return json({ ok: false, error: "Revisa el email" }, 400);
  if (!nombre) return json({ ok: false, error: "Falta tu nombre" }, 400);
  if (!ROLES.has(rol)) return json({ ok: false, error: "Rol no válido" }, 400);
  if (pro && !PRO.has(pro)) return json({ ok: false, error: "Respuesta no válida" }, 400);
  if (body.acepto !== true) return json({ ok: false, error: "Necesitamos tu consentimiento" }, 400);

  await env.DB.prepare(
    `INSERT INTO altas (email, nombre, rol, ciudad, busca, ofrece, pro, origen)
     VALUES (?1, ?2, ?3, ?4, ?5, ?6, ?7, ?8)
     ON CONFLICT(email) DO UPDATE SET
       nombre = ?2, rol = ?3, ciudad = ?4, busca = ?5, ofrece = ?6, pro = ?7,
       actualizado = datetime('now')`,
  )
    .bind(
      email,
      nombre,
      rol,
      texto(body.ciudad, 80),
      texto(body.busca, 500),
      texto(body.ofrece, 500),
      pro || null,
      texto(body.origen, 40) || null,
    )
    .run();

  return json({ ok: true });
}

async function stats(env: Env) {
  const row = await env.DB.prepare(
    `SELECT COUNT(*) AS altas,
            SUM(rol = 'profesional') AS profesionales,
            SUM(rol = 'local') AS locales,
            SUM(rol = 'eventos') AS eventos,
            SUM(pro = 'si') AS pro_si,
            SUM(pro = 'quiza') AS pro_quiza
     FROM altas`,
  ).first<Record<string, number | null>>();
  const out: Record<string, number> = {};
  for (const [k, v] of Object.entries(row ?? {})) out[k] = v ?? 0;
  return json(out);
}

export default {
  async fetch(req: Request, env: Env): Promise<Response> {
    const { pathname } = new URL(req.url);
    try {
      if (pathname === "/api/alta" && req.method === "POST") return await alta(req, env);
      if (pathname === "/api/stats" && req.method === "GET") return await stats(env);
      if (pathname.startsWith("/api/")) return json({ ok: false, error: "No encontrado" }, 404);
    } catch (e) {
      console.error(e);
      return json({ ok: false, error: "Error del servidor, prueba otra vez" }, 500);
    }
    return env.ASSETS.fetch(req);
  },
} satisfies ExportedHandler<Env>;
