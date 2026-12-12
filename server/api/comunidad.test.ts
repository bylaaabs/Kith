// Comunidad en el alta, en las propuestas y en las vistas; registro con correo y estadísticas.
import { test } from "node:test";
import assert from "node:assert/strict";
import type { AddressInfo } from "node:net";
import { crearApp, type Opciones } from "./app.ts";

async function arrancar(o: Opciones = {}) {
  const app = await crearApp({ demo: true, retrasoKitMs: 20, esperaAgitarMs: 300, kitAgita: false, ...o });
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
const comunidadesEnBD = (app: any, id: string) => (app.db.prepare("SELECT comunidades FROM usuarios WHERE id = ?").get(id) as any).comunidades;

test("alta: entra en una comunidad (por defecto Claude Community Madrid) y una desconocida da 400", async () => {
  const { app, llamar } = await arrancar();
  try {
    const sin = (await llamar("POST", "/api/alta", undefined, { apple_user: "ap-1", nombre: "Uno" })).json;
    assert.equal(comunidadesEnBD(app, sin.usuario.id), '["claude-community-madrid"]');
    const nova = (await llamar("POST", "/api/alta", undefined, { apple_user: "ap-2", nombre: "Dos", comunidad: "nova" })).json;
    assert.equal(comunidadesEnBD(app, nova.usuario.id), '["nova"]');
    const mala = await llamar("POST", "/api/alta", undefined, { apple_user: "ap-3", nombre: "Tres", comunidad: "inventada" });
    assert.equal(mala.status, 400);
    assert.equal(app.db.prepare("SELECT 1 FROM usuarios WHERE apple_user = 'ap-3'").get(), undefined);
  } finally {
    await app.cerrar();
  }
});
