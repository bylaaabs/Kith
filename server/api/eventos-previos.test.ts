// Eventos con hora: lista con estado, posibles conexiones antes de empezar (máx. 4, idempotentes) y regla de tiempo al aceptar.
import { test } from "node:test";
import assert from "node:assert/strict";
import type { AddressInfo } from "node:net";
import { crearApp } from "./app.ts";
import { dataset } from "./kit.ts";

const T0 = Date.parse("2026-12-12T10:00:00+01:00"); // E001 en curso; E002 y E003 próximos

async function arrancar(reloj: { t: number }) {
  const app = await crearApp({ demo: true, retrasoKitMs: 20, esperaAgitarMs: 300, kitAgita: false, aceptaCarlaMs: 30, ahora: () => reloj.t });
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
  const yo = dataset.personas[35].id; // del kit, en las dos comunidades y no inscrito en E002
  const t = (await llamar("POST", "/api/demo/entrar", undefined, { persona_id: yo })).json.token as string;
  return { app, llamar, t, yo };
}

test("lista de eventos: en curso primero, luego próximos, con estado y fechas ISO", async () => {
  const reloj = { t: T0 };
  const { app, llamar, t } = await arrancar(reloj);
  try {
    const r = await llamar("GET", "/api/eventos", t);
    assert.equal(r.status, 200);
    const ev = r.json.eventos as any[];
    assert.deepEqual(ev.map((e) => [e.id, e.estado]), [["E001", "en_curso"], ["E002", "proximo"], ["E003", "proximo"]]);
    assert.equal(ev[1].empieza, new Date("2027-01-14T19:00:00+01:00").toISOString());
    assert.equal(ev[1].asistentes, 30, "los próximos cuentan inscritos");
    for (const k of ["lat", "lon", "radio_m", "dentro", "lugar", "nombre", "termina"]) assert.ok(k in ev[1], k);
    reloj.t = Date.parse("2026-12-14T21:00:00+01:00"); // E001 terminó hace más de un día
    const despues = (await llamar("GET", "/api/eventos", t)).json.eventos as any[];
    assert.ok(!despues.some((e) => e.id === "E001"));
    assert.equal((await llamar("GET", "/api/eventos/actual", t)).json.estado, "terminado");
  } finally { await app.cerrar(); }
});

test("posibles de E002 sin check-in: hasta 4 con porqué, idempotentes, y aceptar crea la quedada en el evento", async () => {
  const reloj = { t: T0 };
  const { app, llamar, t } = await arrancar(reloj);
  try {
    const a = (await llamar("GET", "/api/eventos/E002/posibles", t)).json;
    assert.equal(a.estado, "proximo");
    assert.equal(a.empieza, new Date("2027-01-14T19:00:00+01:00").toISOString());
    assert.ok(a.posibles.length >= 1 && a.posibles.length <= 4, `posibles: ${a.posibles.length}`);
    for (const p of a.posibles) { assert.ok(p.porque_para_ti.length > 0); assert.ok(p.otro); }
    const b = (await llamar("GET", "/api/eventos/E002/posibles", t)).json;
    assert.deepEqual(b.posibles.map((p: any) => p.id), a.posibles.map((p: any) => p.id), "idempotente");
    const n = app.db.prepare("SELECT COUNT(*) AS n FROM propuestas WHERE evento = 'E002'").get() as any;
    assert.equal(n.n, a.posibles.length);

    const pid = a.posibles[0].id as string;
    const r = await llamar("POST", `/api/propuestas/${pid}/responder`, t, { acepta: true });
    assert.equal(r.status, 200);
    let v = r.json;
    for (let i = 0; i < 40 && v.estado !== "match"; i++) { await new Promise((x) => setTimeout(x, 50)); v = (await llamar("GET", `/api/propuestas/${pid}`, t)).json; }
    assert.equal(v.estado, "match", "el kit acepta y hay match");
    const q = app.db.prepare("SELECT * FROM quedadas WHERE id = ?").get(v.quedada_id) as any;
    assert.equal(q.local, "L000");
    assert.equal(q.hora, new Date(Date.parse("2027-01-14T19:00:00+01:00") + 30 * 60000).toISOString());
  } finally { await app.cerrar(); }
});

test("aceptar con el evento ya empezado: 409; pasar sí se permite", async () => {
  const reloj = { t: T0 };
  const { app, llamar, t } = await arrancar(reloj);
  try {
    const a = (await llamar("GET", "/api/eventos/E002/posibles", t)).json;
    reloj.t = Date.parse("2027-01-14T19:00:00+01:00");
    const x = await llamar("POST", `/api/propuestas/${a.posibles[0].id}/responder`, t, { acepta: true });
    assert.equal(x.status, 409);
    assert.equal(x.json.error, "El evento ya ha empezado: cuando le veas, agitad a la vez para conectar.");
    assert.equal((await llamar("POST", `/api/propuestas/${a.posibles[1].id}/responder`, t, { acepta: false })).status, 200);
    const ya = (await llamar("GET", "/api/eventos/E002/posibles", t)).json;
    assert.equal(ya.estado, "en_curso");
    assert.deepEqual(ya.posibles, []);
  } finally { await app.cerrar(); }
});

test("posibles de E001 en curso: vacío", async () => {
  const { app, llamar, t } = await arrancar({ t: T0 });
  try {
    const r = (await llamar("GET", "/api/eventos/E001/posibles", t)).json;
    assert.equal(r.estado, "en_curso");
    assert.deepEqual(r.posibles, []);
  } finally { await app.cerrar(); }
});
