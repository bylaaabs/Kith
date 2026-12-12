// Fallos de seguridad y robustez del servidor: tap sin quedada, textos con empresas, rutas demo, límites.
import { test } from "node:test";
import assert from "node:assert/strict";
import type { AddressInfo } from "node:net";
import { crearApp, type Opciones } from "./app.ts";

async function arrancar(o: Opciones = {}) {
  const app = await crearApp({ demo: true, retrasoKitMs: 20, esperaAgitarMs: 300, kitAgita: false, ...o });
  await new Promise<void>((r) => app.server.listen(0, "127.0.0.1", () => r()));
  const base = `http://127.0.0.1:${(app.server.address() as AddressInfo).port}`;
  const llamar = async (metodo: string, ruta: string, token?: string, body?: unknown, crudo?: string) => {
    const r = await fetch(base + ruta, {
      method: metodo,
      headers: { "content-type": "application/json", ...(token ? { authorization: `Bearer ${token}` } : {}) },
      body: crudo ?? (body === undefined ? undefined : JSON.stringify(body)),
    });
    return { status: r.status, json: (await r.json()) as any };
  };
  const entrar = async (persona_id: string) => (await llamar("POST", "/api/demo/entrar", undefined, { persona_id })).json.token as string;
  const alta = async (apple_user: string, nombre: string) => (await llamar("POST", "/api/alta", undefined, { apple_user, nombre })).json;
  return { app, base, llamar, entrar, alta };
}
const esperar = (ms: number) => new Promise((r) => setTimeout(r, ms));

test("tap: con un id suelto (sin quedada ni evento en común) no revela nada", async () => {
  const { app, llamar, alta } = await arrancar();
  try {
    const a = await alta("ap-tap", "Ana Real"), b = await alta("ap-tap2", "Bea Real");
    const kit = await llamar("POST", "/api/tap", a.token, { con: "R007" });
    assert.equal(kit.status, 403);
    assert.equal(kit.json.conexion, undefined);
    assert.equal((await llamar("POST", "/api/tap", a.token, { con: b.usuario.id })).status, 403);
    assert.equal((await llamar("GET", "/api/red", a.token)).json.length, 0);
  } finally { await app.cerrar(); }
});

test("tap: dentro de una quedada sin confirmar tampoco conecta", async () => {
  const { app, llamar, alta } = await arrancar();
  try {
    const a = await alta("ap-tap3", "Ana Real");
    const par = (await llamar("POST", "/api/demo/pareja", a.token, { a: a.usuario.id, b: "R030", match: true })).json;
    assert.equal((await llamar("POST", "/api/tap", a.token, { con: par.quedada_id })).status, 403);
  } finally { await app.cerrar(); }
});

test("tap: en una quedada confirmada la persona del kit sí contesta sola (demo con un iPhone)", async () => {
  const { app, llamar, entrar } = await arrancar();
  try {
    const t = await entrar("R010");
    const p = (await llamar("GET", "/api/propuestas", t)).json.propuestas[0];
    await llamar("POST", `/api/propuestas/${p.id}/responder`, t, { acepta: true });
    await esperar(150);
    const qid = (await llamar("GET", "/api/propuestas", t)).json.propuestas.find((x: any) => x.id === p.id).quedada_id;
    await llamar("POST", `/api/quedadas/${qid}/confirmar`, t);
    const r = (await llamar("POST", "/api/tap", t, { con: qid })).json;
    assert.equal(r.estado, "conectados");
    assert.ok(r.conexion.otra.nombre);
  } finally { await app.cerrar(); }
});

test("stub: las propuestas de todo el kit no sacan empresas ni nombres ni referencias (P26)", async () => {
  const { crearMotorStub } = await import("./motor-stub.ts");
  const { dataset } = await import("./kit.ts");
  const { identificables, esAnonimo } = await import("../agents/anonimato.ts");
  const motor = crearMotorStub({ personas: () => dataset.personas, relaciones: dataset.relaciones });
  const porId = new Map(dataset.personas.map((p) => [p.id, p]));
  let n = 0;
  for (const p of dataset.personas) {
    for (const pm of await motor.proponerPara(p.id)) {
      n++;
      const visible = [pm.porque_para_a, pm.porque_para_b, pm.pregunta, ...pm.citas.map((c) => c.texto)].join(" \n ");
      const prohibidos = identificables(p, porId.get(pm.b)!);
      assert.ok(esAnonimo(visible, prohibidos), `${p.id}>${pm.b} filtra identidad: ${visible}`);
      assert.doesNotMatch(visible, /\(P\d+\)/, "referencia interna P26");
    }
  }
  assert.ok(n > 50, `solo ${n} propuestas generadas`);
});

test("identificables: un usuario real también queda protegido (nombre completo y empresa)", async () => {
  const { identificables, esAnonimo } = await import("../agents/anonimato.ts");
  const { dataset } = await import("./kit.ts");
  const real = { ...dataset.personas[0], nombre: "Ana Quintero", empresaActual: { empresa_id: "X", empresa: "Kubbo", puesto: "CTO", inicio: "2020-01", fin: null, actual: true }, historial: [] };
  const prohibidos = identificables(real);
  assert.ok(!esAnonimo("Trabaja en Kubbo", prohibidos));
  assert.ok(!esAnonimo("Habla con Quintero", prohibidos));
  assert.ok(esAnonimo("Busca socio técnico", prohibidos));
});

test("demo/entrar solo con personas del kit y demo/pareja exige token de uno de los dos", async () => {
  const { app, llamar, alta } = await arrancar();
  try {
    const a = await alta("ap-d1", "Ana Real"), b = await alta("ap-d2", "Bea Real");
    assert.equal((await llamar("POST", "/api/demo/entrar", undefined, { persona_id: a.usuario.id })).status, 404, "no se entra como un usuario real");
    assert.equal((await llamar("POST", "/api/demo/entrar", undefined, { persona_id: "R001" })).status, 200);
    assert.equal((await llamar("POST", "/api/demo/pareja", undefined, { a: a.usuario.id, b: "R030" })).status, 401);
    assert.equal((await llamar("POST", "/api/demo/pareja", b.token, { a: a.usuario.id, b: "R030" })).status, 403, "un tercero no empareja a otros");
    assert.equal((await llamar("POST", "/api/demo/pareja", a.token, { a: a.usuario.id, b: "R030" })).status, 200);
  } finally { await app.cerrar(); }
});

test("reparto semanal: nadie recibe una propuesta de alguien que ya tiene 3 esa semana", async () => {
  const { semanaISO } = await import("./app.ts");
  const { app, llamar, alta } = await arrancar();
  try {
    const kits = app.db.prepare("SELECT id FROM usuarios WHERE kit = 1").all() as { id: string }[];
    const ins = app.db.prepare(`INSERT INTO propuestas (id, a, b, semana, puntuacion, porque_a, porque_b, pregunta, creada) VALUES (?, ?, ?, ?, 0, 'x', 'x', 'x', 1)`);
    for (const k of kits) for (let i = 0; i < 3; i++) ins.run(`PX${k.id}${i}`, k.id, `ZZ${i}`, semanaISO(Date.now()));
    const a = await alta("ap-cupo", "Ana Real");
    const r = (await llamar("GET", "/api/propuestas", a.token)).json;
    assert.equal(r.propuestas.length, 0, "todos los demás ya están al tope");
    assert.equal(r.nadie_encaja, true);
  } finally { await app.cerrar(); }
});

test("agitar: si el motor falla las filas no quedan reservadas y se empareja por la hora del servidor", async () => {
  const { app, llamar, entrar } = await arrancar({ esperaAgitarMs: 600 });
  try {
    const [ta, tb] = await Promise.all(["R070", "R071"].map(entrar));
    const ev = (await llamar("GET", "/api/eventos/actual", ta)).json;
    const original = app.motor.proponerSemana;
    app.motor.proponerSemana = async () => { throw new Error("motor caído"); };
    const t0 = Date.now();
    // Relojes de cliente muy distintos: el servidor los empareja por cuándo recibe cada agitado.
    const [ra, rb] = await Promise.all([
      llamar("POST", `/api/eventos/${ev.id}/agitar`, ta, { en: new Date(t0).toISOString() }),
      llamar("POST", `/api/eventos/${ev.id}/agitar`, tb, { en: new Date(t0 + 3_600_000).toISOString() }),
    ]);
    assert.ok(ra.status === 200 && rb.status === 200, `status ${ra.status}/${rb.status}`);
    const filas = app.db.prepare("SELECT con, propuesta_id FROM agitados WHERE evento = ?").all(ev.id) as { con: string | null; propuesta_id: string | null }[];
    assert.equal(filas.length, 2);
    assert.ok(filas.every((f) => f.con === "-" && !f.propuesta_id), "filas liberadas, sin propuesta");
    app.motor.proponerSemana = original;
    const [rc, rd] = await Promise.all([
      llamar("POST", `/api/eventos/${ev.id}/agitar`, ta, { en: new Date(t0).toISOString() }),
      llamar("POST", `/api/eventos/${ev.id}/agitar`, tb, { en: new Date(t0 + 3_600_000).toISOString() }),
    ]);
    assert.ok(rc.json.otro && rd.json.otro, "con el motor sano sí se emparejan, aunque los relojes del cliente difieran");
  } finally { await app.cerrar(); }
});

test("cuerpo: más de 64 KB da 413 y un cuerpo que no es objeto da 400", async () => {
  const { app, llamar, alta } = await arrancar();
  try {
    const a = await alta("ap-body", "Ana Real");
    assert.equal((await llamar("POST", "/api/repaso", a.token, { texto: "x".repeat(70_000) })).status, 413);
    assert.equal((await llamar("POST", "/api/repaso", a.token, undefined, "null")).status, 400);
    assert.equal((await llamar("POST", "/api/repaso", a.token, undefined, "[1,2]")).status, 400);
    assert.equal((await llamar("POST", "/api/repaso", a.token, { texto: "buscar socio" })).status, 200);
  } finally { await app.cerrar(); }
});

test("entradas con tipo equivocado dan 400 y no 500", async () => {
  const { app, llamar, entrar } = await arrancar();
  try {
    const t = await entrar("R010");
    const p = (await llamar("GET", "/api/propuestas", t)).json.propuestas[0];
    await llamar("POST", `/api/propuestas/${p.id}/responder`, t, { acepta: true });
    await esperar(150);
    const qid = (await llamar("GET", "/api/propuestas", t)).json.propuestas.find((x: any) => x.id === p.id).quedada_id;
    const local = (await llamar("GET", `/api/quedadas/${qid}`, t)).json.locales[0].id;
    assert.equal((await llamar("POST", `/api/quedadas/${qid}/proponer`, t, { local_id: local, hora: 12345 })).status, 400);
    assert.equal((await llamar("POST", `/api/quedadas/${qid}/proponer`, t, { local_id: { x: 1 }, hora: "2026-12-12T18:00:00Z" })).status, 400);
    await llamar("POST", `/api/quedadas/${qid}/confirmar`, t);
    assert.equal((await llamar("POST", `/api/quedadas/${qid}/llegado`, t, { ni_token: { x: 1 } })).status, 400);
    assert.equal((await llamar("POST", "/api/tap", t, { con: { x: 1 } })).status, 400);
  } finally { await app.cerrar(); }
});

test("kit: una persona usada una vez como login vuelve a contestar sola cuando pasan unos minutos sin actividad", async () => {
  let reloj = Date.parse("2026-12-12T12:00:00Z");
  const { app, llamar, entrar, alta } = await arrancar({ ahora: () => reloj });
  try {
    const a = await alta("ap-act", "Ana Real");
    const tk = await entrar("R030");
    reloj += 10 * 60_000; // nadie usa el token de R030 desde hace 10 minutos
    const par = (await llamar("POST", "/api/demo/pareja", a.token, { a: a.usuario.id, b: "R030", match: true })).json;
    await esperar(100); // la persona del kit acepta lo que propone Kith
    const q = (await llamar("GET", `/api/quedadas/${par.quedada_id}`, a.token)).json;
    assert.equal(q.otro_acepto, true, "R030 aceptó sola la propuesta de Kith");
    assert.equal((await llamar("POST", `/api/quedadas/${par.quedada_id}/confirmar`, a.token)).json.estado, "confirmada");
    assert.equal((await llamar("POST", "/api/tap", a.token, { con: par.quedada_id })).json.estado, "conectados");
    assert.ok(tk);
  } finally { await app.cerrar(); }
});

test("reinicio: lo que las personas del kit tenían pendiente se retoma al arrancar", async () => {
  const { mkdtempSync } = await import("node:fs");
  const { tmpdir } = await import("node:os");
  const db = `${mkdtempSync(`${tmpdir()}/kith-`)}/kith.db`;
  const uno = await arrancar({ db, retrasoKitMs: 60_000 });
  const t = await uno.entrar("R010");
  const p = (await uno.llamar("GET", "/api/propuestas", t)).json.propuestas[0];
  await uno.llamar("POST", `/api/propuestas/${p.id}/responder`, t, { acepta: true });
  await uno.app.cerrar(); // el servidor se reinicia antes de que la persona del kit conteste
  const dos = await arrancar({ db, retrasoKitMs: 20 });
  try {
    await esperar(200);
    const vista = (await dos.llamar("GET", "/api/propuestas", t)).json.propuestas.find((x: any) => x.id === p.id);
    assert.equal(vista.estado, "match", "la respuesta pendiente de la persona del kit se resolvió");
    const x = (await dos.llamar("GET", `/api/quedadas/${vista.quedada_id}`, t)).json;
    assert.equal(x.estado, "propuesta");
    assert.ok(x.local && x.hora);
  } finally { await dos.app.cerrar(); }
});

test("kit: una persona con el token en uso (otro iPhone) no contesta sola", async () => {
  const { app, llamar, entrar, alta } = await arrancar();
  try {
    const a = await alta("ap-act2", "Ana Real");
    const tk = await entrar("R030");
    await llamar("GET", "/api/yo", tk); // actividad reciente
    const par = (await llamar("POST", "/api/demo/pareja", a.token, { a: a.usuario.id, b: "R030", match: true })).json;
    await esperar(100);
    assert.equal((await llamar("GET", `/api/quedadas/${par.quedada_id}`, a.token)).json.otro_acepto, false);
  } finally { await app.cerrar(); }
});

test("tap: en una quedada cancelada responde 409 con su motivo, y una ya conectada devuelve la conexión", async () => {
  let reloj = Date.parse("2026-12-12T12:00:00Z");
  const { app, llamar, alta } = await arrancar({ ahora: () => reloj });
  try {
    const a = await alta("ap-tq1", "Ana Real"), b = await alta("ap-tq2", "Bea Real");
    const par = (await llamar("POST", "/api/demo/pareja", a.token, { a: a.usuario.id, b: b.usuario.id, match: true })).json;
    const qid = par.quedada_id;
    await llamar("POST", `/api/quedadas/${qid}/confirmar`, a.token);
    await llamar("POST", `/api/quedadas/${qid}/confirmar`, b.token);
    assert.equal((await llamar("GET", `/api/quedadas/${qid}`, a.token)).json.estado, "confirmada");
    // A pulsa: B ve en la quedada que A ya ha pulsado.
    assert.equal((await llamar("POST", "/api/tap", a.token, { con: qid })).json.estado, "esperando");
    assert.equal((await llamar("GET", `/api/quedadas/${qid}`, b.token)).json.otro_tap, true);
    assert.equal((await llamar("GET", `/api/quedadas/${qid}`, a.token)).json.otro_tap, undefined);
    const c = (await llamar("POST", "/api/tap", b.token, { con: qid })).json;
    assert.equal(c.estado, "conectados");
    // Pasada la ventana, reabrir la pantalla y pulsar sigue llevando a la misma conexión.
    reloj += 10 * 60_000;
    const otra = (await llamar("POST", "/api/tap", a.token, { con: qid })).json;
    assert.equal(otra.estado, "conectados");
    assert.equal(otra.conexion.id, c.conexion.id);
    assert.equal(otra.conexion.otra.id, b.usuario.id);

    const par2 = (await llamar("POST", "/api/demo/pareja", a.token, { a: a.usuario.id, b: "R030", match: true })).json;
    await llamar("POST", `/api/quedadas/${par2.quedada_id}/cancelar`, a.token);
    const r = await llamar("POST", "/api/tap", a.token, { con: par2.quedada_id });
    assert.equal(r.status, 409);
    assert.match(r.json.error, /cancelado/);
  } finally { await app.cerrar(); }
});

test("tap «cerca»: en demo conecta con alguien del kit que está en el evento; en modo real o sin check-in, no", async () => {
  {
    const { app, llamar, alta } = await arrancar({ kitAgita: true });
    try {
      const a = await alta("ap-cerca", "Ana Real");
      const ev = (await llamar("GET", "/api/eventos/actual", a.token)).json;
      assert.equal(ev.dentro, false);
      assert.equal((await llamar("POST", "/api/tap", a.token, { con: "cerca" })).status, 403, "sin check-in no hay evento en común");
      await llamar("POST", `/api/eventos/${ev.id}/checkin`, a.token);
      assert.equal((await llamar("GET", "/api/eventos/actual", a.token)).json.dentro, true);
      const r = (await llamar("POST", "/api/tap", a.token, { con: "cerca" })).json;
      assert.equal(r.estado, "conectados");
      assert.equal(r.conexion.origen, "evento");
      assert.ok(r.conexion.otra.nombre);
    } finally { await app.cerrar(); }
  }
  {
    const { app, llamar, alta } = await arrancar({ kitAgita: false });
    try {
      const a = await alta("ap-cerca2", "Ana Real");
      const ev = (await llamar("GET", "/api/eventos/actual", a.token)).json;
      await llamar("POST", `/api/eventos/${ev.id}/checkin`, a.token);
      assert.equal((await llamar("POST", "/api/tap", a.token, { con: "cerca" })).status, 400, "sin demo no se inventa a nadie");
      assert.equal((await llamar("GET", "/api/red", a.token)).json.length, 0);
    } finally { await app.cerrar(); }
  }
});
