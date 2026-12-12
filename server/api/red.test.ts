// Tus kith: contacto opcional tras el tap, comunidad del encuentro, quién os presentó y si puedes hacer tap ahora.
import { test } from "node:test";
import assert from "node:assert/strict";
import type { AddressInfo } from "node:net";
import { crearApp } from "./app.ts";

async function arrancar() {
  const app = await crearApp({ demo: true, retrasoKitMs: 20, esperaAgitarMs: 300, kitAgita: false });
  await new Promise<void>((r) => app.server.listen(0, "127.0.0.1", () => r()));
  const base = `http://127.0.0.1:${(app.server.address() as AddressInfo).port}`;
  const llamar = async (metodo: string, ruta: string, token?: string, body?: unknown) => {
    const r = await fetch(base + ruta, { method: metodo, headers: { "content-type": "application/json", ...(token ? { authorization: `Bearer ${token}` } : {}) }, body: body === undefined ? undefined : JSON.stringify(body) });
    return { status: r.status, json: (await r.json()) as any };
  };
  const alta = async (apple_user: string, nombre: string) => (await llamar("POST", "/api/alta", undefined, { apple_user, nombre })).json;
  return { app, llamar, alta };
}

test("PUT /api/yo guarda el contacto opcional, lo normaliza y lo quita con vacío", async () => {
  const { app, llamar, alta } = await arrancar();
  try {
    const a = await alta("demo-red-1", "Ana Red");
    let r = await llamar("PUT", "/api/yo", a.token, { contacto: { linkedin: "https://es.linkedin.com/in/ana-red/?trk=x", email: " Ana@Ejemplo.COM " } });
    assert.equal(r.status, 200, JSON.stringify(r.json));
    assert.deepEqual(r.json.contacto, { linkedin: "https://www.linkedin.com/in/ana-red", email: "ana@ejemplo.com" });
    r = await llamar("PUT", "/api/yo", a.token, { contacto: { linkedin: "@ana-red" } });
    assert.equal(r.json.contacto.linkedin, "https://www.linkedin.com/in/ana-red");
    assert.equal(r.json.contacto.email, "ana@ejemplo.com", "lo que no se manda se conserva");
    for (const mal of [{ contacto: { email: "no-es-correo" } }, { contacto: { linkedin: "a b" } }, { contacto: "texto" }, {}]) {
      assert.equal((await llamar("PUT", "/api/yo", a.token, mal)).status, 400, JSON.stringify(mal));
    }
    r = await llamar("PUT", "/api/yo", a.token, { contacto: { email: "" } });
    assert.deepEqual(r.json.contacto, { linkedin: "https://www.linkedin.com/in/ana-red" });
    r = await llamar("PUT", "/api/yo", a.token, { contacto: null });
    assert.equal(r.json.contacto, undefined);
    assert.equal((await llamar("PUT", "/api/yo", a.token, { disponibilidad: ["lab-tarde"] })).json.disponibilidad[0], "lab-tarde");
  } finally { await app.cerrar(); }
});

test("tap con quedada: /api/tap/puedo, contacto solo de quien lo da, comunidad guardada", async () => {
  const { app, llamar, alta } = await arrancar();
  try {
    const a = await alta("demo-red-a", "Bruno Red"), b = await alta("demo-red-b", "Carla Red");
    await llamar("PUT", "/api/yo", b.token, { contacto: { email: "carla@ejemplo.com" } });
    const antes = (await llamar("GET", "/api/tap/puedo", a.token)).json;
    assert.deepEqual(antes, { puede: false, motivo: null });
    assert.equal((await llamar("GET", "/api/tap/puedo")).status, 401);

    const par = (await llamar("POST", "/api/demo/pareja", a.token, { a: a.usuario.id, b: b.usuario.id, match: true })).json;
    assert.ok(par.quedada_id, JSON.stringify(par));
    // Ni la ficha de la quedada ni la propuesta enseñan el contacto antes del tap.
    assert.ok(!JSON.stringify((await llamar("GET", `/api/quedadas/${par.quedada_id}`, a.token)).json).includes("carla@"));
    for (const t of [a.token, b.token]) assert.equal((await llamar("POST", `/api/quedadas/${par.quedada_id}/confirmar`, t)).status, 200);
    assert.deepEqual((await llamar("GET", "/api/tap/puedo", a.token)).json, { puede: true, motivo: "quedada" });

    assert.equal((await llamar("POST", "/api/tap", a.token, { con: b.usuario.id })).json.estado, "esperando");
    const tap = (await llamar("POST", "/api/tap", b.token, { con: a.usuario.id })).json;
    assert.equal(tap.estado, "conectados");

    const redA = (await llamar("GET", "/api/red", a.token)).json;
    assert.equal(redA.length, 1);
    assert.deepEqual(redA[0].otra.contacto, { email: "carla@ejemplo.com" });
    assert.equal(redA[0].comunidad, "Claude Community Madrid");
    const fila = app.db.prepare("SELECT comunidad FROM conexiones WHERE id = ?").get(redA[0].id) as any;
    assert.equal(fila.comunidad, "Claude Community Madrid", "se guarda al conectar");
    const redB = (await llamar("GET", "/api/red", b.token)).json;
    assert.equal(redB[0].otra.contacto, undefined, "Bruno no ha dado contacto");
    // Tras conectar, la quedada ya no habilita más taps.
    assert.equal((await llamar("GET", "/api/tap/puedo", a.token)).json.puede, false);
  } finally { await app.cerrar(); }
});

test("/api/tap/puedo es true dentro del evento de hoy", async () => {
  const { app, llamar, alta } = await arrancar();
  try {
    const a = await alta("demo-red-ev", "Eva Red");
    assert.equal((await llamar("POST", "/api/eventos/E001/checkin", a.token)).status, 200);
    assert.deepEqual((await llamar("GET", "/api/tap/puedo", a.token)).json, { puede: true, motivo: "evento" });
  } finally { await app.cerrar(); }
});

test("red sembrada: la comunidad es la del encuentro (Comunidad Nova → Nova), no la primera en común", async () => {
  const { app, llamar } = await arrancar();
  try {
    const t = (await llamar("POST", "/api/demo/entrar", undefined, { persona_id: "R031" })).json.token;
    const red = (await llamar("GET", "/api/red", t)).json as any[];
    const pareja = red.find((c) => c.id === "Cs-pareja");
    assert.ok(pareja, "R031 tiene el café de la pareja");
    assert.equal(pareja.donde, "Comunidad Nova");
    assert.equal(pareja.comunidad, "Nova");
    for (const c of red.filter((c) => /nova/i.test(c.donde))) assert.equal(c.comunidad, "Nova", c.id);
  } finally { await app.cerrar(); }
});

test("conexión de una presentación: dice quién os presentó", async () => {
  const { app, llamar, alta } = await arrancar();
  try {
    const ana = await alta("demo-pres-ana", "Ana Presenta"), bruno = await alta("demo-pres-bruno", "Bruno Recibe");
    const t = Date.now();
    app.db.prepare("INSERT INTO quedadas (id, propuesta_id, a, b, estado, creada) VALUES ('Q-pres', 'P-x', ?, 'R150', 'conectados', ?)").run(bruno.usuario.id, t);
    app.db.prepare(`INSERT INTO presentaciones (id, conexion_id, presenta, a_quien, presentado, porque, estado, quedada_id, creada)
      VALUES ('S-x', 'C-x', ?, ?, 'R150', 'porque sí', 'aceptada', 'Q-pres', ?)`).run(ana.usuario.id, bruno.usuario.id, t);
    app.db.prepare("INSERT INTO conexiones (id, a, b, donde, cuando, origen, quedada_id) VALUES ('C-pres', ?, 'R150', 'Café', ?, 'presentacion', 'Q-pres')")
      .run(bruno.usuario.id, new Date(t).toISOString());
    const red = (await llamar("GET", "/api/red", bruno.token)).json as any[];
    const c = red.find((x) => x.id === "C-pres");
    assert.equal(c.origen, "presentacion");
    assert.deepEqual(c.presentada_por, { id: ana.usuario.id, nombre: "Ana Presenta" });
  } finally { await app.cerrar(); }
});
