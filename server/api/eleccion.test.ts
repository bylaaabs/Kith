// Elección de 3 sobres entre 6 (#150), opt-in: solo con GET /api/propuestas?eleccion=1 y eleccion:true en el perfil.
import { test } from "node:test";
import assert from "node:assert/strict";
import type { AddressInfo } from "node:net";
import { crearApp, semanaISO } from "./app.ts";

const PERFIL = {
  rol: "Consultora de estrategia", ciudad: "Madrid",
  busca: ["Alguien que ya haya hecho lo que quiero hacer: pasar de consultoría a producto en una fintech"],
  ofrece: ["Ordenar un plan de negocio y preparar una presentación a inversores"],
  regla: "Que me diga qué necesita en la primera frase",
};

async function arrancar(opciones: { atajos?: boolean } = {}) {
  process.env.KITH_MOTOR = "stub";
  if (opciones.atajos) { delete process.env.DEMO; process.env.ATAJOS_DEMO = "1"; }
  const app = await crearApp({ demo: !opciones.atajos, retrasoKitMs: 20, esperaAgitarMs: 300, kitAgita: false });
  await new Promise<void>((r) => app.server.listen(0, "127.0.0.1", () => r()));
  const base = `http://127.0.0.1:${(app.server.address() as AddressInfo).port}`;
  const L = async (metodo: string, ruta: string, token?: string, body?: unknown) => {
    const r = await fetch(base + ruta, { method: metodo, headers: { "content-type": "application/json", ...(token ? { authorization: `Bearer ${token}` } : {}) }, body: body === undefined ? undefined : JSON.stringify(body) });
    return { s: r.status, j: (await r.json()) as any };
  };
  const nuevo = async (apple: string, nombre: string, eleccion = true) => {
    const alta = (await L("POST", "/api/alta", undefined, { apple_user: apple, nombre })).j;
    await L("POST", "/api/perfil", alta.token, { ...PERFIL, ...(eleccion ? { eleccion: true } : {}) });
    return { id: alta.usuario.id as string, t: alta.token as string };
  };
  const nPropias = (id: string) => (app.db.prepare("SELECT COUNT(*) AS n FROM propuestas WHERE (a = ? OR b = ?) AND semana = ? AND evento IS NULL").get(id, id, semanaISO(Date.now())) as any).n as number;
  const llenar = (id: string) => {
    const otros = (app.db.prepare("SELECT id FROM usuarios WHERE kit > 0 AND id != ? LIMIT 3").all(id) as any[]).map((f) => f.id);
    otros.forEach((o, i) => app.db.prepare(`INSERT INTO propuestas (id, a, b, semana, evento, porque_a, porque_b, pregunta, creada) VALUES (?, ?, ?, ?, NULL, 'x', 'x', 'x', ?)`)
      .run(`PLLENO-${id}-${i}`, id, o, semanaISO(Date.now()), Date.now() + i));
  };
  return { app, L, nuevo, nPropias, llenar };
}

const ids = (xs: any[]) => xs.map((x) => x.id as string);

test("sin ?eleccion=1: 3 como mucho y sin la clave eleccion (regresión TestFlight)", async () => {
  const { app, L, nuevo } = await arrancar();
  try {
    const u = await nuevo("demo-el-1", "Marina Prueba", false);
    const r = await L("GET", "/api/propuestas", u.t);
    assert.equal(r.s, 200);
    assert.ok(r.j.propuestas.length >= 1 && r.j.propuestas.length <= 3);
    assert.equal("eleccion" in r.j, false);
    assert.equal(r.j.nadie_encaja, false);
  } finally { await app.cerrar(); }
});

test("usuario nuevo: 6 candidatas, ninguna propuesta y la cuenta de la semana sigue en 0", async () => {
  const { app, L, nuevo, nPropias } = await arrancar();
  try {
    const u = await nuevo("demo-el-2", "Marina Prueba");
    const r = await L("GET", "/api/propuestas?eleccion=1", u.t);
    assert.equal(r.s, 200, JSON.stringify(r.j));
    assert.equal(r.j.eleccion.candidatas.length, 6);
    assert.equal(r.j.eleccion.pendiente, true);
    assert.equal(r.j.eleccion.elegir, 3);
    assert.equal(r.j.eleccion.motor_real, false);
    assert.equal(typeof r.j.eleccion.con_claude, "boolean");
    assert.equal(r.j.propuestas.length, 0);
    assert.equal(r.j.nadie_encaja, false);
    assert.equal(nPropias(u.id), 0);
    assert.ok(r.j.eleccion.candidatas.every((c: any) => c.estado === "pendiente"));
    assert.equal(new Set(ids(r.j.eleccion.candidatas)).size, 6);
  } finally { await app.cerrar(); }
});

test("elegir 3: pasan a propuestas, 3 quedan descartadas y la segunda entrada no pide elegir; es idempotente", async () => {
  const { app, L, nuevo, nPropias } = await arrancar();
  try {
    const u = await nuevo("demo-el-3", "Marina Prueba");
    const g = (await L("GET", "/api/propuestas?eleccion=1", u.t)).j;
    const elegidas = ids(g.eleccion.candidatas).slice(1, 4);
    const r = await L("POST", "/api/propuestas/elegir", u.t, { ids: elegidas });
    assert.equal(r.s, 200, JSON.stringify(r.j));
    assert.equal(r.j.eleccion, null);
    assert.deepEqual(ids(r.j.propuestas).sort(), [...elegidas].sort());
    assert.ok(r.j.propuestas.every((p: any) => p.estado === "pendiente"));
    assert.equal(nPropias(u.id), 3);
    const desc = (app.db.prepare("SELECT COUNT(*) AS n FROM propuestas WHERE a = ? AND evento = 'descartada'").get(u.id) as any).n;
    assert.equal(desc, 3);
    const otra = await L("GET", "/api/propuestas?eleccion=1", u.t);
    assert.equal(otra.j.eleccion, null);
    assert.deepEqual(ids(otra.j.propuestas).sort(), [...elegidas].sort());
    const repetida = await L("POST", "/api/propuestas/elegir", u.t, { ids: elegidas });
    assert.equal(repetida.s, 200);
    assert.deepEqual(ids(repetida.j.propuestas).sort(), [...elegidas].sort());
    // Sin el parámetro también salen las 3 elegidas, ni una más.
    assert.equal((await L("GET", "/api/propuestas", u.t)).j.propuestas.length, 3);
  } finally { await app.cerrar(); }
});

test("los no elegidos no dejan señal ni ocupan hueco al otro lado", async () => {
  const { app, L, nuevo, nPropias } = await arrancar();
  try {
    const u = await nuevo("demo-el-4", "Marina Prueba");
    const g = (await L("GET", "/api/propuestas?eleccion=1", u.t)).j;
    const cand = app.db.prepare("SELECT b FROM propuestas WHERE a = ? AND evento = 'candidata' ORDER BY creada").all(u.id).map((f: any) => f.b as string);
    const antes = cand.map(nPropias);
    const elegidas = ids(g.eleccion.candidatas).slice(0, 3);
    await L("POST", "/api/propuestas/elegir", u.t, { ids: elegidas });
    const descartadas = app.db.prepare("SELECT b FROM propuestas WHERE a = ? AND evento = 'descartada'").all(u.id).map((f: any) => f.b as string);
    assert.equal(descartadas.length, 3);
    for (const b of descartadas) assert.equal(nPropias(b), antes[cand.indexOf(b)], "la otra persona no gana ni pierde hueco");
    const senales = (app.motor.stub as any).senales as { tipo: string }[];
    assert.ok(!senales.some((s) => s.tipo === "pasa"), "descartar no es pasar");
  } finally { await app.cerrar(); }
});

test("si una candidata llena su semana: el GET la quita y el POST da 409 sin aplicar nada", async () => {
  const { app, L, nuevo, llenar, nPropias } = await arrancar();
  try {
    const u = await nuevo("demo-el-5", "Marina Prueba");
    const g = (await L("GET", "/api/propuestas?eleccion=1", u.t)).j;
    const cs = g.eleccion.candidatas as any[];
    const filas = app.db.prepare("SELECT id, b FROM propuestas WHERE a = ? AND evento = 'candidata' ORDER BY creada").all(u.id) as any[];
    // Entre medias se llena la de la primera elegida: 409 y nada cambia.
    llenar(filas[0].b);
    const r = await L("POST", "/api/propuestas/elegir", u.t, { ids: [cs[0].id, cs[1].id, cs[2].id] });
    assert.equal(r.s, 409, JSON.stringify(r.j));
    assert.equal(r.j.error, "Esa persona ya tiene sus 3 de esta semana.");
    assert.equal(nPropias(u.id), 0);
    assert.equal((app.db.prepare("SELECT COUNT(*) AS n FROM propuestas WHERE a = ? AND evento = 'candidata'").get(u.id) as any).n, 6);
    // La app vuelve a pedir el GET: la llena ya no está y quedan 5.
    const g2 = (await L("GET", "/api/propuestas?eleccion=1", u.t)).j;
    assert.equal(g2.eleccion.candidatas.length, 5);
    assert.ok(!ids(g2.eleccion.candidatas).includes(cs[0].id));
    // Si se llenan 2 más quedan 3 o menos: se convierten solas en propuestas.
    llenar(filas[1].b); llenar(filas[2].b);
    const g3 = (await L("GET", "/api/propuestas?eleccion=1", u.t)).j;
    assert.equal(g3.eleccion, null);
    assert.equal(g3.propuestas.length, 3);
  } finally { await app.cerrar(); }
});

test("errores: 400 por número o repetidos o tipo, 404 ajeno, 409 al responder una candidata", async () => {
  const { app, L, nuevo } = await arrancar();
  try {
    const u = await nuevo("demo-el-6", "Marina Prueba");
    const o = await nuevo("demo-el-7", "Bea Prueba");
    const g = (await L("GET", "/api/propuestas?eleccion=1", u.t)).j;
    const go = (await L("GET", "/api/propuestas?eleccion=1", o.t)).j;
    const c = ids(g.eleccion.candidatas);
    const corto = await L("POST", "/api/propuestas/elegir", u.t, { ids: [c[0], c[1]] });
    assert.equal(corto.s, 400); assert.equal(corto.j.error, "Elige exactamente 3 sobres.");
    assert.equal((await L("POST", "/api/propuestas/elegir", u.t, { ids: [c[0], c[0], c[1]] })).s, 400);
    assert.equal((await L("POST", "/api/propuestas/elegir", u.t, { ids: "P1" })).s, 400);
    assert.equal((await L("POST", "/api/propuestas/elegir", u.t, { ids: [c[0], c[1], 7] })).s, 400);
    const ajeno = await L("POST", "/api/propuestas/elegir", u.t, { ids: [c[0], c[1], go.eleccion.candidatas[0].id] });
    assert.equal(ajeno.s, 404); assert.equal(ajeno.j.error, "Ese sobre no es tuyo.");
    assert.equal((await L("POST", "/api/propuestas/elegir", u.t, { ids: [c[0], c[1], "P-no-existe"] })).s, 404);
    const resp = await L("POST", `/api/propuestas/${c[0]}/responder`, u.t, { acepta: true });
    assert.equal(resp.s, 409); assert.equal(resp.j.error, "Primero elige tus sobres.");
    assert.equal((await L("POST", `/api/propuestas/${c[0]}/deshacer`, u.t)).s, 409);
    // Tras elegir, una descartada tampoco se responde.
    await L("POST", "/api/propuestas/elegir", u.t, { ids: c.slice(0, 3) });
    const descartada = app.db.prepare("SELECT id FROM propuestas WHERE a = ? AND evento = 'descartada'").get(u.id) as any;
    assert.equal((await L("POST", `/api/propuestas/${descartada.id}/responder`, u.t, { acepta: true })).s, 409);
    // Sin candidatas pendientes el POST ya no es una elección nueva con otros ids.
    assert.equal((await L("POST", "/api/propuestas/elegir", u.t, { ids: c.slice(3, 6) })).s, 404);
  } finally { await app.cerrar(); }
});

test("equipo de la demo (sandbox): cartas directas con el resto del equipo, sin elección, y crecen al darse de alta otro", async () => {
  const { app, L, nuevo } = await arrancar({ atajos: true });
  try {
    const an = await nuevo("demo-antonio1", "antonio1");
    const al = await nuevo("demo-alvaro1", "Álvaro Carpintero 1");
    // Con un compañero: una carta, nunca sobres del kit ni elección.
    let r = await L("GET", "/api/propuestas?eleccion=1", al.t);
    assert.equal(r.s, 200, JSON.stringify(r.j));
    assert.equal(r.j.eleccion, null);
    assert.equal(r.j.propuestas.length, 1);
    // Entra un tercero (cualquier nombre acabado en 1): ya son dos cartas, para los dos que había.
    const ag = await nuevo("demo-angel1", "Ángel 1");
    r = await L("GET", "/api/propuestas?eleccion=1", al.t);
    assert.equal(r.j.eleccion, null);
    assert.equal(r.j.propuestas.length, 2);
    assert.equal((await L("GET", "/api/propuestas?eleccion=1", an.t)).j.propuestas.length, 2);
    // Nadie del kit: los otros de cada carta son del equipo.
    const equipo = new Set([an.id, al.id, ag.id]);
    for (const p of r.j.propuestas) {
      const fila = app.db.prepare("SELECT a, b FROM propuestas WHERE id = ?").get(p.id) as any;
      assert.ok(equipo.has(fila.a) && equipo.has(fila.b));
    }
    const kit = (app.db.prepare("SELECT COUNT(*) AS n FROM propuestas WHERE a = ? AND evento = 'candidata'").get(al.id) as any).n;
    assert.equal(kit, 0);
  } finally { await app.cerrar(); delete process.env.ATAJOS_DEMO; }
});

test("solicitud: si la otra persona ya ha dicho que sí, tu carta lleva te_lo_pide hasta que contestes", async () => {
  const { app, L, nuevo } = await arrancar({ atajos: true });
  try {
    const an = await nuevo("demo-antonio1", "antonio1");
    const al = await nuevo("demo-alvaro1", "alvaro1");
    const deAl = (await L("GET", "/api/propuestas?eleccion=1", al.t)).j.propuestas[0];
    assert.equal(deAl.te_lo_pide, undefined);
    const deAn = (await L("GET", "/api/propuestas?eleccion=1", an.t)).j.propuestas[0];
    assert.equal(deAn.id, deAl.id);
    assert.equal((await L("POST", `/api/propuestas/${deAn.id}/responder`, an.t, { acepta: true })).s, 200);
    const ahora = (await L("GET", "/api/propuestas?eleccion=1", al.t)).j.propuestas[0];
    assert.equal(ahora.te_lo_pide, true);
    assert.equal(ahora.estado, "pendiente");
    // Quien lo pidió no ve la marca en la suya.
    assert.equal((await L("GET", "/api/propuestas?eleccion=1", an.t)).j.propuestas[0].te_lo_pide, undefined);
    // Al aceptar: match y la marca se va.
    const acepta = await L("POST", `/api/propuestas/${deAl.id}/responder`, al.t, { acepta: true });
    assert.equal(acepta.s, 200, JSON.stringify(acepta.j));
    const tras = (await L("GET", "/api/propuestas?eleccion=1", al.t)).j.propuestas[0];
    assert.equal(tras.estado, "match");
    assert.equal(tras.te_lo_pide, undefined);
    assert.ok(app);
  } finally { await app.cerrar(); delete process.env.ATAJOS_DEMO; }
});

test("solicitud: si ya sois kith (tap o evento), la carta pendiente no lleva te_lo_pide", async () => {
  const { app, L, nuevo } = await arrancar({ atajos: true });
  try {
    const an = await nuevo("demo-antonio1", "antonio1");
    const al = await nuevo("demo-alvaro1", "alvaro1");
    const p = (await L("GET", "/api/propuestas?eleccion=1", an.t)).j.propuestas[0];
    assert.equal((await L("POST", `/api/propuestas/${p.id}/responder`, an.t, { acepta: true })).s, 200);
    app.db.prepare("INSERT INTO conexiones (id, a, b, donde, cuando, origen) VALUES ('Cx1', ?, ?, 'aquí', 0, 'tap')").run(an.id, al.id);
    const ahora = (await L("GET", "/api/propuestas?eleccion=1", al.t)).j.propuestas[0];
    assert.equal(ahora.estado, "pendiente");
    assert.equal(ahora.te_lo_pide, undefined);
  } finally { await app.cerrar(); delete process.env.ATAJOS_DEMO; }
});

test("equipo de la demo: el evento cuenta solo a los del equipo, no a la gente precargada", async () => {
  const { app, L, nuevo } = await arrancar({ atajos: true });
  try {
    const al = await nuevo("demo-alvaro1", "alvaro1");
    const ev = (await L("GET", "/api/eventos", al.t)).j.eventos;
    for (const e of ev) assert.ok(e.asistentes <= 1, `${e.id}: ${e.asistentes}`);
    const otro = await nuevo("demo-normal-9", "Marina Prueba", false);
    const deOtro = (await L("GET", "/api/eventos", otro.t)).j.eventos;
    assert.ok(deOtro.some((e: { asistentes: number }) => e.asistentes >= 30), "fuera del equipo se ve la sala entera");
  } finally { await app.cerrar(); delete process.env.ATAJOS_DEMO; }
});

test("con la semana llena, ?eleccion=1 no llama al motor y eleccion es null", async () => {
  const { app, L, nuevo, llenar } = await arrancar();
  try {
    const u = await nuevo("demo-el-8", "Marina Prueba", false);
    await L("GET", "/api/propuestas", u.t); // asegura la semana
    app.db.prepare("DELETE FROM propuestas WHERE a = ? OR b = ?").run(u.id, u.id);
    llenar(u.id);
    let llamadas = 0;
    const real = app.motor.proponerPara.bind(app.motor);
    app.motor.proponerPara = (...a: Parameters<typeof real>) => { llamadas++; return real(...a); };
    const r = await L("GET", "/api/propuestas?eleccion=1", u.t);
    assert.equal(r.s, 200);
    assert.equal(r.j.eleccion, null);
    assert.equal(r.j.propuestas.length, 3);
    assert.equal(llamadas, 0);
  } finally { await app.cerrar(); }
});

test("KITH_ELECCION=0: ?eleccion=1 se comporta como antes pero con eleccion: null", async () => {
  process.env.KITH_ELECCION = "0";
  const { app, L, nuevo } = await arrancar();
  try {
    const u = await nuevo("demo-el-9", "Marina Prueba");
    const r = await L("GET", "/api/propuestas?eleccion=1", u.t);
    assert.equal(r.s, 200);
    assert.equal(r.j.eleccion, null);
    assert.ok(r.j.propuestas.length >= 1 && r.j.propuestas.length <= 3);
    assert.equal("eleccion" in r.j, true);
  } finally { await app.cerrar(); delete process.env.KITH_ELECCION; }
});

test("el motor stub respeta cuantas: 6", async () => {
  const { app } = await arrancar();
  try {
    const kit = (app.db.prepare("SELECT id FROM usuarios WHERE kit > 0 LIMIT 1").get() as any).id as string;
    const tres = await app.motor.stub.proponerPara(kit);
    const seis = await app.motor.stub.proponerPara(kit, { cuantas: 6 });
    assert.equal(tres.length, 3);
    assert.equal(seis.length, 6);
    assert.deepEqual(seis.slice(0, 3).map((x) => x.b), tres.map((x) => x.b), "las 3 primeras son las de siempre");
  } finally { await app.cerrar(); }
});
