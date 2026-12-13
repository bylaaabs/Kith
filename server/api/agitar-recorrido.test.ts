// Agitar de punta a punta, como lo hace la app: dos cuentas nuevas (alta demo-…) entran en el evento,
// agitan a la vez, a las dos les sale la misma pareja con su quedada, hacen tap y quedan conectadas.
// Y cada respuesta que la app tiene que pintar: sin evento (404), sin check-in (403) y nadie ({}).
import { test } from "node:test";
import assert from "node:assert/strict";
import type { AddressInfo } from "node:net";
import { crearApp } from "./app.ts";

test("agitar: check-in de dos cuentas, agitado simultáneo, match, quedada, tap y nuevo kith", async () => {
  const app = await crearApp({ demo: true, atajosDemo: true, retrasoKitMs: 20, esperaAgitarMs: 400, kitAgita: false });
  await new Promise<void>((r) => app.server.listen(0, "127.0.0.1", () => r()));
  const base = `http://127.0.0.1:${(app.server.address() as AddressInfo).port}`;
  const L = async (metodo: string, ruta: string, token?: string, body?: unknown) => {
    const r = await fetch(base + ruta, {
      method: metodo,
      headers: { "content-type": "application/json", ...(token ? { authorization: `Bearer ${token}` } : {}) },
      body: body === undefined ? undefined : JSON.stringify(body),
    });
    return { s: r.status, j: (await r.json()) as any };
  };
  const cuenta = async (nombre: string) => {
    const r = await L("POST", "/api/alta", undefined, { apple_user: `demo-agitar-${nombre}`, nombre });
    assert.equal(r.s, 200, JSON.stringify(r.j));
    return { t: r.j.token as string, id: r.j.usuario.id as string };
  };
  try {
    const [ana, bea] = await Promise.all([cuenta("Ana"), cuenta("Bea")]);
    const lista = (await L("GET", "/api/eventos", ana.t)).j.eventos as any[];
    const ev = lista[0];
    assert.equal(ev?.estado, "en_curso", "hay un evento en curso");

    // Sin evento: la app enseña «Ahora no estás en ningún evento».
    assert.equal((await L("POST", "/api/eventos/NO-EXISTE/agitar", ana.t, { en: new Date().toISOString() })).s, 404);

    // Check-in de las dos (como «Estoy aquí»); el segundo cuenta a la primera.
    for (const yo of [ana, bea]) {
      const r = await L("POST", `/api/eventos/${ev.id}/checkin`, yo.t, { lat: ev.lat, lon: ev.lon, precision: 10 });
      assert.equal(r.s, 200);
      assert.equal(r.j.ok, true);
    }
    assert.equal((await L("GET", "/api/eventos/actual", bea.t)).j.dentro, true);

    // Agitar sola: nadie ({}), la app enseña «Nadie ha agitado a la vez».
    assert.deepEqual((await L("POST", `/api/eventos/${ev.id}/agitar`, ana.t, { en: new Date().toISOString() })).j, {});

    // A la vez (1 s de diferencia en el reloj de cada iPhone): a las dos les sale la otra y la misma propuesta.
    const t0 = Date.now();
    const [ra, rb] = await Promise.all([
      L("POST", `/api/eventos/${ev.id}/agitar`, ana.t, { en: new Date(t0).toISOString() }),
      L("POST", `/api/eventos/${ev.id}/agitar`, bea.t, { en: new Date(t0 + 1000).toISOString() }),
    ]);
    assert.equal(ra.s, 200);
    assert.equal(rb.s, 200);
    assert.ok(ra.j.otro && rb.j.otro, "las dos reciben la ficha de la otra");
    assert.equal(ra.j.propuesta.id, rb.j.propuesta.id);
    assert.equal(ra.j.propuesta.estado, "match");
    const qid = ra.j.propuesta.quedada_id;
    assert.ok(qid, "el match trae su quedada para «Juntad los iPhone»");
    assert.equal(rb.j.propuesta.quedada_id, qid);

    // La quedada se abre en las dos (EncounterFlowView la pide por id).
    for (const yo of [ana, bea]) assert.equal((await L("GET", `/api/quedadas/${qid}`, yo.t)).s, 200);

    // Antes del tap no hay conexión; tras el tap de las dos, cada una tiene a la otra en su red.
    assert.deepEqual((await L("GET", "/api/red", ana.t)).j, []);
    assert.equal((await L("POST", "/api/tap", ana.t, { con: qid })).j.estado, "esperando");
    assert.equal((await L("POST", "/api/tap", bea.t, { con: qid })).j.estado, "conectados");
    for (const [yo, otra] of [[ana, bea], [bea, ana]]) {
      const red = (await L("GET", "/api/red", yo.t)).j as any[];
      assert.equal(red.length, 1, "un kith nuevo");
      assert.equal(red[0].otra.id, otra.id);
    }
  } finally {
    await app.cerrar();
  }
});

test("agitar sin check-in fuera de la demo: 403 con un mensaje que la app enseña", async () => {
  delete process.env.DEMO;
  delete process.env.ATAJOS_DEMO;
  const app = await crearApp({ demo: false, esperaAgitarMs: 200, kitAgita: false });
  await new Promise<void>((r) => app.server.listen(0, "127.0.0.1", () => r()));
  const base = `http://127.0.0.1:${(app.server.address() as AddressInfo).port}`;
  try {
    const alta = await (await fetch(`${base}/api/alta`, { method: "POST", headers: { "content-type": "application/json" },
      body: JSON.stringify({ apple_user: "agitar-sin-checkin", nombre: "Sin" }) })).json() as any;
    const ev = await (await fetch(`${base}/api/eventos/actual`, { headers: { authorization: `Bearer ${alta.token}` } })).json() as any;
    const r = await fetch(`${base}/api/eventos/${ev.id}/agitar`, { method: "POST",
      headers: { "content-type": "application/json", authorization: `Bearer ${alta.token}` }, body: JSON.stringify({ en: new Date().toISOString() }) });
    assert.equal(r.status, 403);
    assert.equal(typeof ((await r.json()) as any).error, "string");
  } finally {
    await app.cerrar();
  }
});
