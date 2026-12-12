// En DEMO=1 empareja el motor real (con las etiquetas y los criterios de Nova cacheados), sin Claude ni red.
// El resto de tests fijan KITH_MOTOR=stub (package.json) para ser deterministas; este lo quita.
delete process.env.KITH_MOTOR;
process.env.DEMO = "1";
import { test } from "node:test";
import assert from "node:assert/strict";
import { crearApp } from "./app.ts";

test("DEMO=1 usa el motor real con la caché de Nova y propone con la comunidad de cada persona", async () => {
  const app = await crearApp({ demo: true, retrasoKitMs: 20, kitAgita: false });
  await new Promise<void>((r) => app.server.listen(0, "127.0.0.1", () => r()));
  const base = `http://127.0.0.1:${(app.server.address() as { port: number }).port}`;
  const llamar = async (metodo: string, ruta: string, token?: string, body?: unknown) => {
    const r = await fetch(base + ruta, { method: metodo, headers: { "content-type": "application/json", ...(token ? { authorization: `Bearer ${token}` } : {}) }, body: body ? JSON.stringify(body) : undefined });
    return { status: r.status, json: await r.json() };
  };
  try {
    const salud = (await llamar("GET", "/api/salud")).json;
    assert.equal(salud.motor, "real");
    assert.equal(salud.motor_degradado, false);
    const token = (await llamar("POST", "/api/demo/entrar", undefined, { persona_id: "R007" })).json.token as string;
    const r = await llamar("GET", "/api/propuestas", token);
    assert.equal(r.status, 200);
    const lista = (r.json as { propuestas: { otro: { comunidad?: string } }[] }).propuestas;
    assert.ok(Array.isArray(lista) && lista.length > 0, "R007 recibe propuestas");
    assert.ok(lista.every((p) => !!p.otro.comunidad), "cada propuesta dice de qué comunidad viene");
  } finally {
    await app.cerrar();
  }
});
