// Modo evento: el check-in mira la geocerca fuera de la demo, y la sala separa lo que propone de los pares del agitar.
import { test } from "node:test";
import assert from "node:assert/strict";
import type { AddressInfo } from "node:net";
import { crearApp, type Opciones } from "./app.ts";

async function arrancar(o: Opciones) {
  const app = await crearApp({ retrasoKitMs: 20, esperaAgitarMs: 300, kitAgita: false, ...o });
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

test("sin demo, el check-in exige estar dentro de la geocerca y la sala y el agitar exigen el check-in", async () => {
  delete process.env.DEMO;
  delete process.env.ATAJOS_DEMO;
  const { app, llamar } = await arrancar({ demo: false });
  try {
    const alta = (await llamar("POST", "/api/alta", undefined, { apple_user: "evento-geo", nombre: "Geo" })).json;
    const t = alta.token as string;
    const ev = (await llamar("GET", "/api/eventos/actual", t)).json;
    assert.equal(ev.dentro, false);

    const sin = await llamar("POST", `/api/eventos/${ev.id}/checkin`, t, {});
    assert.equal(sin.status, 403);
    assert.match(sin.json.error, /ubicación/);

    const lejos = await llamar("POST", `/api/eventos/${ev.id}/checkin`, t, { lat: 40.4168, lon: -3.7038, precision: 30 }); // Sol
    assert.equal(lejos.status, 403);
    assert.match(lejos.json.error, /^Estás a [\d,]+ (m|km) de /);

    const salaSin = await llamar("GET", `/api/eventos/${ev.id}/sala`, t);
    assert.equal(salaSin.status, 403, "sin check-in no hay sala");
    assert.match(salaSin.json.error, /^Haz check-in en /);
    // Agitar no exige el check-in: busca a quien agite cerca (aquí nadie).
    assert.deepEqual((await llamar("POST", `/api/eventos/${ev.id}/agitar`, t, { en: new Date().toISOString(), lat: 40.4168, lon: -3.7038 })).json, {});

    // A unos 300 m del centro con 80 m de precisión: dentro (radio 250 + precisión).
    const cerca = await llamar("POST", `/api/eventos/${ev.id}/checkin`, t, { lat: ev.lat + 0.0027, lon: ev.lon, precision: 80 });
    assert.equal(cerca.status, 200);
    assert.equal(cerca.json.ok, true);
    assert.equal(cerca.json.asistentes, ev.asistentes + 1);
    assert.equal((await llamar("GET", "/api/eventos/actual", t)).json.dentro, true);
    assert.equal((await llamar("GET", `/api/eventos/${ev.id}/sala`, t)).status, 200);
  } finally {
    await app.cerrar();
  }
});

test("agitar dos veces con la misma persona reutiliza la propuesta y la sala la separa en conectados", async () => {
  const { app, llamar } = await arrancar({ demo: true });
  try {
    const entrar = async (persona_id: string) => (await llamar("POST", "/api/demo/entrar", undefined, { persona_id })).json.token as string;
    const [ta, tb] = await Promise.all(["R050", "R051"].map(entrar));
    const ids: string[] = [];
    for (let i = 0; i < 2; i++) {
      const t0 = Date.now();
      const [ra, rb] = await Promise.all([
        llamar("POST", "/api/eventos/E001/agitar", ta, { en: new Date(t0).toISOString() }),
        llamar("POST", "/api/eventos/E001/agitar", tb, { en: new Date(t0).toISOString() }),
      ]);
      assert.equal(ra.json.propuesta.id, rb.json.propuesta.id);
      ids.push(ra.json.propuesta.id);
      await new Promise((r) => setTimeout(r, 50));
    }
    assert.equal(ids[0], ids[1], "la segunda vez es la misma propuesta");
    const n = app.db.prepare("SELECT COUNT(*) AS n FROM propuestas WHERE evento = 'E001' AND ((a = 'R050' AND b = 'R051') OR (a = 'R051' AND b = 'R050'))").get() as any;
    assert.equal(n.n, 1);

    const sala = (await llamar("GET", "/api/eventos/E001/sala", ta)).json;
    assert.ok(sala.conectados.some((p: any) => p.id === ids[0]), "el par del agitar va en conectados");
    assert.ok(!sala.propuestas.some((p: any) => p.id === ids[0]), "y no en «Te conviene aquí»");
    assert.ok(sala.propuestas.every((p: any) => ["pendiente", "aceptada", "match"].includes(p.estado)));
    assert.equal(typeof sala.asistentes, "number");
  } finally {
    await app.cerrar();
  }
});
