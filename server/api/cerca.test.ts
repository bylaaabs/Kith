// El día del café en el servidor real: la persona del kit no llega ni hace tap sola, y la quedada lo dice.
import { test } from "node:test";
import assert from "node:assert/strict";
import type { AddressInfo } from "node:net";

const esperar = (ms: number) => new Promise((r) => setTimeout(r, ms));

async function arrancar(demo: boolean, ahora?: () => number) {
  delete process.env.DEMO;
  delete process.env.ATAJOS_DEMO;
  process.env.KITH_MOTOR = "stub";
  const { crearApp } = await import("./app.ts");
  const app = await crearApp({ demo, retrasoKitMs: 20, kitAgita: false, ...(ahora ? { ahora } : {}) });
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
  return { app, llamar };
}

/** Alta real, acepta la primera propuesta (una persona del kit) y deja la quedada confirmada.
 *  En el servidor real la persona del kit no dice que sí sola (regla de QA): con `app`, el test pone su sí en la base. */
async function quedadaConKit(llamar: Awaited<ReturnType<typeof arrancar>>["llamar"], app?: Awaited<ReturnType<typeof arrancar>>["app"]) {
  const alta = (await llamar("POST", "/api/alta", undefined, { apple_user: `cerca-${Math.random()}`, nombre: "Prueba" })).json;
  const t = alta.token as string;
  await llamar("POST", "/api/perfil", t, { puesto: "Producto", empresa: "Acme", ciudad: "Madrid", sector: "Tecnología", nivel: "Senior", busca: ["Mentoría en producto"], ofrece: ["Diseño de producto"] });
  const p = (await llamar("GET", "/api/propuestas", t)).json.propuestas[0];
  assert.ok(p, "hay una propuesta");
  if (app) {
    const f = app.db.prepare("SELECT a FROM propuestas WHERE id = ?").get(p.id) as { a: string };
    app.db.prepare(`UPDATE propuestas SET resp_${f.a === alta.usuario.id ? "b" : "a"} = 1 WHERE id = ?`).run(p.id);
  }
  await llamar("POST", `/api/propuestas/${p.id}/responder`, t, { acepta: true });
  let qid: string | undefined;
  for (let i = 0; i < 40 && !qid; i++) {
    await esperar(25);
    qid = (await llamar("GET", "/api/propuestas", t)).json.propuestas.find((x: any) => x.id === p.id)?.quedada_id;
  }
  assert.ok(qid, "la persona del kit acepta y nace la quedada");
  if (app) {
    const x = app.db.prepare("SELECT a FROM quedadas WHERE id = ?").get(qid!) as { a: string };
    app.db.prepare(`UPDATE quedadas SET acepta_${x.a === alta.usuario.id ? "b" : "a"} = 1 WHERE id = ?`).run(qid!);
  }
  let qd: any;
  for (let i = 0; i < 40; i++) {
    qd = (await llamar("POST", `/api/quedadas/${qid}/confirmar`, t)).json;
    if (qd.estado === "confirmada") break;
    await esperar(25);
  }
  assert.equal(qd.estado, "confirmada");
  return { t, qid: qid!, qd };
}

test("servidor real: la persona del kit no finge llegar; tap solo tras «He llegado»; llegado es idempotente tras conectar", async () => {
  const { app, llamar } = await arrancar(false);
  try {
    const { t, qid, qd } = await quedadaConKit(llamar, app);
    assert.equal(qd.otro_sin_movil, true, "la quedada dice que la otra persona no lleva Kith en el móvil");
    // Hoy: la hora de la quedada se pone ahora para poder marcar la llegada.
    app.db.prepare("UPDATE quedadas SET hora = ? WHERE id = ?").run(new Date().toISOString(), qid);
    const antes = await llamar("POST", "/api/tap", t, { con: qid });
    assert.equal(antes.status, 409, "sin haber llegado no se conecta con quien no tiene iPhone");
    const ll = (await llamar("POST", `/api/quedadas/${qid}/llegado`, t, { ni_token: "TA" })).json;
    assert.equal(ll.yo_llegado, true);
    await esperar(120);
    const q2 = (await llamar("GET", `/api/quedadas/${qid}`, t)).json;
    assert.equal(q2.otro_llegado, false, "nadie finge que la persona del kit ha llegado");
    const tap = (await llamar("POST", "/api/tap", t, { con: qid })).json;
    assert.equal(tap.estado, "conectados", "quien está allí confirma el encuentro");
    const otra = await llamar("POST", `/api/quedadas/${qid}/llegado`, t, { ni_token: "TB" });
    assert.equal(otra.status, 200, "subir un token tras conectar no es un error");
    assert.equal(otra.json.estado, "conectados");
  } finally {
    await app.cerrar();
  }
});

test("servidor real: «He llegado» solo cerca de la hora del café; cancelada da 409", async () => {
  const { app, llamar } = await arrancar(false);
  try {
    const { t, qid } = await quedadaConKit(llamar, app);
    app.db.prepare("UPDATE quedadas SET hora = ? WHERE id = ?").run(new Date(Date.now() + 3 * 86_400_000).toISOString(), qid);
    const r = await llamar("POST", `/api/quedadas/${qid}/llegado`, t, {});
    assert.equal(r.status, 409);
    assert.match(r.json.error, /Aún no es la hora/);
    await llamar("POST", `/api/quedadas/${qid}/cancelar`, t);
    const c = await llamar("POST", `/api/quedadas/${qid}/llegado`, t, {});
    assert.equal(c.status, 409);
    assert.match(c.json.error, /cancelado/);
  } finally {
    await app.cerrar();
  }
});

test("demo: la persona del kit sigue llegando sola y la quedada dice otro_sin_movil", async () => {
  const { app, llamar } = await arrancar(true);
  try {
    const { t, qid, qd } = await quedadaConKit(llamar);
    assert.equal(qd.otro_sin_movil, true);
    await llamar("POST", `/api/quedadas/${qid}/llegado`, t, {});
    await esperar(120);
    assert.equal((await llamar("GET", `/api/quedadas/${qid}`, t)).json.otro_llegado, true);
  } finally {
    await app.cerrar();
  }
});

test("servidor real: un tap tardío sobre una quedada ya conectada devuelve la misma conexión", async () => {
  let desfase = 0;
  const { app, llamar } = await arrancar(false, () => Date.now() + desfase);
  try {
    const { t, qid } = await quedadaConKit(llamar, app);
    app.db.prepare("UPDATE quedadas SET hora = ? WHERE id = ?").run(new Date().toISOString(), qid);
    await llamar("POST", `/api/quedadas/${qid}/llegado`, t, {});
    const primero = (await llamar("POST", "/api/tap", t, { con: qid })).json;
    assert.equal(primero.estado, "conectados");
    desfase = 5 * 60_000; // fuera de la ventana de 30 s
    const tarde = (await llamar("POST", "/api/tap", t, { con: qid })).json;
    assert.equal(tarde.estado, "conectados");
    assert.equal(tarde.conexion.id, primero.conexion.id);
  } finally {
    await app.cerrar();
  }
});

test("servidor real: en la quedada del agitar (evento) el check-in cuenta como llegada", async () => {
  const { app, llamar } = await arrancar(false);
  try {
    const { t, qid } = await quedadaConKit(llamar, app);
    // La quedada del agitar no tiene hora: vale en cuanto nace.
    app.db.prepare("UPDATE quedadas SET local = ?, hora = NULL WHERE id = ?").run("L000", qid);
    const local = app.db.prepare("SELECT local FROM quedadas WHERE id = ?").get(qid) as { local: string };
    assert.equal(local.local, "L000");
    const r = await llamar("POST", "/api/tap", t, { con: qid });
    assert.equal(r.json.estado, "conectados");
  } finally {
    await app.cerrar();
  }
});
