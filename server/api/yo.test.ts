// Yo: repaso semanal, cerrar sesión, eliminar la cuenta y emparejar dos iPhone por id.
import { test } from "node:test";
import assert from "node:assert/strict";
import type { AddressInfo } from "node:net";
import { crearApp } from "./app.ts";

async function arrancar() {
  const app = await crearApp({ demo: true, retrasoKitMs: 20, esperaAgitarMs: 300, kitAgita: false });
  await new Promise<void>((r) => app.server.listen(0, "127.0.0.1", () => r()));
  const base = `http://127.0.0.1:${(app.server.address() as AddressInfo).port}`;
  const llamar = async (metodo: string, ruta: string, token?: string, body?: unknown) => {
    const r = await fetch(base + ruta, { method: metodo, headers: { "content-type": "application/json", ...(token ? { authorization: `Bearer ${token}` } : {}) }, body: body === undefined ? undefined : JSON.stringify(body) });
    return { status: r.status, json: (await r.json()) as any };
  };
  const alta = async (apple_user: string, nombre: string) => (await llamar("POST", "/api/alta", undefined, { apple_user, nombre })).json;
  return { app, llamar, alta };
}

const PERFIL = { rol: "Fundadora", ciudad: "Madrid", busca: ["Cofundador técnico para mi startup de salud"], ofrece: ["Ventas a hospitales y aseguradoras"] };

test("repaso: «sí, sigue valiendo» no se guarda como algo que buscas", async () => {
  const { app, llamar, alta } = await arrancar();
  try {
    const a = await alta("yo-repaso-1", "Marina");
    await llamar("POST", "/api/perfil", a.token, PERFIL);
    const r = await llamar("POST", "/api/repaso", a.token, { texto: "Sí, sigue valiendo" });
    assert.equal(r.status, 200, JSON.stringify(r.json));
    assert.deepEqual(r.json.busca, PERFIL.busca);
    assert.equal(r.json.repaso.accion, "sigue");
    const f = await llamar("POST", "/api/repaso", a.token, { texto: "mira https://x.com" });
    assert.equal(f.status, 400, "un resto como «mira» no es algo que buscar");
    assert.deepEqual((await llamar("GET", "/api/yo", a.token)).json.busca, PERFIL.busca);
  } finally { await app.cerrar(); }
});

test("repaso: algo nuevo se añade, sin duplicados, y rehace las propuestas que nadie ha tocado", async () => {
  const { app, llamar, alta } = await arrancar();
  try {
    const a = await alta("yo-repaso-2", "Marina");
    await llamar("POST", "/api/perfil", a.token, PERFIL);
    const antes = (await llamar("GET", "/api/propuestas", a.token)).json.propuestas.map((p: any) => p.id);
    assert.ok(antes.length > 0);
    const r = await llamar("POST", "/api/repaso", a.token, { texto: "Pues ahora busco alguien que haya levantado una ronda semilla" });
    assert.equal(r.status, 200, JSON.stringify(r.json));
    assert.equal(r.json.repaso.accion, "anade");
    assert.deepEqual(r.json.busca, ["Alguien que haya levantado una ronda semilla", ...PERFIL.busca]);
    const despues = (await llamar("GET", "/api/propuestas", a.token)).json.propuestas.map((p: any) => p.id);
    assert.ok(despues.length > 0);
    assert.ok(despues.every((id: string) => !antes.includes(id)), "las propuestas sin tocar se recalculan");
    const otra = await llamar("POST", "/api/repaso", a.token, { texto: "alguien que haya levantado una ronda semilla" });
    assert.equal(otra.json.busca.length, 2, "sin duplicados");
    const cambio = await llamar("POST", "/api/repaso", a.token, { texto: "Ya no busco nada de eso, ahora busco diseñadora de producto senior" });
    assert.equal(cambio.json.repaso.accion, "sustituye");
    assert.deepEqual(cambio.json.busca, ["Diseñadora de producto senior"]);
  } finally { await app.cerrar(); }
});

test("POST /api/salir invalida el token y DELETE /api/yo borra la cuenta y lo suyo", async () => {
  const { app, llamar, alta } = await arrancar();
  try {
    const a = await alta("yo-salir-a", "Ana"), b = await alta("yo-salir-b", "Bea");
    assert.equal((await llamar("POST", "/api/salir", a.token)).status, 200);
    assert.equal((await llamar("GET", "/api/yo", a.token)).status, 401);
    const par = (await llamar("POST", "/api/demo/pareja", b.token, { a: b.usuario.id, b: a.usuario.id, match: true })).json;
    assert.ok(par.quedada_id);
    assert.equal((await llamar("DELETE", "/api/yo", b.token)).status, 200);
    assert.equal((await llamar("GET", "/api/yo", b.token)).status, 401);
    const n = (sql: string, ...p: string[]) => (app.db.prepare(sql).get(...p) as any).n;
    assert.equal(n("SELECT COUNT(*) AS n FROM usuarios WHERE id = ?", b.usuario.id), 0);
    assert.equal(n("SELECT COUNT(*) AS n FROM quedadas WHERE a = ? OR b = ?", b.usuario.id, b.usuario.id), 0);
    assert.equal(n("SELECT COUNT(*) AS n FROM propuestas WHERE a = ? OR b = ?", b.usuario.id, b.usuario.id), 0);
    const kit = (await llamar("POST", "/api/demo/entrar", undefined, { persona_id: "R001" })).json;
    assert.equal((await llamar("DELETE", "/api/yo", kit.token)).status, 409, "las personas del kit no se borran");
  } finally { await app.cerrar(); }
});

test("demo/pareja: el id vale con cualquier mayúscula, 404 si no existe y no duplica", async () => {
  const { app, llamar, alta } = await arrancar();
  try {
    const a = await alta("yo-par-a", "Ana"), b = await alta("yo-par-b", "Bea");
    const tecleado = b.usuario.id.toUpperCase();
    const r1 = await llamar("POST", "/api/demo/pareja", a.token, { a: a.usuario.id, b: tecleado, match: true });
    assert.equal(r1.status, 200, JSON.stringify(r1.json));
    const r2 = await llamar("POST", "/api/demo/pareja", a.token, { a: a.usuario.id, b: tecleado, match: true });
    assert.deepEqual(r2.json, r1.json, "un doble toque no crea otra propuesta");
    assert.equal((app.db.prepare("SELECT COUNT(*) AS n FROM propuestas WHERE (a = ? AND b = ?) OR (a = ? AND b = ?)").get(a.usuario.id, b.usuario.id, b.usuario.id, a.usuario.id) as any).n, 1);
    const no = await llamar("POST", "/api/demo/pareja", a.token, { a: a.usuario.id, b: "Unoexiste00", match: true });
    assert.equal(no.status, 404);
    assert.match(no.json.error, /No existe esa persona/);
    assert.equal((await llamar("POST", "/api/demo/pareja", a.token, { a: a.usuario.id, b: a.usuario.id.toUpperCase(), match: true })).status, 400);
  } finally { await app.cerrar(); }
});
