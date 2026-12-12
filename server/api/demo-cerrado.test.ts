// En modo real (sin DEMO=1 ni ATAJOS_DEMO=1) las rutas de demo no existen: nadie entra como una persona del kit.
import { test } from "node:test";
import assert from "node:assert/strict";

test("sin modo demo, /api/demo/entrar da 404 y /api/demo/pareja no acepta personas del kit", async () => {
  delete process.env.DEMO;
  delete process.env.ATAJOS_DEMO;
  process.env.KITH_MOTOR = "stub";
  const { crearApp } = await import("./app.ts");
  const app = await crearApp({ demo: false, retrasoKitMs: 20, kitAgita: false });
  await new Promise<void>((r) => app.server.listen(0, "127.0.0.1", () => r()));
  const base = `http://127.0.0.1:${(app.server.address() as { port: number }).port}`;
  try {
    const r = await fetch(`${base}/api/demo/entrar`, { method: "POST", headers: { "content-type": "application/json" }, body: JSON.stringify({ persona_id: "R031" }) });
    assert.equal(r.status, 404);
    const alta = await (await fetch(`${base}/api/alta`, { method: "POST", headers: { "content-type": "application/json" }, body: JSON.stringify({ apple_user: "demo-prueba", nombre: "Prueba" }) })).json();
    assert.ok(alta.token, "el alta de demo de la app sigue funcionando");
    const p = await fetch(`${base}/api/demo/pareja`, { method: "POST", headers: { "content-type": "application/json", authorization: `Bearer ${alta.token}` }, body: JSON.stringify({ a: alta.usuario.id, b: "R031" }) });
    assert.equal(p.status, 403, "no se fuerza una pareja con una persona del kit");
  } finally {
    await app.cerrar();
  }
});
