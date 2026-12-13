// Presentaciones de tu red (contrato v1.4): generar a las 24 h, vistas por papel, permiso de Carla, café directo, demo.
import { test } from "node:test";
import assert from "node:assert/strict";
import { readFileSync } from "node:fs";
import type { AddressInfo } from "node:net";
import { crearApp, type Opciones } from "./app.ts";
import { dataset } from "./kit.ts";

const RED = JSON.parse(readFileSync(new URL("../data/demo/red-sembrada.json", import.meta.url), "utf8"));
const ANA = RED.pareja.a as string;                  // R007: tiene a Carla en su red
const BRUNO = RED.pareja.b as string;                // a quien le interesa
const CARLA = RED.presentaciones[0].presentado as string; // persona del kit, acepta sola
const nombreDe = (id: string) => dataset.personas.find((p) => p.id === id)!.nombre;
const pila = (id: string) => nombreDe(id).split(" ")[0];
const HORA = 3600000;

async function arrancar(o: Opciones = {}) {
  let t = Date.now();
  const app = await crearApp({ demo: true, retrasoKitMs: 20, aceptaCarlaMs: 30, esperaAgitarMs: 300, kitAgita: false, ahora: () => t, ...o });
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
  const avanzar = (ms: number) => { t += ms; };
  return { app, llamar, entrar, avanzar };
}
const esperar = (ms: number) => new Promise((r) => setTimeout(r, ms));

// Ana y Bruno con móvil; Carla del kit sin móvil. Con el café de hace 2 h, a las 24 h ya hay sugerencias.
async function trio(o: Opciones = {}) {
  const h = await arrancar(o);
  const ta = await h.entrar(ANA), tb = await h.entrar(BRUNO);
  h.avanzar(23 * HORA);
  const sugerida = async () => (await h.llamar("GET", "/api/presentaciones", ta)).json[0];
  return { ...h, ta, tb, sugerida };
}

test("demo: GET /api/red de R007 trae al menos 3 conexiones sembradas", async () => {
  const { app, llamar, entrar } = await arrancar();
  try {
    const t = await entrar(ANA);
    const red = (await llamar("GET", "/api/red", t)).json;
    assert.ok(red.length >= 3, `solo ${red.length}`);
    for (const c of red) assert.ok(c.otra.nombre && c.origen === "encuentro");
  } finally { await app.cerrar(); }
});

test("(Task 9) a las 23 h no hay nada; a las 24 h se generan una sola vez", async () => {
  const { app, llamar, entrar, avanzar } = await arrancar();
  try {
    const ta = await entrar(ANA);
    avanzar(21 * HORA); // el café fue hace 2 h: 23 h
    assert.deepEqual((await llamar("GET", "/api/presentaciones", ta)).json, []);
    avanzar(1 * HORA + 1000);
    const una = (await llamar("GET", "/api/presentaciones", ta)).json;
    const dos = (await llamar("GET", "/api/presentaciones", ta)).json;
    assert.equal(una.length, RED.presentaciones.length);
    assert.deepEqual(dos, una);
    assert.equal((app.db.prepare("SELECT COUNT(*) AS n FROM presentaciones").get() as any).n, RED.presentaciones.length);
    assert.equal(una[0].papel, "presentas");
    assert.equal(una[0].estado, "sugerida");
  } finally { await app.cerrar(); }
});

test("(Task 10) Ana ve a Carla; Bruno solo el porqué; Carla nada hasta que Ana presenta", async () => {
  const { app, llamar, entrar, ta, tb, sugerida } = await trio({ aceptaCarlaMs: 60000 });
  try {
    const tc = await entrar(CARLA);
    const deAna = await sugerida();
    assert.equal(deAna.otra.id, CARLA);
    assert.equal(deAna.otra.nombre, nombreDe(CARLA));
    // Cada papel lee su porqué, de tú y con los nombres que puede ver.
    const cita = RED.presentaciones[0].cita.texto as string;
    assert.ok(deAna.porque.startsWith(`${pila(CARLA)} dice «${cita}»`), deAna.porque);
    assert.ok(deAna.porque.includes(`${pila(BRUNO)} busca`), deAna.porque);
    assert.equal(deAna.otra.puesto, "");
    assert.equal(deAna.otra.empresa, "");

    const deBruno = (await llamar("GET", "/api/presentaciones", tb)).json[0];
    assert.equal(deBruno.papel, "recibes");
    assert.equal(deBruno.otra, undefined);
    assert.equal(deBruno.id, deAna.id);
    assert.ok(deBruno.porque.startsWith(`Alguien de la red de ${pila(ANA)} dice «${cita}»`), deBruno.porque);
    assert.ok(deBruno.porque.includes("lo que buscas") && !deBruno.porque.includes(pila(BRUNO)) && !deBruno.porque.includes(pila(CARLA)), deBruno.porque);
    assert.deepEqual((await llamar("GET", "/api/presentaciones", tc)).json, []);

    const pres = await llamar("POST", `/api/presentaciones/${deAna.id}/presentar`, ta, { con_cafe: false });
    assert.equal(pres.status, 200);
    assert.equal(pres.json.estado, "propuesta");
    const deCarla = (await llamar("GET", "/api/presentaciones", tc)).json[0];
    assert.equal(deCarla.papel, "te_presentan");
    assert.ok(deCarla.porque.startsWith(`${pila(BRUNO)} busca «`) && deCarla.porque.endsWith(`y tú dices «${cita}».`), deCarla.porque);
    assert.equal(deCarla.estado, "propuesta");
    assert.equal(deCarla.otra.id, BRUNO);
    assert.equal(deCarla.otra.nombre, nombreDe(BRUNO));
    assert.equal(deCarla.otra.puesto, "");
    assert.equal(deCarla.otra.empresa, "");
    assert.equal(deCarla.presenta.id, ANA, "Carla sabe quién la presenta");
    assert.equal(deCarla.presenta.nombre, nombreDe(ANA));
    assert.equal(deCarla.presenta.puesto, "");
  } finally { await app.cerrar(); }
});

test("(Task 10) permisos: solo Ana presenta, solo Carla responde, los demás reciben 403 o 404", async () => {
  const { app, llamar, entrar, ta, tb, sugerida } = await trio({ aceptaCarlaMs: 60000 });
  try {
    const tc = await entrar(CARLA), tx = await entrar("R001");
    const s = await sugerida();
    assert.equal((await llamar("POST", `/api/presentaciones/${s.id}/presentar`, tb, { con_cafe: false })).status, 403);
    assert.equal((await llamar("POST", `/api/presentaciones/${s.id}/presentar`, tc, { con_cafe: false })).status, 404, "Carla no sabe que existe");
    assert.equal((await llamar("POST", `/api/presentaciones/${s.id}/presentar`, tx, { con_cafe: false })).status, 404);
    assert.equal((await llamar("POST", `/api/presentaciones/${s.id}/presentar`, ta, {})).status, 400);
    await llamar("POST", `/api/presentaciones/${s.id}/presentar`, ta, { con_cafe: false });
    assert.equal((await llamar("POST", `/api/presentaciones/${s.id}/presentar`, ta, { con_cafe: false })).status, 409);
    for (const t of [ta, tb]) assert.equal((await llamar("POST", `/api/presentaciones/${s.id}/responder`, t, { acepta: true })).status, 403);
    assert.equal((await llamar("POST", `/api/presentaciones/${s.id}/responder`, tx, { acepta: true })).status, 404);
    assert.equal((await llamar("POST", `/api/presentaciones/${s.id}/responder`, tc, {})).status, 400);
  } finally { await app.cerrar(); }
});

test("(Task 10) privacidad: si Carla dice que no, o aún no ha dicho nada, su nombre no está en nada de lo que recibe Bruno", async () => {
  const { app, llamar, entrar, ta, tb, sugerida } = await trio({ aceptaCarlaMs: 60000 });
  try {
    const tc = await entrar(CARLA);
    const c = dataset.personas.find((p) => p.id === CARLA)!;
    const secretos = [c.nombre, c.nombre.split(" ")[0], c.empresaActual?.empresa].filter((x): x is string => !!x && x.length > 2);
    const todoBruno = async () => JSON.stringify([
      (await llamar("GET", "/api/presentaciones", tb)).json,
      (await llamar("GET", "/api/quedadas", tb)).json,
      (await llamar("GET", "/api/propuestas", tb)).json,
    ]);
    // El puesto es genérico y sale en otras fichas de propuestas: se busca solo en las presentaciones.
    const enPresentaciones = async () => JSON.stringify((await llamar("GET", "/api/presentaciones", tb)).json);
    const revisar = async (cuando: string) => {
      const j = await todoBruno();
      for (const s of secretos) assert.ok(!j.includes(s), `${cuando}: «${s}» aparece en lo que recibe Bruno`);
      assert.ok(!(await enPresentaciones()).includes(c.campos.rol_actual), `${cuando}: el puesto de Carla en presentaciones`);
    };
    const s = await sugerida();
    await revisar("sugerida");
    await llamar("POST", `/api/presentaciones/${s.id}/presentar`, ta, { con_cafe: true });
    await revisar("propuesta");
    await llamar("POST", `/api/presentaciones/${s.id}/responder`, tc, { acepta: false });
    await revisar("rechazada");
    const deBruno = (await llamar("GET", "/api/presentaciones", tb)).json[0];
    assert.equal(deBruno.estado, "propuesta", "Bruno no ve el rechazo");
    assert.equal(deBruno.otra, undefined);
    assert.equal((await llamar("GET", "/api/presentaciones", ta)).json[0].estado, "rechazada");
  } finally { await app.cerrar(); }
});

test("(Task 10) Carla acepta: Bruno ve a Carla, sin puesto ni empresa", async () => {
  const { app, llamar, entrar, ta, tb, sugerida } = await trio({ aceptaCarlaMs: 60000 });
  try {
    const tc = await entrar(CARLA);
    const s = await sugerida();
    await llamar("POST", `/api/presentaciones/${s.id}/presentar`, ta, { con_cafe: false });
    const r = await llamar("POST", `/api/presentaciones/${s.id}/responder`, tc, { acepta: true });
    assert.equal(r.json.estado, "aceptada");
    assert.equal((await llamar("POST", `/api/presentaciones/${s.id}/responder`, tc, { acepta: true })).status, 409);
    const deBruno = (await llamar("GET", "/api/presentaciones", tb)).json[0];
    assert.equal(deBruno.estado, "aceptada");
    assert.equal(deBruno.otra.nombre, nombreDe(CARLA));
    assert.equal(deBruno.otra.puesto, "");
    assert.equal(deBruno.otra.empresa, "");
    assert.equal(deBruno.quedada_id, undefined, "sin café no hay quedada");
  } finally { await app.cerrar(); }
});

test("(pedir) solo Bruno, mientras sea sugerida; Ana lo ve; repetirlo no cambia nada", async () => {
  const { app, llamar, ta, tb, sugerida } = await trio({ aceptaCarlaMs: 60000 });
  try {
    const s = await sugerida();
    assert.ok(!s.pedida);
    assert.equal((await llamar("POST", `/api/presentaciones/${s.id}/pedir`, ta)).status, 403);
    const p1 = await llamar("POST", `/api/presentaciones/${s.id}/pedir`, tb);
    assert.equal(p1.status, 200);
    assert.equal(p1.json.pedida, true);
    assert.equal(p1.json.estado, "sugerida");
    assert.equal(p1.json.otra, undefined);
    const p2 = await llamar("POST", `/api/presentaciones/${s.id}/pedir`, tb);
    assert.deepEqual(p2.json, p1.json);
    assert.equal((app.db.prepare("SELECT pedida FROM presentaciones WHERE id = ?").get(s.id) as any).pedida, 1);
    assert.equal((await llamar("GET", "/api/presentaciones", ta)).json[0].pedida, true);
    await llamar("POST", `/api/presentaciones/${s.id}/presentar`, ta, { con_cafe: false });
    assert.equal((await llamar("POST", `/api/presentaciones/${s.id}/pedir`, tb)).status, 409);
  } finally { await app.cerrar(); }
});

test("(Task 11) café de presentación: quedada a ciegas entre Bruno y Carla, fuera del límite semanal, el tap crea conexión «presentacion»", async () => {
  const { app, llamar, ta, tb, sugerida } = await trio({ aceptaCarlaMs: 30 });
  try {
    const s = await sugerida();
    const antes = (await llamar("GET", "/api/propuestas", tb)).json.propuestas.length;
    await llamar("POST", `/api/presentaciones/${s.id}/presentar`, ta, { con_cafe: true });
    await esperar(150); // Carla (del kit) acepta sola
    const deBruno = (await llamar("GET", "/api/presentaciones", tb)).json[0];
    assert.equal(deBruno.estado, "aceptada");
    assert.equal(deBruno.con_cafe, true);
    const qid = deBruno.quedada_id;
    assert.ok(qid);
    assert.equal((await llamar("GET", "/api/presentaciones", ta)).json[0].quedada_id, undefined, "Ana no está en el café");

    const quedada = (await llamar("GET", `/api/quedadas/${qid}`, tb)).json;
    assert.equal(quedada.a_ciegas, true, "como cualquier café: a ciegas hasta el tap");
    assert.equal(quedada.otro.nombre, undefined, "sin el nombre de Carla");
    assert.equal(quedada.otra, undefined);
    assert.equal(quedada.propuesta_por, "kith");
    assert.ok(quedada.hora && quedada.local);
    await esperar(150);
    assert.equal((await llamar("GET", `/api/quedadas/${qid}`, tb)).json.estado, "propuesta", "falta que Bruno acepte");
    await llamar("POST", `/api/quedadas/${qid}/confirmar`, tb);
    assert.equal((await llamar("GET", `/api/quedadas/${qid}`, tb)).json.estado, "confirmada", "Carla ya había aceptado la propuesta de Kith");

    const despues = (await llamar("GET", "/api/propuestas", tb)).json.propuestas;
    assert.equal(despues.length, antes, "no cuenta en las 3 semanales");
    assert.ok(despues.every((p: any) => p.id !== quedada.propuesta_id));

    await llamar("POST", `/api/quedadas/${qid}/llegado`, tb, {});
    const tap = (await llamar("POST", "/api/tap", tb, { con: qid })).json;
    assert.equal(tap.estado, "conectados");
    assert.equal(tap.conexion.origen, "presentacion");
    assert.equal(tap.conexion.otra.nombre, nombreDe(CARLA));
    assert.ok(tap.conexion.otra.puesto, "tras el café sí hay puesto");
    assert.equal((await llamar("GET", "/api/red", tb)).json[0].origen, "presentacion");
    assert.equal((await llamar("GET", "/api/presentaciones", tb)).json[0].otra?.nombre, nombreDe(CARLA), "tras el tap, Bruno ya ve a Carla");
  } finally { await app.cerrar(); }
});

test("las quedadas normales siguen a ciegas", async () => {
  const { app, llamar, entrar } = await arrancar();
  try {
    const ta = await entrar(ANA);
    const p = (await llamar("GET", "/api/propuestas", ta)).json.propuestas[0];
    await llamar("POST", `/api/propuestas/${p.id}/responder`, ta, { acepta: true });
    await esperar(150);
    const q = (await llamar("GET", "/api/quedadas", ta)).json[0];
    assert.equal(q.a_ciegas, true);
  } finally { await app.cerrar(); }
});

test("(Task 12) adelantar: retrasa 24 h la última conexión y trae las sugerencias; sin DEMO da 404", async () => {
  const { app, llamar, entrar } = await arrancar();
  try {
    const ta = await entrar(ANA);
    assert.deepEqual((await llamar("GET", "/api/presentaciones", ta)).json, []);
    const r = await llamar("POST", "/api/demo/adelantar", ta, {});
    assert.deepEqual(r.json, { ok: true });
    const lista = (await llamar("GET", "/api/presentaciones", ta)).json;
    assert.equal(lista.length, RED.presentaciones.length);
    assert.equal(lista[0].otra.id, CARLA);
    assert.equal((await llamar("POST", "/api/demo/adelantar", ta, { conexion_id: "nada" })).status, 404);
  } finally { await app.cerrar(); }
  const fuera = await arrancar({ demo: false, motorTimeoutMs: 50 });
  try {
    const t = (await fuera.llamar("POST", "/api/alta", undefined, { apple_user: "x", nombre: "X" })).json.token;
    assert.equal((await fuera.llamar("POST", "/api/demo/adelantar", t, {})).status, 404);
  } finally { await fuera.app.cerrar(); }
});

test("(Task 12) Carla del kit acepta sola a los 3 s por defecto: temporizador del kit", async () => {
  const { app, llamar, ta, tb, sugerida } = await trio({ aceptaCarlaMs: undefined });
  try {
    const s = await sugerida();
    await llamar("POST", `/api/presentaciones/${s.id}/presentar`, ta, { con_cafe: false });
    await esperar(1000);
    assert.equal((await llamar("GET", "/api/presentaciones", tb)).json[0].estado, "propuesta");
    await esperar(2300);
    assert.equal((await llamar("GET", "/api/presentaciones", tb)).json[0].estado, "aceptada");
  } finally { await app.cerrar(); }
});

test("adelantar sin conexion_id mueve todas las de las últimas 24 h: un tap nuevo antes no tapa la pareja sembrada", async () => {
  const { app, llamar, entrar } = await arrancar();
  try {
    const ta = await entrar(ANA);
    // Un tap fresco con otra persona justo antes de adelantar (lo que pasa en la demo en directo).
    app.db.prepare("INSERT INTO conexiones (id, a, b, donde, cuando, origen) VALUES ('C-nuevo', ?, 'R150', 'Quedada', ?, 'quedada')").run(ANA, new Date().toISOString());
    assert.equal((await llamar("POST", "/api/demo/adelantar", ta, {})).status, 200);
    const lista = (await llamar("GET", "/api/presentaciones", ta)).json;
    assert.ok(lista.some((p: { otra?: { id: string } }) => p.otra?.id === CARLA), "sigue saliendo la presentación sembrada");
  } finally { await app.cerrar(); }
});

const pilaDe = (id: string) => nombreDe(id).split(" ")[0];

test("(v1.5) porqué por papel: Bruno no ve las palabras de Carla hasta su sí; Carla ve sus palabras como cita", async () => {
  const { app, llamar, entrar, ta, tb, sugerida } = await trio({ aceptaCarlaMs: 60000 });
  try {
    const cita = RED.presentaciones[0].cita.texto as string;
    const deAna = await sugerida();
    assert.equal(deAna.cita, cita);
    assert.ok(deAna.porque.startsWith(pilaDe(CARLA)), deAna.porque);
    assert.ok(deAna.porque.includes(pilaDe(BRUNO)), deAna.porque);
    const deBruno = (await llamar("GET", "/api/presentaciones", tb)).json[0];
    assert.equal(deBruno.cita, undefined);
    // El porqué de Bruno (regla de QA, sin nombres) cita a «alguien de la red de Ana»; la cita suelta no le llega hasta el sí.
    assert.ok(deBruno.porque.includes(`la red de ${pilaDe(ANA)}`) && deBruno.porque.includes("buscas"), deBruno.porque);
    await llamar("POST", `/api/presentaciones/${deAna.id}/presentar`, ta, { con_cafe: false });
    const tc = await entrar(CARLA);
    const deCarla = (await llamar("GET", "/api/presentaciones", tc)).json[0];
    assert.equal(deCarla.cita, cita);
    assert.ok(deCarla.porque.startsWith(pilaDe(BRUNO)) && deCarla.porque.includes("tú dices"), deCarla.porque);
    await llamar("POST", `/api/presentaciones/${deAna.id}/responder`, tc, { acepta: true });
    const revelada = (await llamar("GET", "/api/presentaciones", tb)).json[0];
    assert.equal(revelada.cita, cita);
    assert.ok(revelada.porque.startsWith(pilaDe(CARLA)), revelada.porque);
  } finally { await app.cerrar(); }
});

test("café de presentación a ciegas: ni Bruno ni Carla ven el nombre del otro antes del tap", async () => {
  const { app, llamar, ta, tb, sugerida } = await trio({ aceptaCarlaMs: 30 });
  try {
    const s = await sugerida();
    await llamar("POST", `/api/presentaciones/${s.id}/presentar`, ta, { con_cafe: true });
    await esperar(150);
    const deBruno = (await llamar("GET", "/api/presentaciones", tb)).json[0];
    assert.equal(deBruno.estado, "aceptada");
    assert.equal(deBruno.otra, undefined, "Bruno no ve a Carla");
    assert.ok(!deBruno.porque.includes(pilaDe(CARLA)), deBruno.porque);
    const quedada = (await llamar("GET", `/api/quedadas/${deBruno.quedada_id}`, tb)).json;
    assert.equal(quedada.otro.nombre, undefined);
    assert.equal(quedada.a_ciegas, true);
  } finally { await app.cerrar(); }
});

test("(v1.5) bloquear: la presentación desaparece para los tres, sus acciones dan 404 y queda la denuncia", async () => {
  const { app, llamar, entrar, ta, tb, sugerida } = await trio({ aceptaCarlaMs: 60000 });
  try {
    const s = await sugerida();
    await llamar("POST", `/api/presentaciones/${s.id}/presentar`, ta, { con_cafe: true });
    const tc = await entrar(CARLA);
    assert.equal((await llamar("POST", `/api/presentaciones/${s.id}/bloquear`, tc, {})).json.ok, true);
    for (const t of [ta, tb, tc]) assert.deepEqual((await llamar("GET", "/api/presentaciones", t)).json, []);
    assert.equal((await llamar("POST", `/api/presentaciones/${s.id}/responder`, tc, { acepta: true })).status, 404);
    assert.equal((await llamar("POST", `/api/presentaciones/${s.id}/bloquear`, tb, {})).status, 404);
    const fila = app.db.prepare("SELECT * FROM bloqueos").get() as any;
    assert.equal(fila.usuario, CARLA);
    assert.equal(fila.bloqueado, BRUNO);
    assert.equal(fila.denuncia, 1);
    assert.equal((app.db.prepare("SELECT estado FROM presentaciones WHERE id = ?").get(s.id) as any).estado, "rechazada");
    // Alguien de fuera no puede bloquear.
    const otro = await entrar("R001");
    assert.equal((await llamar("POST", `/api/presentaciones/${s.id}/bloquear`, otro, {})).status, 404);
  } finally { await app.cerrar(); }
});

test("(v1.5) bloquear cancela el café directo y, en propuesta, el sí automático de Carla ya no llega", async () => {
  const { app, llamar, ta, tb, sugerida } = await trio({ aceptaCarlaMs: 30 });
  try {
    const s = await sugerida();
    await llamar("POST", `/api/presentaciones/${s.id}/presentar`, ta, { con_cafe: true });
    await esperar(150);
    const qid = (await llamar("GET", "/api/presentaciones", tb)).json[0].quedada_id;
    assert.ok(qid);
    assert.equal((await llamar("POST", `/api/presentaciones/${s.id}/bloquear`, tb, {})).json.ok, true);
    assert.equal((await llamar("GET", `/api/quedadas/${qid}`, tb)).json.estado, "cancelada");
  } finally { await app.cerrar(); }
  const t2 = await trio({ aceptaCarlaMs: 100 });
  try {
    const s = await t2.sugerida();
    await t2.llamar("POST", `/api/presentaciones/${s.id}/presentar`, t2.ta, { con_cafe: true });
    await t2.llamar("POST", `/api/presentaciones/${s.id}/bloquear`, t2.ta, {});
    await esperar(300);
    const fila = t2.app.db.prepare("SELECT estado, quedada_id FROM presentaciones WHERE id = ?").get(s.id) as any;
    assert.equal(fila.estado, "rechazada");
    assert.equal(fila.quedada_id, null);
  } finally { await t2.app.cerrar(); }
});
