// GET /api/propuestas/:id/traza con DEMO=1: todo sale de la caché del motor (sin red).
process.env.DEMO = "1";
import { test } from "node:test";
import assert from "node:assert/strict";
import { crearApp } from "./app.ts";

const claves = (x: unknown): string[] =>
  x && typeof x === "object" ? Object.entries(x as Record<string, unknown>).flatMap(([k, v]) => [k, ...claves(v)]) : [];

test("traza de Nova: 200 para mi propuesta, 404 para la de otra persona, sin ids ni nombres", async () => {
  const app = await crearApp({ demo: true, retrasoKitMs: 20, kitAgita: false });
  await new Promise<void>((r) => app.server.listen(0, "127.0.0.1", () => r()));
  const base = `http://127.0.0.1:${(app.server.address() as { port: number }).port}`;
  const llamar = async (metodo: string, ruta: string, token?: string, body?: unknown) => {
    const r = await fetch(base + ruta, { method: metodo, headers: { "content-type": "application/json", ...(token ? { authorization: `Bearer ${token}` } : {}) }, body: body ? JSON.stringify(body) : undefined });
    return { status: r.status, json: await r.json() };
  };
  try {
    const entrar = async (id: string) => (await llamar("POST", "/api/demo/entrar", undefined, { persona_id: id })).json.token as string;
    const yo = await entrar("R007");
    const lista = (await llamar("GET", "/api/propuestas", yo)).json.propuestas as { id: string }[];
    assert.ok(lista.length > 0, "R007 tiene propuestas");

    const r = await llamar("GET", `/api/propuestas/${lista[0].id}/traza`, yo);
    assert.equal(r.status, 200);
    const t = r.json;
    assert.equal(t.disponible, true, JSON.stringify(t));
    const e = t.embudo;
    const pasos = [e.comparten, e.pasan_tau, e.a_claude, e.por_semana];
    for (let i = 1; i < pasos.length; i++) assert.ok(pasos[i] <= pasos[i - 1], `embudo no monótono: ${pasos.join(" > ")}`);
    assert.ok(Array.isArray(t.contrafactual.sin_nova));
    const k = claves(t.contrafactual.sin_nova);
    assert.ok(!k.includes("id") && !k.includes("nombre"), `sin_nova expone: ${k.join(", ")}`);
    assert.ok(!JSON.stringify(t.contrafactual).match(/"R\d{3}"/), "sin ids de persona en el contrafactual");
    assert.ok(Math.abs(t.desglose.aporte_nova - (t.desglose.final - t.desglose.sin_nova)) < 0.002);
    assert.ok(t.nova.motivos.every((m: string) => !m.startsWith("empresa:")));

    // Otra persona no ve mi traza.
    const otra = await entrar("R150");
    assert.equal((await llamar("GET", `/api/propuestas/${lista[0].id}/traza`, otra)).status, 404);
  } finally {
    await app.cerrar();
  }
});
