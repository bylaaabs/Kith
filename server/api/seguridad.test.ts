// Fallos de seguridad y robustez del servidor: tap sin quedada, textos con empresas, rutas demo, límites.
import { test } from "node:test";
import assert from "node:assert/strict";
import type { AddressInfo } from "node:net";
import { crearApp, type Opciones } from "./app.ts";

async function arrancar(o: Opciones = {}) {
  const app = await crearApp({ demo: true, retrasoKitMs: 20, esperaAgitarMs: 300, kitAgita: false, ...o });
  await new Promise<void>((r) => app.server.listen(0, "127.0.0.1", () => r()));
  const base = `http://127.0.0.1:${(app.server.address() as AddressInfo).port}`;
  const llamar = async (metodo: string, ruta: string, token?: string, body?: unknown, crudo?: string) => {
    const r = await fetch(base + ruta, {
      method: metodo,
      headers: { "content-type": "application/json", ...(token ? { authorization: `Bearer ${token}` } : {}) },
      body: crudo ?? (body === undefined ? undefined : JSON.stringify(body)),
    });
    return { status: r.status, json: (await r.json()) as any };
  };
  const entrar = async (persona_id: string) => (await llamar("POST", "/api/demo/entrar", undefined, { persona_id })).json.token as string;
  const alta = async (apple_user: string, nombre: string) => (await llamar("POST", "/api/alta", undefined, { apple_user, nombre })).json;
  return { app, base, llamar, entrar, alta };
}
const esperar = (ms: number) => new Promise((r) => setTimeout(r, ms));

test("tap: con un id suelto (sin quedada ni evento en común) no revela nada", async () => {
  const { app, llamar, alta } = await arrancar();
  try {
    const a = await alta("ap-tap", "Ana Real"), b = await alta("ap-tap2", "Bea Real");
    const kit = await llamar("POST", "/api/tap", a.token, { con: "R007" });
    assert.equal(kit.status, 403);
    assert.equal(kit.json.conexion, undefined);
    assert.equal((await llamar("POST", "/api/tap", a.token, { con: b.usuario.id })).status, 403);
    assert.equal((await llamar("GET", "/api/red", a.token)).json.length, 0);
  } finally { await app.cerrar(); }
});

test("tap: dentro de una quedada sin confirmar tampoco conecta", async () => {
  const { app, llamar, alta } = await arrancar();
  try {
    const a = await alta("ap-tap3", "Ana Real");
    const par = (await llamar("POST", "/api/demo/pareja", a.token, { a: a.usuario.id, b: "R030", match: true })).json;
    assert.equal((await llamar("POST", "/api/tap", a.token, { con: par.quedada_id })).status, 403);
  } finally { await app.cerrar(); }
});

test("tap: en una quedada confirmada la persona del kit sí contesta sola (demo con un iPhone)", async () => {
  const { app, llamar, entrar } = await arrancar();
  try {
    const t = await entrar("R010");
    const p = (await llamar("GET", "/api/propuestas", t)).json.propuestas[0];
    await llamar("POST", `/api/propuestas/${p.id}/responder`, t, { acepta: true });
    await esperar(150);
    const qid = (await llamar("GET", "/api/propuestas", t)).json.propuestas.find((x: any) => x.id === p.id).quedada_id;
    await llamar("POST", `/api/quedadas/${qid}/confirmar`, t);
    const r = (await llamar("POST", "/api/tap", t, { con: qid })).json;
    assert.equal(r.estado, "conectados");
    assert.ok(r.conexion.otra.nombre);
  } finally { await app.cerrar(); }
});

test("demo/entrar solo con personas del kit y demo/pareja exige token de uno de los dos", async () => {
  const { app, llamar, alta } = await arrancar();
  try {
    const a = await alta("ap-d1", "Ana Real"), b = await alta("ap-d2", "Bea Real");
    assert.equal((await llamar("POST", "/api/demo/entrar", undefined, { persona_id: a.usuario.id })).status, 404, "no se entra como un usuario real");
    assert.equal((await llamar("POST", "/api/demo/entrar", undefined, { persona_id: "R001" })).status, 200);
    assert.equal((await llamar("POST", "/api/demo/pareja", undefined, { a: a.usuario.id, b: "R030" })).status, 401);
    assert.equal((await llamar("POST", "/api/demo/pareja", b.token, { a: a.usuario.id, b: "R030" })).status, 403, "un tercero no empareja a otros");
    assert.equal((await llamar("POST", "/api/demo/pareja", a.token, { a: a.usuario.id, b: "R030" })).status, 200);
  } finally { await app.cerrar(); }
});
