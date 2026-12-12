// Alta sin chat: la app manda el perfil entero de una vez (rol, ciudad, busca, ofrece, regla).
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

const PERFIL = {
  rol: "Consultora de estrategia",
  ciudad: "Madrid",
  busca: ["Alguien que ya haya hecho lo que quiero hacer: pasar de consultoría a producto en una fintech"],
  ofrece: ["Ordenar un plan de negocio y preparar una presentación a inversores"],
  regla: "Que me diga qué necesita en la primera frase",
};

test("POST /api/perfil guarda el perfil, devuelve el número de candidatos y deja pedir propuestas", async () => {
  const { app, llamar, alta } = await arrancar();
  try {
    const a = await alta("demo-perfil-1", "Marina Prueba");
    const r = await llamar("POST", "/api/perfil", a.token, PERFIL);
    assert.equal(r.status, 200, JSON.stringify(r.json));
    assert.deepEqual(r.json.usuario.busca, PERFIL.busca);
    assert.deepEqual(r.json.usuario.ofrece, PERFIL.ofrece);
    assert.equal(r.json.usuario.regla, PERFIL.regla);
    assert.equal(r.json.usuario.puesto, PERFIL.rol);
    assert.equal(r.json.usuario.ciudad, "Madrid");
    assert.equal(r.json.usuario.demo, true, "una cuenta demo-… es modo demo");
    const kit = (app.db.prepare("SELECT COUNT(*) AS n FROM usuarios WHERE kit > 0").get() as any).n;
    assert.ok(kit >= 200, `kit=${kit}`);
    assert.equal(r.json.candidatos, kit);
    const p = await llamar("GET", "/api/propuestas", a.token);
    assert.equal(p.status, 200, JSON.stringify(p.json));
    assert.ok(p.json.propuestas.length > 0, "sin propuestas tras el alta");
  } finally { await app.cerrar(); }
});

test("POST /api/perfil limpia datos personales y da 400 si busca u ofrece quedan vacíos", async () => {
  const { app, llamar, alta } = await arrancar();
  try {
    const a = await alta("demo-perfil-2", "Juan Pérez");
    const sucio = await llamar("POST", "/api/perfil", a.token, { ...PERFIL, busca: ["Un CTO para mi startup, escríbeme a juan@acme.com o https://linkedin.com/in/juan"] });
    assert.equal(sucio.status, 200, JSON.stringify(sucio.json));
    const texto = JSON.stringify(sucio.json.usuario.busca);
    assert.ok(!/@|https?:|linkedin/i.test(texto), texto);
    const vacio = await llamar("POST", "/api/perfil", a.token, { ...PERFIL, ofrece: ["https://x.com"] });
    assert.equal(vacio.status, 400);
    assert.match(vacio.json.error, /ofrecer/i);
    const sinBusca = await llamar("POST", "/api/perfil", a.token, { ...PERFIL, busca: [] });
    assert.equal(sinBusca.status, 400);
    const malTipado = await llamar("POST", "/api/perfil", a.token, { ...PERFIL, busca: "texto suelto" });
    assert.equal(malTipado.status, 400);
  } finally { await app.cerrar(); }
});

test("una cuenta con Apple no es modo demo", async () => {
  const { app, alta } = await arrancar();
  try {
    const a = await alta("001234.apple.abc", "Ana Real");
    assert.equal(a.usuario.demo, undefined);
  } finally { await app.cerrar(); }
});

test("POST /api/perfil sin sesión da 401", async () => {
  const { app, llamar } = await arrancar();
  try {
    const r = await llamar("POST", "/api/perfil", undefined, PERFIL);
    assert.equal(r.status, 401);
  } finally { await app.cerrar(); }
});
