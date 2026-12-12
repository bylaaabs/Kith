// GET /api/quedadas/:id/charla (v1.5): tres temas para antes del café, a ciegas hasta el tap.
import { test } from "node:test";
import assert from "node:assert/strict";
import type { AddressInfo } from "node:net";
import { crearApp } from "./app.ts";
import { identificables, esAnonimo } from "../agents/anonimato.ts";
import { dataset } from "./kit.ts";

async function arrancar() {
  const app = await crearApp({ demo: true, retrasoKitMs: 20, esperaAgitarMs: 300, kitAgita: false });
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

test("charla: 200 con 3 temas a quien está en la quedada, 404 a otra persona, 409 si se cancela", async () => {
  const { app, llamar, entrar } = await arrancar();
  try {
    const ta = await entrar("R007");
    const p = (await llamar("GET", "/api/propuestas", ta)).json.propuestas[0];
    const fila = app.db.prepare("SELECT a, b FROM propuestas WHERE id = ?").get(p.id) as { a: string; b: string };
    const idB = fila.a === "R007" ? fila.b : fila.a;
    const tb = await entrar(idB);
    await llamar("POST", `/api/propuestas/${p.id}/responder`, ta, { acepta: true });
    const qid = (await llamar("POST", `/api/propuestas/${p.id}/responder`, tb, { acepta: true })).json.quedada_id;
    assert.ok(qid, "hay quedada");

    const r = await llamar("GET", `/api/quedadas/${qid}/charla`, ta);
    assert.equal(r.status, 200);
    assert.equal(r.json.temas.length, 3);
    for (const t of r.json.temas) assert.ok(t.titulo && t.pregunta && t.por_que);
    assert.ok(r.json.tu_aporte && r.json.llevate && ["claude", "plantilla"].includes(r.json.origen));
    const por = new Map(dataset.personas.map((x) => [x.id, x]));
    const prohibidos = identificables(por.get(idB)!, por.get("R007")!);
    const textos = [...r.json.temas.flatMap((t: any) => [t.titulo, t.pregunta, t.por_que]), r.json.tu_aporte, r.json.llevate];
    for (const t of textos) assert.ok(esAnonimo(t, prohibidos), `delata: ${t}`);

    // La otra persona también tiene la suya.
    assert.equal((await llamar("GET", `/api/quedadas/${qid}/charla`, tb)).json.temas.length, 3);

    const extrano = await entrar(["R020", "R021", "R022"].find((x) => x !== idB)!);
    assert.equal((await llamar("GET", `/api/quedadas/${qid}/charla`, extrano)).status, 404);
    assert.equal((await llamar("GET", `/api/quedadas/Qnoexiste/charla`, ta)).status, 404);
    assert.equal((await llamar("GET", `/api/quedadas/${qid}/charla`)).status, 401);

    await llamar("POST", `/api/quedadas/${qid}/cancelar`, ta);
    assert.equal((await llamar("GET", `/api/quedadas/${qid}/charla`, ta)).status, 409);
  } finally {
    await app.cerrar();
  }
});
