// Pruebas por HTTP contra un servidor de prueba (SQLite en memoria, motor stub).
import { test } from "node:test";
import assert from "node:assert/strict";
import type { AddressInfo } from "node:net";
import { crearApp, type Opciones } from "./app.ts";
import { disponibilidadPorDefecto, horaParaQuedada, HUECOS } from "./huecos.ts";

async function arrancar(o: Opciones = {}) {
  const app = await crearApp({ demo: true, retrasoKitMs: 20, esperaAgitarMs: 300, kitAgita: false, ...o });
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
  const entrar = async (persona_id: string) => (await llamar("POST", "/api/demo/entrar", undefined, { persona_id })).json.token as string;
  return { app, llamar, entrar };
}
const esperar = (ms: number) => new Promise((r) => setTimeout(r, ms));
// Hora válida para /proponer (franja de tarde en Madrid, invierno o verano) a unos días vista; las fijas caducan.
const horaFutura = (dias: number) => { const d = new Date(Date.now() + dias * 86_400_000); return new Date(Date.UTC(d.getUTCFullYear(), d.getUTCMonth(), d.getUTCDate(), 16, 30)).toISOString(); };
const otroDeLaPropuesta = (app: any, pid: string, yo: string) => {
  const p = app.db.prepare("SELECT a, b FROM propuestas WHERE id = ?").get(pid);
  return p.a === yo ? p.b : p.a;
};

test("recorrido completo con dos móviles: propuesta → match → quedada → llegado → tap → red → valoración", async () => {
  const { app, llamar, entrar } = await arrancar();
  try {
    assert.equal((await llamar("GET", "/api/salud")).json.demo, true);
    assert.equal((await llamar("GET", "/api/propuestas")).status, 401);

    const ta = await entrar("R007");
    const { json: sem } = await llamar("GET", "/api/propuestas", ta);
    assert.ok(sem.propuestas.length > 0 && sem.propuestas.length <= 3);
    for (const x of sem.propuestas) {
      for (const n of [x.encaje_para_ti, x.encaje_para_el_otro]) assert.ok(Number.isInteger(n) && n >= 0 && n <= 100, `encaje ${n}`);
      for (const l of [...x.te_aporta, ...x.le_aportas]) assert.ok(l.split(" ").length <= 3, `etiqueta larga: ${l}`);
      assert.ok(x.te_aporta.length >= 1 && x.te_aporta.length <= 3 && x.le_aportas.length <= 3);
    }
    assert.equal(sem.nadie_encaja, false);
    const p = sem.propuestas[0];
    assert.equal(p.estado, "pendiente");
    assert.ok(p.porque_para_ti && p.porque_para_el_otro && p.pregunta);
    assert.equal(p.otro.nombre, undefined, "la ficha no revela el nombre");

    const idB = otroDeLaPropuesta(app, p.id, "R007");
    const tb = await entrar(idB); // controlado desde otro móvil: no contesta solo
    assert.equal((await llamar("POST", `/api/propuestas/${p.id}/responder`, ta, { acepta: true })).json.estado, "aceptada");
    await esperar(80);
    const vistaB = (await llamar("GET", "/api/propuestas", tb)).json.propuestas.find((x: any) => x.id === p.id);
    assert.equal(vistaB.estado, "pendiente");
    const match = (await llamar("POST", `/api/propuestas/${p.id}/responder`, tb, { acepta: true })).json;
    assert.equal(match.estado, "match");
    const qid = match.quedada_id;
    assert.ok(qid);

    let qa = (await llamar("GET", `/api/quedadas/${qid}`, ta)).json;
    assert.equal(qa.estado, "propuesta", "Kith ya trae sitio y hora");
    assert.equal(qa.propuesta_por, "kith");
    assert.ok(qa.locales.length > 0 && qa.locales[0].patrocinado);
    // "Cambiar": A propone otro sitio y hora y manda la lógica de siempre.
    const hora = horaFutura(2);
    qa = (await llamar("POST", `/api/quedadas/${qid}/proponer`, ta, { local_id: qa.locales[0].id, hora })).json;
    assert.equal(qa.estado, "propuesta");
    assert.equal(qa.propuesta_por_mi, true);
    assert.equal(qa.propuesta_por, "yo");
    assert.equal(qa.yo_acepto, undefined);
    assert.equal((await llamar("POST", `/api/quedadas/${qid}/confirmar`, ta)).status, 409);
    const qb = (await llamar("POST", `/api/quedadas/${qid}/confirmar`, tb)).json;
    assert.equal(qb.estado, "confirmada");
    assert.equal(qb.local.id, qa.locales[0].id);
    assert.equal(qb.hora, hora);

    qa = (await llamar("POST", `/api/quedadas/${qid}/llegado`, ta, { ni_token: "TOKEN_A" })).json;
    assert.equal(qa.estado, "llegado");
    assert.equal(qa.otro_ni_token, undefined);
    const qb2 = (await llamar("POST", `/api/quedadas/${qid}/llegado`, tb, { ni_token: "TOKEN_B" })).json;
    assert.equal(qb2.otro_ni_token, "TOKEN_A");
    assert.equal((await llamar("GET", `/api/quedadas/${qid}`, ta)).json.otro_ni_token, "TOKEN_B");

    assert.equal((await llamar("POST", "/api/tap", ta, { con: idB })).json.estado, "esperando");
    const tapB = (await llamar("POST", "/api/tap", tb, { con: "R007" })).json;
    assert.equal(tapB.estado, "conectados");
    assert.equal(tapB.conexion.otra.id, "R007");
    assert.ok(tapB.conexion.otra.nombre);
    assert.equal(tapB.conexion.origen, "quedada");
    assert.equal((await llamar("POST", "/api/tap", ta, { con: idB })).json.estado, "conectados", "el primero se entera al repetir");
    assert.equal((await llamar("GET", `/api/quedadas/${qid}`, ta)).json.estado, "conectados");
    const tarde = await llamar("POST", `/api/quedadas/${qid}/cancelar`, tb);
    assert.equal(tarde.status, 409, "ya conectados, el café cuenta y no se cancela");
    assert.equal((await llamar("GET", `/api/quedadas/${qid}`, ta)).json.estado, "conectados");

    const red = (await llamar("GET", "/api/red", ta)).json.filter((c: any) => c.origen === "quedada"); // la demo siembra más encuentros
    assert.equal(red.length, 1);
    assert.equal(red[0].otra.id, idB);
    const senales: string[] = [];
    const registrar = app.motor.registrarSenal;
    app.motor.registrarSenal = (s) => { senales.push(s.tipo); registrar(s); };
    const val = (await llamar("POST", `/api/conexiones/${red[0].id}/valoracion`, ta, { servido: true })).json;
    assert.equal(val.servido, true);
    // Repetir o cambiar la valoración guarda el último valor pero no suma más señales al motor.
    await llamar("POST", `/api/conexiones/${red[0].id}/valoracion`, ta, { servido: true });
    const cambio = (await llamar("POST", `/api/conexiones/${red[0].id}/valoracion`, ta, { servido: false })).json;
    assert.equal(cambio.servido, false);
    assert.deepEqual(senales, ["servido"]);
    assert.equal((await llamar("GET", "/api/red", tb)).json.find((c: any) => c.id === red[0].id).servido, undefined, "es privada");
  } finally {
    await app.cerrar();
  }
});

test("un solo móvil: la persona del kit acepta, propone sitio, llega y hace tap sola", async () => {
  const { app, llamar, entrar } = await arrancar();
  try {
    const t = await entrar("R010");
    const p = (await llamar("GET", "/api/propuestas", t)).json.propuestas[0];
    assert.equal((await llamar("POST", `/api/propuestas/${p.id}/responder`, t, { acepta: true })).json.estado, "aceptada");
    await esperar(150);
    const vista = (await llamar("GET", "/api/propuestas", t)).json.propuestas.find((x: any) => x.id === p.id);
    assert.equal(vista.estado, "match");
    let qd = (await llamar("GET", `/api/quedadas/${vista.quedada_id}`, t)).json;
    assert.equal(qd.estado, "propuesta");
    assert.equal(qd.propuesta_por_mi, false);
    assert.ok(qd.local && qd.hora);
    assert.equal((await llamar("POST", `/api/quedadas/${qd.id}/confirmar`, t)).json.estado, "confirmada");
    await llamar("POST", `/api/quedadas/${qd.id}/llegado`, t, {});
    await esperar(80);
    qd = (await llamar("GET", `/api/quedadas/${qd.id}`, t)).json;
    assert.equal(qd.otro_llegado, true);
    const tap = (await llamar("POST", "/api/tap", t, { con: qd.id })).json;
    assert.equal(tap.estado, "conectados");
    assert.equal((await llamar("GET", "/api/red", t)).json.filter((c: any) => c.origen === "quedada").length, 1);
  } finally {
    await app.cerrar();
  }
});

test("el tap caduca si el otro tarda más de 30 s", async () => {
  let reloj = Date.parse("2026-12-12T12:00:00Z");
  const { app, llamar, entrar } = await arrancar({ ahora: () => reloj });
  try {
    const ta = await entrar("R020"), tb = await entrar("R021");
    assert.equal((await llamar("POST", "/api/tap", ta, { con: "R021" })).json.estado, "esperando");
    reloj += 31_000;
    assert.equal((await llamar("POST", "/api/tap", tb, { con: "R020" })).json.estado, "esperando");
    reloj += 10_000;
    const r = (await llamar("POST", "/api/tap", ta, { con: "R021" })).json;
    assert.equal(r.estado, "conectados");
    assert.equal(r.conexion.origen, "evento"); // los dos sembrados en el evento de hoy
  } finally {
    await app.cerrar();
  }
});

test("agitar empareja a dos que agitan en ±3 s y a nadie más", async () => {
  const { app, llamar, entrar } = await arrancar();
  try {
    const [ta, tb, tc, td] = await Promise.all(["R050", "R051", "R052", "R053"].map(entrar));
    const ev = (await llamar("GET", "/api/eventos/actual", ta)).json;
    assert.equal(ev.nombre, "Hackathon Claude × Nova");
    assert.ok(Math.abs(ev.lat - 40.4498) < 0.001 && Math.abs(ev.lon + 3.7085) < 0.001 && ev.radio_m === 250);
    assert.equal(ev.dentro, false, "aún sin check-in");
    assert.equal((await llamar("POST", `/api/eventos/${ev.id}/checkin`, ta)).json.ok, true);
    assert.equal((await llamar("GET", "/api/eventos/actual", ta)).json.dentro, true);

    const t0 = Date.now();
    const [ra, rb] = await Promise.all([
      llamar("POST", `/api/eventos/${ev.id}/agitar`, ta, { en: new Date(t0).toISOString() }),
      llamar("POST", `/api/eventos/${ev.id}/agitar`, tb, { en: new Date(t0 + 2500).toISOString() }),
    ]);
    assert.ok(ra.json.otro && rb.json.otro);
    assert.equal(ra.json.propuesta.id, rb.json.propuesta.id);
    assert.equal(ra.json.propuesta.estado, "match");

    // El servidor empareja por la hora a la que recibe cada agitado: el segundo llega cuando el primero ya se rindió.
    const rc = await llamar("POST", `/api/eventos/${ev.id}/agitar`, tc, { en: new Date(t0 + 60_000).toISOString() });
    await esperar(100);
    const rd = await llamar("POST", `/api/eventos/${ev.id}/agitar`, td, { en: new Date(t0 + 60_100).toISOString() });
    assert.deepEqual(rc.json, {});
    assert.deepEqual(rd.json, {});

    const sala = (await llamar("GET", `/api/eventos/${ev.id}/sala`, tc)).json;
    assert.ok(Array.isArray(sala.propuestas));
  } finally {
    await app.cerrar();
  }
});

test("locales: patrocinados con más puja primero y nunca fuera de la distancia máxima", async () => {
  const { app, llamar, entrar } = await arrancar();
  try {
    const t = await entrar("R007");
    const ls = (await llamar("GET", "/api/locales", t)).json;
    assert.ok(ls.length > 0);
    assert.ok(!ls.some((l: any) => l.id === "L010"), "el lejano no sale aunque puje más");
    const pat = ls.filter((l: any) => l.patrocinado);
    assert.deepEqual(ls.slice(0, pat.length), pat, "patrocinados delante");
    assert.equal(pat[0].id, "L001");
    // Sin quedada no hay "otro": solo mis minutos (DEMO=1 inventa mi zona por id).
    assert.ok(ls.every((l: any) => l.minutos_a > 0 && l.minutos_b === undefined));
  } finally {
    await app.cerrar();
  }
});

test("modo dos iPhone: /api/demo/pareja crea una propuesta mutua y alta + entrevista guardan el perfil", async () => {
  const { app, llamar, entrar } = await arrancar();
  try {
    const alta = (await llamar("POST", "/api/alta", undefined, { apple_user: "apple-1", nombre: "Ana" })).json;
    assert.match(alta.usuario.id, /^U/);
    let r: any = { json: { terminado: false } };
    const historial: any[] = [];
    for (const resp of ["socios técnicos para mi startup", "producto y fundraising", "directo y con contexto"]) {
      r = await llamar("POST", "/api/entrevista/turno", alta.token, { historial });
      historial.push({ quien: "agente", texto: r.json.pregunta }, { quien: "yo", texto: resp });
    }
    r = await llamar("POST", "/api/entrevista/turno", alta.token, { historial });
    assert.equal(r.json.terminado, true);
    assert.deepEqual(r.json.usuario.busca, ["socios técnicos para mi startup"]);
    assert.equal(r.json.usuario.regla, "directo y con contexto");

    const tb = await entrar("R030");
    const par = (await llamar("POST", "/api/demo/pareja", alta.token, { a: alta.usuario.id, b: "R030", match: true })).json;
    assert.ok(par.propuesta_id && par.quedada_id);
    const qs = (await llamar("GET", "/api/quedadas", tb)).json;
    assert.equal(qs[0].id, par.quedada_id);
  } finally {
    await app.cerrar();
  }
});

test("aportes: cruza lo que busca uno con lo que ofrece el otro y escala el encaje a 0-100", async () => {
  const { aportes, aPorcentaje } = await import("./aportes.ts");
  const yo = { busca: [{ etiqueta: "mentoria", prioridad: 3 }, { etiqueta: "dom_producto", prioridad: 2 }], ofrece: [{ etiqueta: "dom_diseno" }] };
  const otro = { busca: [{ etiqueta: "dom_diseno", prioridad: 3 }], ofrece: [{ etiqueta: "dom_producto" }, { etiqueta: "mentoria" }, { etiqueta: "dom_logistica" }] };
  assert.deepEqual(aportes(yo, otro), { te_aporta: ["Mentoría", "Producto"], le_aportas: ["Diseño y UX"] });
  assert.equal(aPorcentaje(0.8), 80);
  assert.equal(aPorcentaje(5, "claude"), 100);
  assert.equal(aPorcentaje(3, "claude"), 50);
  assert.ok(aPorcentaje(0, "stub") === 0 && aPorcentaje(10, "stub")! > 80);
});

test("propuestas: el encaje y los chips salen siempre, aunque la fila no tenga encaje guardado", async () => {
  const { app, llamar, entrar } = await arrancar();
  try {
    const t = await entrar("R007");
    await llamar("GET", "/api/propuestas", t);
    app.db.prepare("UPDATE propuestas SET encaje_a = NULL, encaje_b = NULL").run();
    const { json } = await llamar("GET", "/api/propuestas", t);
    assert.ok(json.propuestas.length > 0);
    for (const x of json.propuestas) {
      for (const n of [x.encaje_para_ti, x.encaje_para_el_otro]) assert.ok(Number.isInteger(n) && n > 0 && n <= 100, `encaje ${n}`);
      assert.ok(x.te_aporta.length >= 1 && x.le_aportas.length >= 1);
    }
    const ev = await llamar("GET", "/api/eventos/actual", t);
    assert.equal(ev.json.id, "E001");
  } finally { await app.cerrar(); }
});

test("tap de una pareja ya conectada en un ensayo: los dos reciben 'conectados' dentro de la ventana", async () => {
  let reloj = Date.parse("2026-12-12T12:00:00Z");
  const { app, llamar, entrar } = await arrancar({ ahora: () => reloj });
  try {
    const ta = await entrar("R030"), tb = await entrar("R031");
    assert.equal((await llamar("POST", "/api/tap", ta, { con: "R031" })).json.estado, "esperando");
    const primera = (await llamar("POST", "/api/tap", tb, { con: "R030" })).json;
    assert.equal(primera.estado, "conectados");
    reloj += 10 * 60_000; // el ensayo fue hace 10 minutos: la conexión ya existe en la BD
    assert.equal((await llamar("POST", "/api/tap", ta, { con: "R031" })).json.estado, "esperando");
    reloj += 2_000;
    const b = (await llamar("POST", "/api/tap", tb, { con: "R030" })).json;
    assert.equal(b.estado, "conectados");
    assert.equal(b.conexion.id, primera.conexion.id, "devuelve la conexión del ensayo");
    reloj += 2_000;
    const a = (await llamar("POST", "/api/tap", ta, { con: "R031" })).json; // A sigue preguntando
    assert.equal(a.estado, "conectados");
    assert.equal(a.conexion.id, primera.conexion.id);
    reloj += 31_000;
    assert.equal((await llamar("POST", "/api/tap", ta, { con: "R031" })).json.estado, "esperando", "pasada la ventana hace falta otro tap");
  } finally {
    await app.cerrar();
  }
});

test("agitar: si el segundo llega tarde nadie se empareja con el kit ni con una fila muerta", async () => {
  let reloj = Date.parse("2026-12-12T12:00:00Z");
  const { app, llamar, entrar } = await arrancar({ ahora: () => reloj, esperaAgitarMs: 200 });
  try {
    const [ta, tb] = await Promise.all(["R060", "R061"].map(entrar));
    const ev = (await llamar("GET", "/api/eventos/actual", ta)).json;
    const t0 = reloj;
    const ra = (await llamar("POST", `/api/eventos/${ev.id}/agitar`, ta, { en: new Date(t0).toISOString() })).json;
    assert.deepEqual(ra, {}, "A se rinde tras la espera y no le toca nadie del kit");
    reloj += 1_000;
    const rb = (await llamar("POST", `/api/eventos/${ev.id}/agitar`, tb, { en: new Date(t0 + 1_000).toISOString() })).json;
    assert.deepEqual(rb, {}, "B no se empareja con la fila de A, que ya contestó");
    const filas = app.db.prepare("SELECT con FROM agitados WHERE evento = ?").all(ev.id) as { con: string }[];
    assert.ok(filas.every((f) => f.con === "-"), "las dos filas quedan cerradas");
    const props = app.db.prepare("SELECT COUNT(*) AS n FROM propuestas WHERE evento = ?").get(ev.id) as { n: number };
    assert.equal(props.n, 0);
  } finally {
    await app.cerrar();
  }
});

test("agitar: el segundo iPhone que llega tarde a la red, dentro de la espera, empareja con el primero", async () => {
  const { app, llamar, entrar } = await arrancar({ esperaAgitarMs: 1_500 });
  try {
    const [ta, tb] = await Promise.all(["R062", "R063"].map(entrar));
    const ev = (await llamar("GET", "/api/eventos/actual", ta)).json;
    const t0 = Date.now();
    const pa = llamar("POST", `/api/eventos/${ev.id}/agitar`, ta, { en: new Date(t0).toISOString() });
    await esperar(400);
    const rb = (await llamar("POST", `/api/eventos/${ev.id}/agitar`, tb, { en: new Date(t0 + 2_500).toISOString() })).json;
    const ra = (await pa).json;
    assert.ok(ra.otro && rb.otro);
    assert.equal(ra.propuesta.id, rb.propuesta.id);
    assert.ok(ra.propuesta.quedada_id, "el agitar crea una quedada para el tap");
  } finally {
    await app.cerrar();
  }
});

test("/api/salud: demo solo si el servidor arrancó en demo", async () => {
  const { app, llamar } = await arrancar();
  try {
    const s = (await llamar("GET", "/api/salud")).json;
    assert.equal(s.demo, true);
    assert.equal(typeof s.motor_degradado, "boolean");
  } finally {
    await app.cerrar();
  }
});

test("disponibilidad: el alta y PUT /api/yo la guardan; el kit tiene una fija por su id", async () => {
  const { llamar, entrar, app } = await arrancar();
  try {
    const alta = (await llamar("POST", "/api/alta", undefined, { apple_user: "apple-disp", nombre: "Ana", disponibilidad: ["fin-tarde", "x", "lab-manana"] })).json;
    assert.deepEqual(alta.usuario.disponibilidad, ["lab-manana", "fin-tarde"], "filtra y ordena las franjas");
    const yo = (await llamar("PUT", "/api/yo", alta.token, { disponibilidad: ["lab-comida"] })).json;
    assert.deepEqual(yo.disponibilidad, ["lab-comida"]);
    assert.deepEqual((await llamar("GET", "/api/yo", alta.token)).json.disponibilidad, ["lab-comida"]);
    assert.equal((await llamar("PUT", "/api/yo", alta.token, {})).status, 400);
    const kit = (await llamar("GET", "/api/yo", await entrar("R010"))).json;
    assert.deepEqual(kit.disponibilidad, disponibilidadPorDefecto("R010"));
    assert.ok(kit.disponibilidad.length >= 2 && kit.disponibilidad.some((h: string) => h.startsWith("lab-")));
    assert.ok(app.db);
  } finally {
    await app.cerrar();
  }
});

test("franjas: primera común en 7 días (hora de Madrid), si no la de cualquiera, si no mañana a las 18:00", () => {
  const jueves = Date.parse("2026-12-10T08:00:00Z"); // jueves 10 dic, 9:00 en Madrid
  assert.deepEqual(horaParaQuedada(["lab-tarde", "fin-manana"], ["fin-manana", "lab-tarde"], jueves), { hora: "2026-12-10T17:00:00.000Z", comun: true });
  assert.deepEqual(horaParaQuedada(["fin-manana"], ["fin-manana", "lab-comida"], jueves), { hora: "2026-12-12T09:00:00.000Z", comun: true });
  assert.deepEqual(horaParaQuedada(["lab-comida"], ["fin-tarde"], jueves), { hora: "2026-12-10T12:30:00.000Z", comun: false });
  assert.deepEqual(horaParaQuedada([], [], jueves), { hora: "2026-12-11T17:00:00.000Z", comun: false });
  // A menos de una hora no se propone: pasa a la siguiente.
  assert.equal(horaParaQuedada(["lab-manana"], ["lab-manana"], Date.parse("2026-12-10T08:30:00Z")).hora, "2026-12-11T09:00:00.000Z");
  // Verano (UTC+2).
  assert.equal(horaParaQuedada(["lab-tarde"], ["lab-tarde"], Date.parse("2026-07-01T08:00:00Z")).hora, "2026-07-01T16:00:00.000Z");
  assert.equal(HUECOS.length, 6);
});

test("match: Kith propone la quedada (franja común + local patrocinado), los dos aceptan y queda confirmada", async () => {
  const { app, llamar } = await arrancar({ ahora: () => Date.parse("2026-12-10T08:00:00Z") });
  try {
    const a = (await llamar("POST", "/api/alta", undefined, { apple_user: "apple-a", nombre: "A", disponibilidad: ["lab-manana", "fin-tarde"] })).json;
    const b = (await llamar("POST", "/api/alta", undefined, { apple_user: "apple-b", nombre: "B", disponibilidad: ["fin-tarde"] })).json;
    const par = (await llamar("POST", "/api/demo/pareja", a.token, { a: a.usuario.id, b: b.usuario.id, match: true })).json;
    let qa = (await llamar("GET", `/api/quedadas/${par.quedada_id}`, a.token)).json;
    assert.equal(qa.estado, "propuesta");
    assert.equal(qa.propuesta_por, "kith");
    assert.equal(qa.propuesta_por_mi, false);
    assert.equal(qa.hora, "2026-12-12T17:00:00.000Z", "sábado 18:00 en Madrid: la única franja común");
    assert.ok(qa.local.patrocinado);
    assert.equal(qa.local.id, qa.locales[0].id, "el mejor local de ordenarLocales");
    assert.equal(qa.yo_acepto, false);

    qa = (await llamar("POST", `/api/quedadas/${par.quedada_id}/confirmar`, a.token)).json;
    assert.equal(qa.estado, "propuesta", "falta que acepte el otro");
    assert.equal(qa.yo_acepto, true);
    const qb = (await llamar("GET", `/api/quedadas/${par.quedada_id}`, b.token)).json;
    assert.equal(qb.otro_acepto, true);
    assert.equal(qb.yo_acepto, false);
    assert.equal((await llamar("POST", `/api/quedadas/${par.quedada_id}/confirmar`, b.token)).json.estado, "confirmada");
  } finally {
    await app.cerrar();
  }
});

test("match: \"Cambiar\" sobre la propuesta de Kith pasa a la lógica de siempre (confirma el otro)", async () => {
  const { app, llamar } = await arrancar();
  try {
    const a = (await llamar("POST", "/api/alta", undefined, { apple_user: "apple-c", nombre: "C" })).json;
    const b = (await llamar("POST", "/api/alta", undefined, { apple_user: "apple-d", nombre: "D" })).json;
    const par = (await llamar("POST", "/api/demo/pareja", a.token, { a: a.usuario.id, b: b.usuario.id, match: true })).json;
    let qa = (await llamar("GET", `/api/quedadas/${par.quedada_id}`, a.token)).json;
    assert.equal(qa.propuesta_por, "kith");
    assert.ok(qa.hora, "sin disponibilidad: mañana a las 18:00");
    await llamar("POST", `/api/quedadas/${par.quedada_id}/confirmar`, a.token);
    const otro = qa.locales.at(-1).id, hora = horaFutura(5);
    qa = (await llamar("POST", `/api/quedadas/${par.quedada_id}/proponer`, b.token, { local_id: otro, hora })).json;
    assert.equal(qa.propuesta_por, "yo");
    assert.equal(qa.estado, "propuesta");
    assert.equal((await llamar("POST", `/api/quedadas/${par.quedada_id}/confirmar`, b.token)).status, 409);
    const fin = (await llamar("POST", `/api/quedadas/${par.quedada_id}/confirmar`, a.token)).json;
    assert.equal(fin.estado, "confirmada");
    assert.equal(fin.local.id, otro);
    assert.equal(fin.hora, hora);
  } finally {
    await app.cerrar();
  }
});

test("GET /api/propuestas/:id: una sola propuesta sin motor; ve el match, 404 si no es tuya; /deshacer devuelve un pasar a pendiente", async () => {
  const { app, llamar, entrar } = await arrancar();
  try {
    const t = await entrar("R010");
    const [p, q] = (await llamar("GET", "/api/propuestas", t)).json.propuestas;
    assert.equal((await llamar("GET", `/api/propuestas/${p.id}`, t)).json.estado, "pendiente");
    assert.equal((await llamar("POST", `/api/propuestas/${p.id}/responder`, t, { acepta: true })).json.estado, "aceptada");
    await esperar(150);
    const vista = (await llamar("GET", `/api/propuestas/${p.id}`, t)).json;
    assert.equal(vista.estado, "match");
    assert.ok(vista.quedada_id);
    const otro = await entrar("R011");
    assert.equal((await llamar("GET", `/api/propuestas/${p.id}`, otro)).status, 404);
    assert.equal((await llamar("GET", "/api/propuestas/no-existe", t)).status, 404);
    assert.equal((await llamar("POST", "/api/propuestas/no-existe/deshacer", t)).status, 404);
    // Deshacer "Pasar": vuelve a pendiente; solo se deshace un pasar, y luego se puede aceptar.
    assert.equal((await llamar("POST", `/api/propuestas/${q.id}/deshacer`, t)).status, 409);
    assert.equal((await llamar("POST", `/api/propuestas/${q.id}/responder`, t, { acepta: false })).json.estado, "pasada");
    assert.equal((await llamar("POST", `/api/propuestas/${q.id}/deshacer`, t)).json.estado, "pendiente");
    assert.equal((await llamar("POST", `/api/propuestas/${q.id}/responder`, t, { acepta: true })).json.estado, "aceptada");
    assert.equal((await llamar("POST", `/api/propuestas/${p.id}/deshacer`, t)).status, 409, "con match no se deshace");
    // Un «Pasar» de otra semana no revive: sigue siendo 409.
    const r = (await llamar("GET", "/api/propuestas", t)).json.propuestas.find((x: any) => x.estado === "pendiente");
    assert.equal((await llamar("POST", `/api/propuestas/${r.id}/responder`, t, { acepta: false })).json.estado, "pasada");
    app.db.prepare("UPDATE propuestas SET semana = '2020-W01' WHERE id = ?").run(r.id);
    assert.equal((await llamar("POST", `/api/propuestas/${r.id}/deshacer`, t)).status, 409, "de otra semana no se deshace");
  } finally {
    await app.cerrar();
  }
});

test("ficha: la distancia solo sale si los dos sois de la misma ciudad; si no, queda la ciudad", async () => {
  const { app, llamar, entrar } = await arrancar();
  try {
    const t = await entrar("R010");
    const yo = (await llamar("GET", "/api/yo", t)).json;
    const norm = (c: string) => c.normalize("NFD").replace(/[̀-ͯ]/g, "").toLowerCase().split(/[,(]/)[0].trim();
    for (const p of (await llamar("GET", "/api/propuestas", t)).json.propuestas) {
      const otraCiudad = app.db.prepare("SELECT ciudad FROM usuarios WHERE id = ?").get(otroDeLaPropuesta(app, p.id, yo.id)).ciudad as string;
      const misma = !!otraCiudad && norm(otraCiudad) === norm(yo.ciudad ?? "");
      assert.equal("distancia_km" in p.otro, misma, `${yo.ciudad} / ${otraCiudad}`);
    }
  } finally {
    await app.cerrar();
  }
});

test("quedada: huecos del par, cambiar una confirmada, cancelar, hora pasada al aceptar y quedada pasada", async () => {
  let t = Date.parse("2026-12-10T08:00:00Z"); // jueves
  const { app, llamar } = await arrancar({ ahora: () => t });
  try {
    const a = (await llamar("POST", "/api/alta", undefined, { apple_user: "apple-h1", nombre: "A", disponibilidad: ["lab-tarde", "fin-manana"] })).json;
    const b = (await llamar("POST", "/api/alta", undefined, { apple_user: "apple-h2", nombre: "B", disponibilidad: ["lab-tarde"] })).json;
    const par = (await llamar("POST", "/api/demo/pareja", a.token, { a: a.usuario.id, b: b.usuario.id, match: true })).json;
    const id = par.quedada_id;
    let qa = (await llamar("GET", `/api/quedadas/${id}`, a.token)).json;
    // Huecos: 14 días, en orden, y las tardes entre semana son comunes; las mañanas de fin de semana solo de A.
    assert.ok(qa.huecos.length > 10);
    assert.deepEqual(qa.huecos.map((h: any) => h.hora), [...qa.huecos.map((h: any) => h.hora)].sort());
    assert.ok(qa.huecos.some((h: any) => h.comun) && qa.huecos.some((h: any) => !h.comun));
    assert.equal(qa.huecos.find((h: any) => h.comun).hora, qa.hora, "lo que propone Kith es el primer hueco común");

    // Los dos aceptan → confirmada. Ya no se puede cambiar: 409 y no cambia nada; lo mismo sigue siendo idempotente.
    await llamar("POST", `/api/quedadas/${id}/confirmar`, a.token);
    assert.equal((await llamar("POST", `/api/quedadas/${id}/confirmar`, b.token)).json.estado, "confirmada");
    const nueva = qa.huecos.filter((h: any) => h.comun)[2].hora;
    const cambio = await llamar("POST", `/api/quedadas/${id}/proponer`, a.token, { local_id: qa.locales[1].id, hora: nueva });
    assert.equal(cambio.status, 409);
    assert.equal(cambio.json.error, "Ya está confirmado. Si no puedes ir, cancela el café.");
    qa = (await llamar("GET", `/api/quedadas/${id}`, a.token)).json;
    assert.equal(qa.estado, "confirmada");
    assert.notEqual(qa.hora, nueva);
    const horaConfirmada = qa.hora;
    assert.equal((await llamar("POST", `/api/quedadas/${id}/proponer`, a.token, { local_id: qa.local.id, hora: qa.hora })).json.estado, "confirmada");

    // Con alguien llegado ya no se cambia.
    await llamar("POST", `/api/quedadas/${id}/llegado`, a.token, {});
    const r = await llamar("POST", `/api/quedadas/${id}/proponer`, b.token, { local_id: qa.locales[0].id, hora: nueva });
    assert.equal(r.status, 409);

    // Pasan más de 3 h sin que llegue el otro: "pasada", y se puede volver a quedar.
    t = Date.parse(horaConfirmada) + 4 * 3600_000;
    qa = (await llamar("GET", `/api/quedadas/${id}`, a.token)).json;
    assert.equal(qa.pasada, true);
    const otraVez = qa.huecos[0].hora;
    qa = (await llamar("POST", `/api/quedadas/${id}/proponer`, b.token, { local_id: qa.locales[0].id, hora: otraVez })).json;
    assert.equal(qa.estado, "propuesta");
    assert.equal(qa.yo_llegado, false);
    assert.equal(qa.pasada, undefined);

    // A la acepta cuando la hora ya ha pasado: 409 y Kith propone otra en el futuro.
    t = Date.parse(otraVez) + 60_000;
    const tarde = await llamar("POST", `/api/quedadas/${id}/confirmar`, a.token);
    assert.equal(tarde.status, 409);
    qa = (await llamar("GET", `/api/quedadas/${id}`, a.token)).json;
    assert.equal(qa.estado, "propuesta");
    assert.equal(qa.propuesta_por, "kith");
    assert.ok(Date.parse(qa.hora) > t);

    // Cancelar: los dos ven cancelada, sin huecos, y ya no se puede llegar.
    qa = (await llamar("POST", `/api/quedadas/${id}/cancelar`, b.token)).json;
    assert.equal(qa.estado, "cancelada");
    assert.equal(qa.huecos, undefined);
    assert.equal((await llamar("GET", `/api/quedadas/${id}`, a.token)).json.estado, "cancelada");
    assert.equal((await llamar("POST", `/api/quedadas/${id}/llegado`, a.token, {})).status, 409);
  } finally {
    await app.cerrar();
  }
});

test("POST /api/salir: el token deja de valer y los demás de la cuenta siguen", async () => {
  const { app, llamar, entrar } = await arrancar();
  try {
    const t1 = await entrar("R007");
    const t2 = await entrar("R007");
    assert.equal((await llamar("GET", "/api/yo", t1)).status, 200);
    assert.equal((await llamar("POST", "/api/salir", undefined, {})).status, 401);
    const r = await llamar("POST", "/api/salir", t1, {});
    assert.equal(r.status, 200);
    assert.equal(r.json.ok, true);
    assert.equal((await llamar("GET", "/api/yo", t1)).status, 401);
    assert.equal((await llamar("GET", "/api/yo", t2)).status, 200);
  } finally {
    await app.cerrar();
  }
});

// Regla: quien ya dijo que sí a un sitio y hora no los puede cambiar; solo si el otro cambia o cancela se vuelve a decidir.
async function parConQuedada(llamar: any, sufijo: string) {
  const a = (await llamar("POST", "/api/alta", undefined, { apple_user: `ya-a-${sufijo}`, nombre: "A" })).json;
  const b = (await llamar("POST", "/api/alta", undefined, { apple_user: `ya-b-${sufijo}`, nombre: "B" })).json;
  const par = (await llamar("POST", "/api/demo/pareja", a.token, { a: a.usuario.id, b: b.usuario.id, match: true })).json;
  const id = par.quedada_id as string;
  const qa = (await llamar("GET", `/api/quedadas/${id}`, a.token)).json;
  return { a, b, id, qa };
}
const YA_DIJISTE = "Ya dijiste que sí a esto. Si la otra persona cambia algo o cancela, te avisamos.";

test("quedada: quien ya aceptó la propuesta de Kith no puede cambiar sitio ni hora", async () => {
  const { app, llamar } = await arrancar();
  try {
    const { a, b, id, qa } = await parConQuedada(llamar, "k");
    await llamar("POST", `/api/quedadas/${id}/confirmar`, a.token);
    const r = await llamar("POST", `/api/quedadas/${id}/proponer`, a.token, { local_id: qa.locales.at(-1).id, hora: horaFutura(5) });
    assert.equal(r.status, 409);
    assert.equal(r.json.error, YA_DIJISTE);
    // B, que aún no ha aceptado, sí puede proponer otra cosa.
    assert.equal((await llamar("POST", `/api/quedadas/${id}/proponer`, b.token, { local_id: qa.locales.at(-1).id, hora: horaFutura(5) })).status, 200);
  } finally { await app.cerrar(); }
});

test("quedada: el proponente no puede reproponer mientras el otro no responda", async () => {
  const { app, llamar } = await arrancar();
  try {
    const { a, id, qa } = await parConQuedada(llamar, "p");
    const hora = horaFutura(4);
    assert.equal((await llamar("POST", `/api/quedadas/${id}/proponer`, a.token, { local_id: qa.locales[0].id, hora })).json.propuesta_por_mi, true);
    const r = await llamar("POST", `/api/quedadas/${id}/proponer`, a.token, { local_id: qa.locales.at(-1).id, hora: horaFutura(6) });
    assert.equal(r.status, 409);
    assert.equal(r.json.error, YA_DIJISTE);
    const v = (await llamar("GET", `/api/quedadas/${id}`, a.token)).json;
    assert.equal(v.hora, hora);
    assert.equal(v.local.id, qa.locales[0].id);
  } finally { await app.cerrar(); }
});

test("quedada: si la otra persona cambia, mi sí se resetea y puedo aceptar o proponer otra", async () => {
  const { app, llamar } = await arrancar();
  try {
    const { a, b, id, qa } = await parConQuedada(llamar, "c");
    await llamar("POST", `/api/quedadas/${id}/confirmar`, a.token);
    assert.equal((await llamar("POST", `/api/quedadas/${id}/proponer`, a.token, { local_id: qa.locales[0].id, hora: horaFutura(5) })).status, 409);
    const horaB = horaFutura(6);
    await llamar("POST", `/api/quedadas/${id}/proponer`, b.token, { local_id: qa.locales.at(-1).id, hora: horaB });
    const vistaA = (await llamar("GET", `/api/quedadas/${id}`, a.token)).json;
    assert.equal(vistaA.estado, "propuesta");
    assert.equal(vistaA.propuesta_por_mi, false);
    assert.equal(vistaA.hora, horaB);
    // Puedo proponer otra (mi sí ya no cuenta) y entonces el turno es de B.
    const otra = await llamar("POST", `/api/quedadas/${id}/proponer`, a.token, { local_id: qa.locales[0].id, hora: horaFutura(7) });
    assert.equal(otra.status, 200);
    assert.equal(otra.json.propuesta_por_mi, true);
    // O aceptar la de B (en otra quedada, para no mezclar).
    const dos = await parConQuedada(llamar, "c2");
    await llamar("POST", `/api/quedadas/${dos.id}/confirmar`, dos.a.token);
    await llamar("POST", `/api/quedadas/${dos.id}/proponer`, dos.b.token, { local_id: dos.qa.locales.at(-1).id, hora: horaB });
    assert.equal((await llamar("POST", `/api/quedadas/${dos.id}/confirmar`, dos.a.token)).json.estado, "confirmada");
  } finally { await app.cerrar(); }
});

test("quedada: confirmada no se cambia (409 y sin cambios); mismo sitio y hora sigue siendo idempotente", async () => {
  const { app, llamar } = await arrancar();
  try {
    const { a, b, id, qa } = await parConQuedada(llamar, "f");
    await llamar("POST", `/api/quedadas/${id}/confirmar`, a.token);
    await llamar("POST", `/api/quedadas/${id}/confirmar`, b.token);
    for (const t of [a.token, b.token]) {
      const r = await llamar("POST", `/api/quedadas/${id}/proponer`, t, { local_id: qa.locales.at(-1).id, hora: horaFutura(5) });
      assert.equal(r.status, 409);
      assert.equal(r.json.error, "Ya está confirmado. Si no puedes ir, cancela el café.");
    }
    const v = (await llamar("GET", `/api/quedadas/${id}`, a.token)).json;
    assert.equal(v.estado, "confirmada");
    assert.equal(v.hora, qa.hora);
    assert.equal(v.local.id, qa.local.id);
    assert.equal((await llamar("POST", `/api/quedadas/${id}/proponer`, b.token, { local_id: qa.local.id, hora: qa.hora })).status, 200);
  } finally { await app.cerrar(); }
});
