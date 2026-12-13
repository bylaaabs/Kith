// Servidor público: límites de ritmo, presupuesto por persona, Apple, cuerpos raros, quedadas duplicadas y /proponer.
import { test } from "node:test";
import assert from "node:assert/strict";
import { createSign, generateKeyPairSync } from "node:crypto";
import type { AddressInfo } from "node:net";
import { crearApp, type Opciones } from "./app.ts";
import { configLimites, ipDe } from "./limites.ts";

async function arrancar(o: Opciones = {}) {
  const app = await crearApp({ demo: true, retrasoKitMs: 20, esperaAgitarMs: 100, kitAgita: false, ...o });
  await new Promise<void>((r) => app.server.listen(0, "127.0.0.1", () => r()));
  const base = `http://127.0.0.1:${(app.server.address() as AddressInfo).port}`;
  const llamar = async (metodo: string, ruta: string, token?: string, body?: unknown, extra: { crudo?: string; cabeceras?: Record<string, string> } = {}) => {
    const r = await fetch(base + ruta, {
      method: metodo,
      headers: { "content-type": "application/json", ...(token ? { authorization: `Bearer ${token}` } : {}), ...extra.cabeceras },
      body: extra.crudo ?? (body === undefined ? undefined : JSON.stringify(body)),
    });
    return { status: r.status, json: (await r.json().catch(() => ({}))) as any, cabeceras: r.headers };
  };
  const alta = async (apple_user: string, nombre = "Ana Real", extra: Record<string, unknown> = {}, cabeceras: Record<string, string> = {}) =>
    (await llamar("POST", "/api/alta", undefined, { apple_user, nombre, ...extra }, { cabeceras })).json;
  const entrar = async (persona_id: string) => (await llamar("POST", "/api/demo/entrar", undefined, { persona_id })).json.token as string;
  return { app, base, llamar, alta, entrar };
}
const ip = (n: number) => ({ "cf-connecting-ip": `203.0.113.${n}` });
// Una hora válida (franja de tarde en Madrid, invierno o verano) dentro de unos días.
const horaValida = (dias = 2) => { const d = new Date(Date.now() + dias * 86_400_000); return new Date(Date.UTC(d.getUTCFullYear(), d.getUTCMonth(), d.getUTCDate(), 16, 30)).toISOString(); };

test("ritmo: sin configurar no hay límites (los tests del resto no se ven afectados)", async () => {
  const { app, alta } = await arrancar();
  try {
    for (let i = 0; i < 15; i++) assert.ok((await alta(`libre-${i}`)).token);
  } finally { await app.cerrar(); }
});

test("ritmo: tope de altas por hora y por IP fuera de la demo; la siguiente da 429 con mensaje claro y Retry-After", async () => {
  let reloj = Date.parse("2026-12-12T12:00:00Z");
  const { app, llamar, alta } = await arrancar({ demo: false, limites: { altasIpHora: 10 }, ahora: () => reloj });
  try {
    for (let i = 0; i < 10; i++) assert.ok((await alta(`ip-${i}`, "Ana", {}, ip(1))).token, `alta ${i}`);
    const r = await llamar("POST", "/api/alta", undefined, { apple_user: "ip-x", nombre: "Ana" }, { cabeceras: ip(1) });
    assert.equal(r.status, 429);
    assert.match(r.json.error, /minutos|segundos/);
    assert.ok(Number(r.cabeceras.get("retry-after")) > 0);
    assert.ok(r.json.reintentar_en_s > 0);
    assert.ok(!/perdón|lo siento/i.test(r.json.error));
    assert.ok((await alta("otra-ip", "Ana", {}, ip(2))).token, "otra IP sí entra");
    reloj += 61 * 60_000;
    assert.ok((await alta("ip-despues", "Ana", {}, ip(1))).token, "pasada la hora vuelve a poder");
  } finally { await app.cerrar(); }
});

test("ritmo: /api/perfil 6 por hora y por usuario", async () => {
  const { app, llamar, alta } = await arrancar({ limites: {} });
  try {
    const a = await alta("per-a", "Ana", {}, ip(10)), b = await alta("per-b", "Bea", {}, ip(11));
    const perfil = { rol: "Product", ciudad: "Madrid", busca: ["un cofundador técnico"], ofrece: ["producto"] };
    for (let i = 0; i < 6; i++) assert.equal((await llamar("POST", "/api/perfil", a.token, perfil, { cabeceras: ip(10) })).status, 200, `perfil ${i}`);
    assert.equal((await llamar("POST", "/api/perfil", a.token, perfil, { cabeceras: ip(10) })).status, 429);
    assert.equal((await llamar("POST", "/api/perfil", b.token, perfil, { cabeceras: ip(11) })).status, 200, "otro usuario no se ve afectado");
  } finally { await app.cerrar(); }
});

test("ritmo: entrevistas nuevas 6 por hora; los turnos de una entrevista no cuentan como nueva", async () => {
  const { app, llamar, alta } = await arrancar({ limites: {} });
  try {
    const a = await alta("ent-a", "Ana", {}, ip(20));
    for (let i = 0; i < 6; i++) assert.equal((await llamar("POST", "/api/entrevista/turno", a.token, { historial: [] }, { cabeceras: ip(20) })).status, 200);
    assert.equal((await llamar("POST", "/api/entrevista/turno", a.token, { historial: [] }, { cabeceras: ip(20) })).status, 429);
    const seguir = [{ quien: "agente", texto: "¿Qué buscas?" }, { quien: "yo", texto: "socio" }];
    assert.equal((await llamar("POST", "/api/entrevista/turno", a.token, { historial: seguir }, { cabeceras: ip(20) })).status, 200);
  } finally { await app.cerrar(); }
});

test("ritmo: propuestas, agitar y tope general respetan lo configurado", async () => {
  const { app, llamar, entrar } = await arrancar({ limites: { propuestasHora: 3, agitarHora: 2, usuarioMin: 8 } });
  try {
    const t = await entrar("R010");
    // Con la semana llena GET /api/propuestas es una lectura (no llama al motor): no gasta el tope.
    const semana = (await llamar("GET", "/api/propuestas", t)).json;
    assert.equal(semana.propuestas.length, 3);
    for (let i = 0; i < 3; i++) assert.equal((await llamar("GET", "/api/propuestas", t)).status, 200, `lectura ${i}`); // más de propuestasHora
    assert.equal((await llamar("GET", `/api/propuestas/${semana.propuestas[0].id}`, t)).status, 200);
    // La sala del evento sí llama al motor y comparte el tope.
    for (let i = 0; i < 2; i++) assert.equal((await llamar("GET", "/api/eventos/E001/sala", t)).status, 200, `sala ${i}`);
    const r = await llamar("GET", "/api/eventos/E001/sala", t);
    assert.equal(r.status, 429);
    assert.match(r.json.error, /propuestas/i);
    const t2 = await entrar("R011");
    for (let i = 0; i < 2; i++) assert.equal((await llamar("POST", "/api/eventos/E001/agitar", t2, { en: new Date().toISOString() })).status, 200);
    assert.equal((await llamar("POST", "/api/eventos/E001/agitar", t2, { en: new Date().toISOString() })).status, 429);
    const t3 = await entrar("R012");
    for (let i = 0; i < 8; i++) assert.equal((await llamar("GET", "/api/yo", t3)).status, 200);
    assert.equal((await llamar("GET", "/api/yo", t3)).status, 429, "tope general por usuario");
  } finally { await app.cerrar(); }
});

test("ritmo: solo se cree la IP de las cabeceras si la petición llega del proxy local", () => {
  const cab = { "cf-connecting-ip": "198.51.100.7", "x-forwarded-for": "198.51.100.9, 10.0.0.1" };
  assert.equal(ipDe("127.0.0.1", cab), "198.51.100.7");
  assert.equal(ipDe("::ffff:127.0.0.1", cab), "198.51.100.7");
  assert.equal(ipDe("::1", { "x-forwarded-for": "198.51.100.9, 10.0.0.1" }), "198.51.100.9");
  assert.equal(ipDe("203.0.113.5", cab), "203.0.113.5", "desde fuera no se fía de las cabeceras");
  assert.equal(ipDe("127.0.0.1", { "cf-connecting-ip": "no-es-una-ip" }), "127.0.0.1");
  assert.equal(ipDe("127.0.0.1", {}), "127.0.0.1");
});

// ---------- Presupuesto por persona ----------
function motorFalso(coste: () => void) {
  const llamadas = { real: 0 };
  const real = {
    etiquetar: async () => ({}),
    proponerSemana: async () => { llamadas.real++; coste(); return new Map(); },
    proponerPara: async () => { llamadas.real++; coste(); return []; },
    turnoEntrevista: async () => { llamadas.real++; coste(); return { pregunta: "¿Qué buscas?", terminado: false }; },
    importarNova: async () => null,
    registrarSenal: () => {},
  };
  return { real, llamadas };
}

test("presupuesto: pasado el tope diario de una persona, su motor es la plantilla; las demás siguen con Claude", async () => {
  let gastado = 0;
  let reloj = Date.parse("2026-12-12T12:00:00Z");
  const { real, llamadas } = motorFalso(() => { gastado += 0.06; });
  const { app, llamar, alta } = await arrancar({ motorReal: real, leerGastoUsd: () => gastado, presupuestoUsuarioUsd: 0.1, ahora: () => reloj });
  try {
    const a = await alta("pre-a", "Ana"), b = await alta("pre-b", "Bea");
    const turno = (t: string) => llamar("POST", "/api/entrevista/turno", t, { historial: [] });
    await turno(a.token); await turno(a.token); // 0,12 $ gastados por Ana
    assert.equal(llamadas.real, 2);
    const r = await turno(a.token);
    assert.equal(r.status, 200, "sigue funcionando, con plantilla");
    assert.equal(llamadas.real, 2, "ya no llama a Claude");
    await turno(b.token);
    assert.equal(llamadas.real, 3, "Bea no ha gastado nada");
    reloj += 24 * 3600_000;
    await turno(a.token);
    assert.equal(llamadas.real, 4, "al día siguiente vuelve");
  } finally { await app.cerrar(); }
});

// ---------- Apple ----------
const AUD = "com.antonioriveroto.kith";
function firmador() {
  const { publicKey, privateKey } = generateKeyPairSync("rsa", { modulusLength: 2048 });
  const jwk = { ...publicKey.export({ format: "jwk" }), kid: "K1", alg: "RS256", use: "sig" } as any;
  const b64 = (x: unknown) => Buffer.from(typeof x === "string" ? x : JSON.stringify(x)).toString("base64url");
  const firmar = (payload: Record<string, unknown>, kid = "K1") => {
    const cuerpo = `${b64({ alg: "RS256", kid })}.${b64(payload)}`;
    return `${cuerpo}.${createSign("RSA-SHA256").update(cuerpo).sign(privateKey).toString("base64url")}`;
  };
  return { jwk, firmar };
}
const valido = (sub: string, extra: Record<string, unknown> = {}) => ({ iss: "https://appleid.apple.com", aud: AUD, sub, exp: Math.floor(Date.now() / 1000) + 3600, ...extra });

test("apple: con KITH_APPLE_VERIFICAR el identityToken es obligatorio y se comprueba (firma, aud, caducidad, sub)", async () => {
  const f = firmador(), otra = firmador();
  const { app, llamar } = await arrancar({ appleVerificar: true, appleClaves: async () => [f.jwk] });
  try {
    const alta = (apple_user: string, identity_token?: string) => llamar("POST", "/api/alta", undefined, { apple_user, nombre: "Ana", identity_token });
    assert.equal((await alta("ap-1")).status, 401, "sin token");
    assert.equal((await alta("ap-1", "basura")).status, 401);
    assert.equal((await alta("ap-1", f.firmar(valido("otro-usuario")))).status, 401, "sub distinto");
    assert.equal((await alta("ap-1", f.firmar(valido("ap-1", { aud: "com.otra.app" })))).status, 401, "aud ajeno");
    assert.equal((await alta("ap-1", f.firmar(valido("ap-1", { exp: 1 })))).status, 401, "caducado");
    assert.equal((await alta("ap-1", f.firmar(valido("ap-1", { iss: "https://evil.example" })))).status, 401, "emisor ajeno");
    assert.equal((await alta("ap-1", otra.firmar(valido("ap-1")))).status, 401, "firmado con otra clave");
    assert.equal((await alta("ap-1", f.firmar(valido("ap-1"), "K9"))).status, 401, "kid desconocido");
    const ok = await alta("ap-1", f.firmar(valido("ap-1")));
    assert.equal(ok.status, 200);
    const otraApp = await alta("ap-2", f.firmar(valido("ap-2", { aud: "com.laaabs.kith" })));
    assert.equal(otraApp.status, 200, "el segundo bundle id también vale");
  } finally { await app.cerrar(); }
});

test("apple: sin la variable la app de hoy sigue entrando, pero nadie reentra en una cuenta existente sin su token", async () => {
  const f = firmador();
  const { app, llamar } = await arrancar({ appleClaves: async () => [f.jwk] });
  try {
    const alta = (apple_user: string, identity_token?: string) => llamar("POST", "/api/alta", undefined, { apple_user, nombre: "Ana", identity_token });
    const primera = await alta("real-1");
    assert.equal(primera.status, 200, "alta nueva sin token, como hoy");
    const robo = await alta("real-1");
    assert.equal(robo.status, 409, "suplantar una cuenta existente sin token");
    assert.ok(!JSON.stringify(robo.json).includes(primera.json.usuario.id));
    assert.equal((await alta("real-1", f.firmar(valido("real-1", { aud: "com.otra.app" })))).status, 401);
    const vuelve = await alta("real-1", f.firmar(valido("real-1")));
    assert.equal(vuelve.status, 200);
    assert.equal(vuelve.json.usuario.id, primera.json.usuario.id, "con el token correcto vuelve a su cuenta");
  } finally { await app.cerrar(); }
});

test("apple: las cuentas demo-… siempre son nuevas (el servidor pone su propio sufijo)", async () => {
  const { app, alta } = await arrancar();
  try {
    const a = await alta("demo-x", "Ana"), b = await alta("demo-x", "Bea");
    assert.ok(a.token && b.token);
    assert.notEqual(a.usuario.id, b.usuario.id);
    assert.equal(a.usuario.demo, true);
    const fila = app.db.prepare("SELECT apple_user FROM usuarios WHERE id = ?").get(a.usuario.id) as any;
    assert.match(fila.apple_user, /^demo-x-[0-9a-f]{8,}$/);
  } finally { await app.cerrar(); }
});

// ---------- Cuerpos raros ----------
test("cuerpos raros: ninguna ruta da 500 con null, arrays, números, strings enormes ni campos mal tipados", async () => {
  const { app, llamar, alta } = await arrancar({ esperaAgitarMs: 20, esperaPropuestaMs: 50 });
  try {
    const a = await alta("raro-a", "Ana"), b = await alta("raro-b", "Bea");
    const par = (await llamar("POST", "/api/demo/pareja", a.token, { a: a.usuario.id, b: b.usuario.id, match: true })).json;
    const pid = par.propuesta_id, qid = par.quedada_id;
    const cid = "C-no-existe";
    const plantillas: Record<string, string> = {
      "^\\/api\\/salud$": "/api/salud", "^\\/api\\/demo\\/entrar$": "/api/demo/entrar", "^\\/api\\/demo\\/pareja$": "/api/demo/pareja",
      "^\\/api\\/alta$": "/api/alta", "^\\/api\\/entrevista\\/turno$": "/api/entrevista/turno", "^\\/api\\/perfil$": "/api/perfil",
      "^\\/api\\/yo$": "/api/yo", "^\\/api\\/yo\\/ubicacion$": "/api/yo/ubicacion", "^\\/api\\/repaso$": "/api/repaso", "^\\/api\\/propuestas$": "/api/propuestas",
      "^\\/api\\/propuestas\\/elegir$": "/api/propuestas/elegir",
      "^\\/api\\/propuestas\\/([^/]+)$": `/api/propuestas/${pid}`,
      "^\\/api\\/propuestas\\/([^/]+)\\/responder$": `/api/propuestas/${pid}/responder`,
      "^\\/api\\/propuestas\\/([^/]+)\\/deshacer$": `/api/propuestas/${pid}/deshacer`,
      "^\\/api\\/propuestas\\/([^/]+)\\/traza$": `/api/propuestas/${pid}/traza`,
      "^\\/api\\/quedadas$": "/api/quedadas", "^\\/api\\/quedadas\\/([^/]+)$": `/api/quedadas/${qid}`,
      "^\\/api\\/quedadas\\/([^/]+)\\/proponer$": `/api/quedadas/${qid}/proponer`,
      "^\\/api\\/quedadas\\/([^/]+)\\/confirmar$": `/api/quedadas/${qid}/confirmar`,
      "^\\/api\\/quedadas\\/([^/]+)\\/llegado$": `/api/quedadas/${qid}/llegado`,
      "^\\/api\\/quedadas\\/([^/]+)\\/cancelar$": `/api/quedadas/${qid}/cancelar`,
      "^\\/api\\/quedadas\\/([^/]+)\\/charla$": `/api/quedadas/${qid}/charla`,
      "^\\/api\\/tap$": "/api/tap", "^\\/api\\/tap\\/puedo$": "/api/tap/puedo", "^\\/api\\/red$": "/api/red", "^\\/api\\/grafo$": "/api/grafo",
      "^\\/api\\/conexiones\\/([^/]+)\\/valoracion$": `/api/conexiones/${cid}/valoracion`,
      "^\\/api\\/eventos\\/actual$": "/api/eventos/actual", "^\\/api\\/eventos$": "/api/eventos", "^\\/api\\/eventos\\/([^/]+)\\/posibles$": "/api/eventos/E002/posibles", "^\\/api\\/eventos\\/([^/]+)\\/checkin$": "/api/eventos/E001/checkin",
      "^\\/api\\/eventos\\/([^/]+)\\/sala$": "/api/eventos/E001/sala", "^\\/api\\/eventos\\/([^/]+)\\/agitar$": "/api/eventos/E001/agitar", "^\\/api\\/agitar$": "/api/agitar",
      "^\\/api\\/locales$": "/api/locales",
      "^\\/api\\/registro$": "/api/registro", "^\\/api\\/stats$": "/api/stats",
      "^\\/api\\/presentaciones$": "/api/presentaciones",
      "^\\/api\\/presentaciones\\/([^/]+)\\/presentar$": "/api/presentaciones/P-no-existe/presentar",
      "^\\/api\\/presentaciones\\/([^/]+)\\/responder$": "/api/presentaciones/P-no-existe/responder",
      "^\\/api\\/presentaciones\\/([^/]+)\\/pedir$": "/api/presentaciones/P-no-existe/pedir",
      "^\\/api\\/demo\\/adelantar$": "/api/demo/adelantar", "^\\/api\\/demo\\/equipo\\/reiniciar$": "/api/demo/equipo/reiniciar", "^\\/api\\/salir$": "/api/salir",
      "^\\/api\\/presentaciones\\/([^/]+)\\/bloquear$": "/api/presentaciones/P-no-existe/bloquear",
      "^\\/api\\/conexiones\\/([^/]+)\\/gracias$": `/api/conexiones/${cid}/gracias`,
      "^\\/api\\/gracias$": "/api/gracias", "^\\/api\\/gracias\\/([^/]+)\\/reaccion$": "/api/gracias/G-no-existe/reaccion",
    };
    // Cerrar sesión y eliminar la cuenta van con una cuenta desechable: el barrido sigue con la de Ana.
    const desechable = await alta("raro-desechable", "Dani");
    const tokenDe = (r: { metodo: string; patron: string }) => (r.metodo === "DELETE" || r.patron === "^\\/api\\/salir$" ? desechable.token : a.token);
    const rutas = app.rutas as { metodo: string; patron: string }[];
    for (const r of rutas) assert.ok(plantillas[r.patron], `ruta sin cubrir en el barrido: ${r.metodo} ${r.patron}`);
    const raros: unknown[] = [null, [], [1, 2], 5, "texto", true, "x".repeat(100_000), {}];
    const claves = ["apple_user", "nombre", "email", "nova_perfil", "disponibilidad", "identity_token", "historial", "busca", "ofrece", "regla", "rol", "ciudad",
      "texto", "acepta", "local_id", "hora", "ni_token", "con", "servido", "en", "persona_id", "a", "b", "match", "lat", "lon", "rasgos", "reaccion"];
    const valores: unknown[] = [{ x: 1 }, [{ y: 2 }], 7, null, true, "z".repeat(5000), [null], ["a", 1, {}, null], -1e999];
    const mal: string[] = [];
    // /api/salir borra el token de Ana: va la última para no dejar sin sesión al resto del barrido.
    const ultimaSalir = (r: { patron: string }) => (r.patron.includes("salir") ? 1 : 0);
    for (const r of [...rutas].sort((x, y) => ultimaSalir(x) - ultimaSalir(y))) {
      const ruta = plantillas[r.patron];
      for (const t of [tokenDe(r), undefined]) {
        if (r.metodo === "GET") { const s = (await llamar("GET", ruta, t)).status; if (s >= 500) mal.push(`GET ${ruta} ${s}`); continue; }
        for (const cuerpo of raros) {
          const s = (await llamar(r.metodo, ruta, t, undefined, { crudo: JSON.stringify(cuerpo) })).status;
          if (s >= 500) mal.push(`${r.metodo} ${ruta} cuerpo=${JSON.stringify(cuerpo).slice(0, 30)} → ${s}`);
        }
        for (const k of claves) for (const v of valores) {
          const s = (await llamar(r.metodo, ruta, t, { [k]: v })).status;
          if (s >= 500) mal.push(`${r.metodo} ${ruta} {${k}: ${JSON.stringify(v).slice(0, 20)}} → ${s}`);
        }
      }
    }
    assert.deepEqual(mal, []);
  } finally { await app.cerrar(); }
});

test("cuerpos raros: JSON roto, URL mal codificada y Authorization sin Bearer", async () => {
  const { app, llamar, alta, base } = await arrancar();
  try {
    const a = await alta("raro-c", "Ana");
    assert.equal((await llamar("POST", "/api/perfil", a.token, undefined, { crudo: "{no es json" })).status, 400);
    assert.equal((await llamar("GET", "/api/quedadas/%E0%A4%A", a.token)).status, 400);
    const sinBearer = await fetch(`${base}/api/yo`, { headers: { authorization: a.token } });
    assert.equal(sinBearer.status, 401, "el token pelado no vale");
    const otroEsquema = await fetch(`${base}/api/yo`, { headers: { authorization: `Basic ${a.token}` } });
    assert.equal(otroEsquema.status, 401);
    const bien = await fetch(`${base}/api/yo`, { headers: { authorization: `Bearer ${a.token}` } });
    assert.equal(bien.status, 200);
  } finally { await app.cerrar(); }
});

// ---------- Quedadas ----------
test("quedadas: dos matches del mismo par no crean dos quedadas", async () => {
  const { app, llamar, alta } = await arrancar();
  try {
    const a = await alta("dup-a", "Ana"), b = await alta("dup-b", "Bea");
    const p1 = (await llamar("POST", "/api/demo/pareja", a.token, { a: a.usuario.id, b: b.usuario.id, match: true })).json;
    const p2 = (await llamar("POST", "/api/demo/pareja", a.token, { a: a.usuario.id, b: b.usuario.id, match: true })).json;
    assert.ok(p1.quedada_id);
    assert.equal(p2.quedada_id, p1.quedada_id, "se reutiliza la quedada del par");
    assert.equal((await llamar("GET", "/api/quedadas", a.token)).json.length, 1);
    assert.equal((await llamar("GET", "/api/quedadas", b.token)).json.length, 1);
  } finally { await app.cerrar(); }
});

test("quedadas: cancelar libera a los dos, no revela quién ni deja rastro de llegada", async () => {
  const { app, llamar, alta } = await arrancar();
  try {
    const a = await alta("can-a", "Ana"), b = await alta("can-b", "Bea"), c = await alta("can-c", "Carla");
    const par = (await llamar("POST", "/api/demo/pareja", a.token, { a: a.usuario.id, b: b.usuario.id, match: true })).json;
    const qid = par.quedada_id;
    await llamar("POST", `/api/quedadas/${qid}/confirmar`, a.token);
    await llamar("POST", `/api/quedadas/${qid}/confirmar`, b.token);
    await llamar("POST", `/api/quedadas/${qid}/llegado`, a.token, { ni_token: "TOKEN-SECRETO-A" });
    assert.equal((await llamar("POST", `/api/quedadas/${qid}/cancelar`, c.token)).status, 404, "un tercero no puede");
    assert.equal((await llamar("POST", `/api/quedadas/${qid}/cancelar`, undefined)).status, 401);
    const r = await llamar("POST", `/api/quedadas/${qid}/cancelar`, a.token);
    assert.equal(r.status, 200);
    assert.equal(r.json.estado, "cancelada");
    const vistaB = (await llamar("GET", `/api/quedadas/${qid}`, b.token)).json;
    assert.equal(vistaB.estado, "cancelada");
    assert.equal(vistaB.otro_ni_token, undefined);
    assert.equal(vistaB.otro_llegado, false);
    assert.ok(!JSON.stringify(vistaB).includes("TOKEN-SECRETO-A"));
    assert.ok(!/cancelada_por/.test(JSON.stringify(vistaB)));
    const otra = await llamar("POST", `/api/quedadas/${qid}/cancelar`, a.token);
    assert.equal(otra.status, 200, "cancelar dos veces es inocuo");
    assert.equal(otra.json.estado, "cancelada");
    const deB = await llamar("POST", `/api/quedadas/${qid}/cancelar`, b.token);
    assert.equal(deB.status, 200, "el otro también puede cancelar lo ya cancelado sin error");
    assert.equal(deB.json.estado, "cancelada");
    assert.equal((await llamar("POST", `/api/quedadas/${qid}/confirmar`, b.token)).status, 409);
    assert.equal((await llamar("POST", `/api/quedadas/${qid}/proponer`, b.token, { local_id: "L001", hora: horaValida() })).status, 409);
    assert.equal((await llamar("POST", "/api/tap", b.token, { con: qid })).status, 409, "ya no se puede conectar por esa quedada (como confirmar y proponer)");
    const nueva = (await llamar("POST", "/api/demo/pareja", a.token, { a: a.usuario.id, b: b.usuario.id, match: true })).json;
    assert.notEqual(nueva.quedada_id, qid, "tras cancelar, el par puede volver a quedar");
  } finally { await app.cerrar(); }
});

test("quedadas: /proponer solo acepta locales sugeridos para la quedada y horas dentro de las franjas", async () => {
  const { app, llamar, alta } = await arrancar();
  try {
    const a = await alta("prop-a", "Ana"), b = await alta("prop-b", "Bea");
    const par = (await llamar("POST", "/api/demo/pareja", a.token, { a: a.usuario.id, b: b.usuario.id, match: true })).json;
    const qid = par.quedada_id;
    const locales = (await llamar("GET", `/api/locales?quedada=${qid}`, a.token)).json;
    assert.ok(locales.length > 0);
    const proponer = (cuerpo: unknown) => llamar("POST", `/api/quedadas/${qid}/proponer`, a.token, cuerpo);
    const l = locales[0].id;
    assert.equal((await proponer({ local_id: "L010", hora: horaValida() })).status, 400, "Café de Oriente está fuera del radio");
    assert.equal((await proponer({ local_id: "L999", hora: horaValida() })).status, 400);
    assert.equal((await proponer({ local_id: "L000", hora: horaValida() })).status, 400, "Nova House no es sugerible aquí");
    assert.equal((await proponer({ local_id: l, hora: "2026-12-20T02:00:00Z" })).status, 400, "de madrugada");
    assert.equal((await proponer({ local_id: l, hora: new Date(Date.now() - 3 * 86_400_000).toISOString() })).status, 400, "en el pasado");
    assert.equal((await proponer({ local_id: l, hora: horaValida(60) })).status, 400, "dentro de dos meses");
    assert.equal((await proponer({ local_id: l, hora: "mañana a las 6" })).status, 400);
    const ok = await proponer({ local_id: l, hora: horaValida() });
    assert.equal(ok.status, 200);
    assert.equal(ok.json.estado, "propuesta");
  } finally { await app.cerrar(); }
});

test("ritmo: en un evento con DEMO=1 toda la sala comparte wifi: 30 altas demo desde una IP entran", async () => {
  const { app, alta } = await arrancar({ limites: {} });
  try {
    for (let i = 0; i < 30; i++) assert.ok((await alta(`demo-sala-${i}`, "Ana", {}, ip(30))).token, `alta ${i}`);
  } finally { await app.cerrar(); }
});

test("ritmo: por defecto caben 200 altas por IP y hora (una sala detrás del mismo NAT)", () => {
  assert.equal(configLimites({}, {}).altasIpHora, 200);
});

test("apple: al volver a entrar Apple no manda el nombre y aun así se recupera la cuenta", async () => {
  const f = firmador();
  const { app, llamar } = await arrancar({ appleVerificar: true, appleClaves: async () => [f.jwk] });
  try {
    const alta = (apple_user: string, nombre: string, extra: Record<string, unknown> = {}) =>
      llamar("POST", "/api/alta", undefined, { apple_user, nombre, identity_token: f.firmar(valido(apple_user)), ...extra });
    const sinNombre = await alta("vuelve-1", "");
    assert.equal(sinNombre.status, 400, "una cuenta nueva sin nombre no se crea");
    assert.equal(sinNombre.json.error, "Falta tu nombre.");
    const primera = await alta("vuelve-1", "Ana Real", { email: "Ana@Ejemplo.com" });
    assert.equal(primera.status, 200);
    const otra = await alta("vuelve-1", "");
    assert.equal(otra.status, 200, "sin nombre pero con token: es su cuenta");
    assert.equal(otra.json.usuario.id, primera.json.usuario.id);
    assert.equal(otra.json.usuario.nombre, "Ana Real", "no se pisa el nombre");
    const reg = app.db.prepare("SELECT * FROM registros WHERE email = ?").get("ana@ejemplo.com") as any;
    assert.equal(reg?.usuario, primera.json.usuario.id, "el correo de Apple cuenta como registro");
  } finally { await app.cerrar(); }
});
