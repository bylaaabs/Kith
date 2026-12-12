// Demo con dos iPhone: el mismo número al final del nombre empareja a dos personas reales (solo con atajos de demo).
import { test } from "node:test";
import assert from "node:assert/strict";

async function arrancar(atajos: boolean) {
  delete process.env.DEMO;
  if (atajos) process.env.ATAJOS_DEMO = "1"; else delete process.env.ATAJOS_DEMO;
  process.env.KITH_MOTOR = "stub";
  const { crearApp } = await import("./app.ts");
  const app = await crearApp({ demo: false, retrasoKitMs: 20, kitAgita: false });
  await new Promise<void>((r) => app.server.listen(0, "127.0.0.1", () => r()));
  const base = `http://127.0.0.1:${(app.server.address() as { port: number }).port}`;
  const llamar = async (metodo: string, ruta: string, token?: string, body?: unknown) => {
    const r = await fetch(base + ruta, {
      method: metodo,
      headers: { "content-type": "application/json", ...(token ? { authorization: `Bearer ${token}` } : {}) },
      body: body === undefined ? undefined : JSON.stringify(body),
    });
    return { status: r.status, json: await r.json() as any };
  };
  const persona = async (nombre: string) => {
    const alta = (await llamar("POST", "/api/alta", undefined, { apple_user: `demo-${nombre}`, nombre, disponibilidad: ["lab-tarde", "fin-manana"] })).json;
    const perfil = await llamar("POST", "/api/perfil", alta.token, { busca: ["socios para mi startup"], ofrece: ["producto y ventas"] });
    assert.equal(perfil.status, 200);
    return { id: alta.usuario.id as string, token: alta.token as string };
  };
  return { app, llamar, persona };
}

test("con atajos, «Ángel Martín 1» y «Álvaro Carpintero 1» se reciben como primera carta y hacen match", async () => {
  const { app, llamar, persona } = await arrancar(true);
  try {
    const angel = await persona("Ángel Martín 1");
    const otra = await persona("Otra Persona 2");
    // Ángel ya tiene su tirada antes de que llegue Álvaro: la carta de Álvaro debe ponerse la primera.
    const antes = (await llamar("GET", "/api/propuestas", angel.token)).json.propuestas;
    const alvaro = await persona("Álvaro Carpintero 1");

    const deAlvaro = (await llamar("GET", "/api/propuestas", alvaro.token)).json.propuestas;
    const deAngel = (await llamar("GET", "/api/propuestas", angel.token)).json.propuestas;
    assert.equal(deAngel.length, antes.length + 1, "a Ángel se le suma la carta de Álvaro");
    assert.equal(deAlvaro[0].id, deAngel[0].id, "la misma propuesta, la primera para los dos");
    const p = deAlvaro[0];
    assert.ok(p.porque_para_ti, "con el porqué del motor");

    const deOtra = (await llamar("GET", "/api/propuestas", otra.token)).json.propuestas;
    assert.ok(!deOtra.some((x: any) => x.id === p.id), "otro número no entra en la pareja");

    // Pedirla otra vez no la duplica.
    assert.equal((await llamar("GET", "/api/propuestas", alvaro.token)).json.propuestas.filter((x: any) => x.id === p.id).length, 1);

    // Flujo real: aceptan los dos y hay quedada, con Kith proponiendo sitio y hora.
    assert.equal((await llamar("POST", `/api/propuestas/${p.id}/responder`, alvaro.token, { acepta: true })).json.estado, "aceptada");
    const match = (await llamar("POST", `/api/propuestas/${p.id}/responder`, angel.token, { acepta: true })).json;
    assert.equal(match.estado, "match");
    assert.ok(match.quedada_id);
    const quedada = (await llamar("GET", `/api/quedadas/${match.quedada_id}`, alvaro.token)).json;
    assert.equal(quedada.estado, "propuesta");
    assert.ok(quedada.local && quedada.hora, "Kith trae sitio y hora");
    assert.ok(alvaro.id && angel.id);
  } finally {
    await app.cerrar();
  }
});

test("sin atajos de demo, el número del nombre no empareja a nadie", async () => {
  const { app, llamar, persona } = await arrancar(false);
  try {
    const a = await persona("Ángel Martín 1");
    const b = await persona("Álvaro Carpintero 1");
    const deA = (await llamar("GET", "/api/propuestas", a.token)).json.propuestas;
    const deB = (await llamar("GET", "/api/propuestas", b.token)).json.propuestas;
    assert.ok(!deA.some((x: any) => deB.some((y: any) => y.id === x.id)), "no comparten propuesta");
  } finally {
    await app.cerrar();
    delete process.env.ATAJOS_DEMO;
  }
});
