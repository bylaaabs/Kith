// Bugs de QA del servidor: conexión de un café repetido, distancias entre ciudades, kit en modo real,
// /api/demo/pareja sin consentimiento, repetidos en las propuestas, ventana de llegada, salud, altas demo y presentaciones.
import { test } from "node:test";
import assert from "node:assert/strict";
import { readFileSync } from "node:fs";
import type { AddressInfo } from "node:net";
import { crearApp, type Opciones } from "./app.ts";
import { crearMotorStub } from "./motor-stub.ts";

const RED = JSON.parse(readFileSync(new URL("../data/demo/red-sembrada.json", import.meta.url), "utf8"));
const HORA = 3600000;

async function arrancar(o: Opciones = {}) {
  let t = o.ahora ? o.ahora() : Date.now();
  const app = await crearApp({ demo: true, retrasoKitMs: 20, aceptaCarlaMs: 30, esperaAgitarMs: 100, kitAgita: false, ...o, ahora: () => t });
  await new Promise<void>((r) => app.server.listen(0, "127.0.0.1", () => r()));
  const base = `http://127.0.0.1:${(app.server.address() as AddressInfo).port}`;
  const llamar = async (metodo: string, ruta: string, token?: string, body?: unknown) => {
    const r = await fetch(base + ruta, {
      method: metodo,
      headers: { "content-type": "application/json", ...(token ? { authorization: `Bearer ${token}` } : {}) },
      body: body === undefined ? undefined : JSON.stringify(body),
    });
    return { status: r.status, json: (await r.json()) as any };
  };
  const entrar = async (id: string) => (await llamar("POST", "/api/demo/entrar", undefined, { persona_id: id })).json.token as string;
  const alta = async (apple: string, nombre: string) => (await llamar("POST", "/api/alta", undefined, { apple_user: apple, nombre })).json;
  const perfil = (token: string) => llamar("POST", "/api/perfil", token, {
    busca: ["Busco a alguien de producto que me ayude con el roadmap"], ofrece: ["Puedo ayudar con datos y analítica"],
  });
  const avanzar = (ms: number) => { t += ms; };
  return { app, llamar, entrar, alta, perfil, avanzar };
}
const esperar = (ms: number) => new Promise((r) => setTimeout(r, ms));
// Real = ni DEMO=1 ni ATAJOS_DEMO=1.
const real = (o: Opciones = {}) => {
  delete process.env.DEMO;
  delete process.env.ATAJOS_DEMO;
  return arrancar({ demo: false, ...o });
};

test("un café nuevo de una pareja que ya se conocía queda guardado en su conexión (sitio, hora, origen y pregunta)", async () => {
  const { app, llamar, entrar } = await arrancar();
  try {
    const ana = RED.pareja.a as string, bruno = RED.pareja.b as string;
    const ta = await entrar(ana), tb = await entrar(bruno);
    const antes = (await llamar("GET", "/api/red", ta)).json.find((c: any) => c.otra.id === bruno);
    assert.ok(antes, "Ana y Bruno traen su café sembrado");
    const { quedada_id } = (await llamar("POST", "/api/demo/pareja", ta, { a: ana, b: bruno, match: true })).json;
    await llamar("POST", `/api/quedadas/${quedada_id}/confirmar`, ta);
    await llamar("POST", `/api/quedadas/${quedada_id}/confirmar`, tb);
    await llamar("POST", `/api/quedadas/${quedada_id}/llegado`, ta, {});
    await llamar("POST", `/api/quedadas/${quedada_id}/llegado`, tb, {});
    assert.equal((await llamar("POST", "/api/tap", ta, { con: quedada_id })).json.estado, "esperando");
    const r = (await llamar("POST", "/api/tap", tb, { con: quedada_id })).json;
    assert.equal(r.estado, "conectados");
    const q = (await llamar("GET", `/api/quedadas/${quedada_id}`, ta)).json;
    assert.equal(r.conexion.id, antes.id, "la misma conexión, no un duplicado");
    assert.equal(r.conexion.origen, "quedada");
    assert.equal(r.conexion.donde, q.local.nombre);
    assert.ok(r.conexion.pregunta);
    assert.ok(Date.parse(r.conexion.cuando) > Date.parse(antes.cuando));
    const red = (await llamar("GET", "/api/red", ta)).json.find((c: any) => c.otra.id === bruno);
    assert.equal(red.donde, q.local.nombre);
  } finally { await app.cerrar(); }
});

test("la distancia solo sale cuando los dos sois de la misma ciudad", async () => {
  const { app, llamar } = await arrancar();
  try {
    const yo = (await llamar("POST", "/api/demo/entrar", undefined, { persona_id: "R031" })).json;
    const props = (await llamar("GET", "/api/propuestas", yo.token)).json.propuestas as any[];
    const ev = (await llamar("GET", "/api/eventos/actual", yo.token)).json;
    const sala = (await llamar("GET", `/api/eventos/${ev.id}/sala`, yo.token)).json.propuestas as any[];
    const fichas = [...props, ...sala].map((p) => p.otro);
    assert.ok(fichas.length > 0);
    for (const f of fichas) assert.equal("distancia_km" in f, f.ciudad === yo.usuario.ciudad, `${f.ciudad}: ${f.distancia_km}`);
  } finally { await app.cerrar(); }
});

test("modo real: nadie del kit acepta, confirma, llega ni hace tap solo, y el evento no trae asistentes sembrados", async () => {
  const { app, llamar, alta, perfil } = await real();
  try {
    const salud = (await llamar("GET", "/api/salud")).json;
    assert.equal(salud.atajos, false);
    const u = await alta("ap-real-1", "Carla Real");
    assert.equal((await llamar("GET", "/api/eventos/actual", u.token)).json.asistentes, 0);
    await perfil(u.token);
    const props = (await llamar("GET", "/api/propuestas", u.token)).json.propuestas as any[];
    const delKit = props.find((p) => p.origen === "dataset");
    assert.ok(delKit, "el kit sigue saliendo como dataset");
    await llamar("POST", `/api/propuestas/${delKit.id}/responder`, u.token, { acepta: true });
    await esperar(120);
    const despues = (await llamar("GET", "/api/propuestas", u.token)).json.propuestas.find((p: any) => p.id === delKit.id);
    assert.equal(despues.estado, "aceptada", "la persona del kit no dice que sí por su cuenta");
    assert.deepEqual((await llamar("GET", "/api/quedadas", u.token)).json, []);
  } finally { await app.cerrar(); }
});

test("modo real: /api/demo/pareja no fuerza un match; crea una propuesta que la otra persona decide y respeta el tope", async () => {
  const { app, llamar, alta } = await real();
  try {
    const a = await alta("ap-par-a", "Ana Real"), b = await alta("ap-par-b", "Bea Real");
    const r = await llamar("POST", "/api/demo/pareja", a.token, { a: a.usuario.id, b: b.usuario.id, match: true });
    assert.equal(r.status, 200);
    assert.equal(r.json.quedada_id, undefined);
    const suya = (await llamar("GET", "/api/propuestas", b.token)).json.propuestas.find((p: any) => p.id === r.json.propuesta_id);
    assert.equal(suya.estado, "pendiente", "Bea todavía no ha dicho que sí");
    assert.equal((await llamar("POST", "/api/demo/pareja", a.token, { a: a.usuario.id, b: b.usuario.id, match: true })).status, 409);
    const fin = (await llamar("POST", `/api/propuestas/${suya.id}/responder`, b.token, { acepta: true })).json;
    assert.equal(fin.estado, "match", "con el sí de los dos, hay quedada");
  } finally { await app.cerrar(); }
});

test("las propuestas de la semana siguiente no repiten a quien ya conoces ni a quien pasaste", async () => {
  const { app, llamar, alta, perfil, avanzar } = await real();
  try {
    const u = await alta("ap-sem-1", "Carla Semana");
    await perfil(u.token);
    const s1 = (await llamar("GET", "/api/propuestas", u.token)).json.propuestas as any[];
    assert.equal(s1.length, 3);
    const yo = u.usuario.id;
    const otros = s1.map((p) => (app.db.prepare("SELECT a, b FROM propuestas WHERE id = ?").get(p.id) as any)).map((f) => (f.a === yo ? f.b : f.a));
    await llamar("POST", `/api/propuestas/${s1[0].id}/responder`, u.token, { acepta: false });
    await llamar("POST", `/api/propuestas/${s1[1].id}/responder`, u.token, { acepta: false });
    app.db.prepare("INSERT INTO conexiones (id, a, b, donde, cuando, origen) VALUES ('Cqa', ?, ?, 'Café', ?, 'quedada')").run(yo, otros[2], new Date().toISOString());
    avanzar(7 * 24 * HORA);
    const s2 = (await llamar("GET", "/api/propuestas", u.token)).json.propuestas as any[];
    const nuevos = s2.map((p) => (app.db.prepare("SELECT a, b FROM propuestas WHERE id = ?").get(p.id) as any)).map((f) => (f.a === yo ? f.b : f.a));
    assert.ok(nuevos.length > 0);
    for (const id of otros) assert.ok(!nuevos.includes(id), `${id} vuelve a salir`);
  } finally { await app.cerrar(); }
});

test("la sala del evento no propone a quien ya está en Tus kith", async () => {
  const { app, llamar, entrar } = await arrancar();
  try {
    const t = await entrar("R031");
    const conocidos = new Set(((await llamar("GET", "/api/red", t)).json as any[]).map((c) => c.otra.id));
    await llamar("GET", "/api/eventos/E001/sala", t);
    const otros = (app.db.prepare("SELECT a, b FROM propuestas WHERE (a = 'R031' OR b = 'R031') AND evento = 'E001'").all() as any[]).map((f) => (f.a === "R031" ? f.b : f.a));
    for (const id of otros) assert.ok(!conocidos.has(id), `${id} ya está en Tus kith`);
  } finally { await app.cerrar(); }
});

test("modo real: llegar y hacer tap solo cerca de la hora del café", async () => {
  const { app, llamar, alta, avanzar } = await real();
  try {
    const a = await alta("ap-hora-a", "Ana Hora"), b = await alta("ap-hora-b", "Bea Hora");
    const { propuesta_id } = (await llamar("POST", "/api/demo/pareja", a.token, { a: a.usuario.id, b: b.usuario.id })).json;
    const q = (await llamar("POST", `/api/propuestas/${propuesta_id}/responder`, b.token, { acepta: true })).json;
    const id = q.quedada_id as string;
    await llamar("POST", `/api/quedadas/${id}/confirmar`, a.token);
    const x = (await llamar("POST", `/api/quedadas/${id}/confirmar`, b.token)).json;
    assert.equal(x.estado, "confirmada");
    const r = await llamar("POST", `/api/quedadas/${id}/llegado`, a.token, {});
    assert.equal(r.status, 409, "horas antes del café todavía no se puede llegar");
    assert.equal((await llamar("POST", "/api/tap", a.token, { con: id })).status, 403);
    // A la hora del café, sí.
    const { creada } = app.db.prepare("SELECT creada FROM quedadas WHERE id = ?").get(id) as { creada: number };
    avanzar(Date.parse(x.hora) - creada);
    assert.equal((await llamar("POST", `/api/quedadas/${id}/llegado`, a.token, {})).status, 200);
    await llamar("POST", `/api/quedadas/${id}/llegado`, b.token, {});
    await llamar("POST", "/api/tap", a.token, { con: id });
    assert.equal((await llamar("POST", "/api/tap", b.token, { con: id })).json.estado, "conectados");
  } finally { await app.cerrar(); }
});

test("salud: sin clave de Claude y fuera de la demo, el motor real sale degradado y dice por qué", async () => {
  const clave = process.env.ANTHROPIC_API_KEY, token = process.env.ANTHROPIC_AUTH_TOKEN;
  delete process.env.ANTHROPIC_API_KEY; delete process.env.ANTHROPIC_AUTH_TOKEN;
  // Un motor "real" inyectado (el stub) basta: lo que se mira es la clave de Claude.
  const motorReal = crearMotorStub({ personas: () => [], relaciones: [] });
  const { app, llamar } = await real({ motorReal });
  try {
    const s = (await llamar("GET", "/api/salud")).json;
    assert.equal(s.motor, "real");
    assert.equal(s.motor_degradado, true);
    assert.match(s.motivo, /ANTHROPIC_API_KEY/);
  } finally {
    await app.cerrar();
    if (clave) process.env.ANTHROPIC_API_KEY = clave;
    if (token) process.env.ANTHROPIC_AUTH_TOKEN = token;
  }
});

test("con KITH_APPLE_VERIFICAR=1 y sin atajos de demo, una cuenta demo-… sin token de Apple no entra", async () => {
  const { app, llamar } = await real({ appleVerificar: true });
  try {
    const r = await llamar("POST", "/api/alta", undefined, { apple_user: "demo-cualquiera", nombre: "Spam" });
    assert.equal(r.status, 401);
  } finally { await app.cerrar(); }
});

test("con atajos de demo, la cuenta demo-… sigue entrando aunque se verifique Apple", async () => {
  const { app, llamar } = await arrancar({ appleVerificar: true });
  try {
    const r = await llamar("POST", "/api/alta", undefined, { apple_user: "demo-ensayo", nombre: "Ensayo" });
    assert.equal(r.status, 200);
  } finally { await app.cerrar(); }
});

test("café de una presentación: la quedada es a ciegas, sin nombre ni empresa de la otra persona", async () => {
  const { app, llamar, entrar, avanzar } = await arrancar();
  try {
    const ana = RED.pareja.a as string, bruno = RED.pareja.b as string, carla = RED.presentaciones[0].presentado as string;
    const ta = await entrar(ana), tb = await entrar(bruno);
    avanzar(23 * HORA);
    const s = (await llamar("GET", "/api/presentaciones", ta)).json[0];
    await llamar("POST", `/api/presentaciones/${s.id}/presentar`, ta, { con_cafe: true });
    await esperar(150);
    const p = (await llamar("GET", "/api/presentaciones", tb)).json.find((x: any) => x.id === s.id);
    assert.ok(p.quedada_id);
    const q = (await llamar("GET", `/api/quedadas/${p.quedada_id}`, tb)).json;
    assert.equal(q.a_ciegas, true);
    assert.equal(q.otra, undefined);
    assert.equal(q.otro.nombre, undefined);
    assert.ok(!JSON.stringify(q).includes(carla), "nada que identifique a Carla antes del tap");
  } finally { await app.cerrar(); }
});

test("si alguien está viendo como Carla, Carla no acepta sola la presentación", async () => {
  const { app, llamar, entrar, avanzar } = await arrancar();
  try {
    const ana = RED.pareja.a as string, carla = RED.presentaciones[0].presentado as string;
    const ta = await entrar(ana);
    await entrar(RED.pareja.b);
    const tc = await entrar(carla);
    avanzar(23 * HORA);
    await llamar("GET", "/api/yo", tc); // Carla sigue en uso
    const s = (await llamar("GET", "/api/presentaciones", ta)).json[0];
    await llamar("POST", `/api/presentaciones/${s.id}/presentar`, ta, { con_cafe: true });
    await esperar(150);
    const deCarla = (await llamar("GET", "/api/presentaciones", tc)).json.find((x: any) => x.id === s.id);
    assert.equal(deCarla.estado, "propuesta", "Carla decide desde su móvil");
  } finally { await app.cerrar(); }
});
