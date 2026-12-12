// Gracias con rasgo (contrato v1.5): enviar, idempotencia, permisos, validación, limpieza del texto, reacción y demo.
import { test } from "node:test";
import assert from "node:assert/strict";
import { readFileSync } from "node:fs";
import type { AddressInfo } from "node:net";
import { crearApp, type Opciones } from "./app.ts";
import { rasgoDeKit } from "./gracias.ts";

const RED = JSON.parse(readFileSync(new URL("../data/demo/red-sembrada.json", import.meta.url), "utf8"));
const ANA = RED.pareja.a as string;
const BRUNO = RED.pareja.b as string;
const CARLA = RED.presentaciones[0].presentado as string; // no está en el café de la pareja
const CONEXION = "Cs-pareja";

async function arrancar(o: Opciones = {}) {
  const app = await crearApp({ demo: true, retrasoKitMs: 20, graciasKitMs: 60000, kitAgita: false, ...o });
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
  const entrar = async (id: string) => (await llamar("POST", "/api/demo/entrar", undefined, { persona_id: id })).json.token as string;
  const ta = await entrar(ANA), tb = await entrar(BRUNO);
  const dar = (t: string, body: unknown, conexion = CONEXION) => llamar("POST", `/api/conexiones/${conexion}/gracias`, t, body);
  return { app, llamar, entrar, ta, tb, dar };
}
const esperar = (ms: number) => new Promise((r) => setTimeout(r, ms));

test("crear gracias: devuelve Gracias con las dos personas reveladas", async () => {
  const { app, ta, dar } = await arrancar();
  try {
    const r = await dar(ta, { rasgos: ["claridad", "paciencia"], texto: "Me llevo la idea de las entrevistas." });
    assert.equal(r.status, 200);
    assert.match(r.json.id, /^G/);
    assert.equal(r.json.conexion_id, CONEXION);
    assert.equal(r.json.de.id, ANA);
    assert.equal(r.json.a.id, BRUNO);
    assert.ok(r.json.a.nombre);
    assert.deepEqual(r.json.rasgos, ["claridad", "paciencia"]);
    assert.equal(r.json.texto, "Me llevo la idea de las entrevistas.");
    assert.equal(r.json.reaccion, undefined);
    assert.ok(!Number.isNaN(Date.parse(r.json.creada)));
    const senales = (app.motor.stub as any).senales as { de: string; a: string; tipo: string }[];
    assert.ok(senales.some((s) => s.tipo === "gracias" && s.de === ANA && s.a === BRUNO));
  } finally { await app.cerrar(); }
});

test("repetir devuelve las mismas gracias (idempotente)", async () => {
  const { app, ta, dar } = await arrancar();
  try {
    const una = await dar(ta, { rasgos: ["claridad"] });
    const dos = await dar(ta, { rasgos: ["franqueza"], texto: "otra cosa" });
    assert.equal(dos.status, 200);
    assert.equal(dos.json.id, una.json.id);
    assert.deepEqual(dos.json.rasgos, ["claridad"]);
    assert.equal((app.db.prepare("SELECT COUNT(*) AS n FROM gracias").get() as any).n, 1);
  } finally { await app.cerrar(); }
});

test("alguien fuera de la conexión recibe 404", async () => {
  const { app, entrar, dar } = await arrancar();
  try {
    const tc = await entrar(CARLA);
    const r = await dar(tc, { rasgos: ["claridad"] });
    assert.equal(r.status, 404);
    assert.equal(r.json.error, "No encuentro esa conexión.");
    assert.equal((await dar(tc, { rasgos: ["claridad"] }, "C-no-existe")).status, 404);
  } finally { await app.cerrar(); }
});

test("rasgos: 0, 3, desconocido o repetido dan 400", async () => {
  const { app, ta, dar } = await arrancar();
  try {
    for (const rasgos of [[], ["claridad", "paciencia", "franqueza"], ["simpatia"], ["claridad", "claridad"], "claridad", undefined]) {
      assert.equal((await dar(ta, { rasgos })).status, 400, JSON.stringify(rasgos));
    }
    assert.equal((await dar(ta, { rasgos: ["claridad"], texto: 42 })).status, 400);
  } finally { await app.cerrar(); }
});

test("el texto se limpia (sin email, URL ni teléfono) y se corta a 200; vacío = sin texto", async () => {
  const { app, ta, tb, dar } = await arrancar();
  try {
    const largo = "Gracias por escucharme con calma y por la idea del portfolio. ".repeat(10) + "Escríbeme a ana@ejemplo.com o al 612 345 678, https://ana.dev";
    const r = await dar(ta, { rasgos: ["paciencia"], texto: "Escríbeme a ana@ejemplo.com o al 612 345 678, mira https://ana.dev " + largo });
    assert.equal(r.status, 200);
    assert.ok(r.json.texto.length <= 200, `${r.json.texto.length}`);
    assert.doesNotMatch(r.json.texto, /@|https?:|612/);
    const vacia = await dar(tb, { rasgos: ["generosidad"], texto: "   " });
    assert.equal(vacia.json.texto, undefined);
    assert.equal((app.db.prepare("SELECT texto FROM gracias WHERE id = ?").get(vacia.json.id) as any).texto, null);
  } finally { await app.cerrar(); }
});

test("reacción: quien recibe contesta (200, una vez); quien envía, 403; otro, 404", async () => {
  const { app, llamar, entrar, ta, tb, dar } = await arrancar();
  try {
    const g = (await dar(ta, { rasgos: ["claridad"] })).json;
    assert.equal((await llamar("POST", `/api/gracias/${g.id}/reaccion`, ta, { reaccion: "alegrado" })).status, 403);
    assert.equal((await llamar("POST", `/api/gracias/${g.id}/reaccion`, tb, { reaccion: "otra" })).status, 400);
    const r = await llamar("POST", `/api/gracias/${g.id}/reaccion`, tb, { reaccion: "alegrado" });
    assert.equal(r.status, 200);
    assert.equal(r.json.reaccion, "alegrado");
    assert.equal((await llamar("POST", `/api/gracias/${g.id}/reaccion`, tb, { reaccion: "alegrado" })).json.reaccion, "alegrado");
    const tc = await entrar(CARLA);
    assert.equal((await llamar("POST", `/api/gracias/${g.id}/reaccion`, tc, { reaccion: "alegrado" })).status, 404);
    assert.equal((await llamar("POST", `/api/gracias/G-nada/reaccion`, tb, { reaccion: "alegrado" })).status, 404);
    // Quien envió ve la reacción en sus enviadas.
    const deAna = (await llamar("GET", "/api/gracias", ta)).json;
    assert.equal(deAna.enviadas[0].reaccion, "alegrado");
  } finally { await app.cerrar(); }
});

test("GET /api/gracias separa recibidas y enviadas", async () => {
  const { app, llamar, ta, tb, dar } = await arrancar();
  try {
    await dar(ta, { rasgos: ["claridad"] });
    await dar(tb, { rasgos: ["generosidad", "me_hizo_pensar"] });
    const deAna = (await llamar("GET", "/api/gracias", ta)).json;
    assert.equal(deAna.enviadas.length, 1);
    assert.equal(deAna.recibidas.length, 1);
    assert.equal(deAna.enviadas[0].a.id, BRUNO);
    assert.equal(deAna.recibidas[0].de.id, BRUNO);
    assert.deepEqual(deAna.recibidas[0].rasgos, ["generosidad", "me_hizo_pensar"]);
  } finally { await app.cerrar(); }
});

test("demo: la persona del kit devuelve las gracias sola (GRACIAS_KIT_MS)", async () => {
  const { app, llamar, ta, dar } = await arrancar({ graciasKitMs: 10 });
  try {
    await dar(ta, { rasgos: ["claridad"] });
    await esperar(80);
    const deAna = (await llamar("GET", "/api/gracias", ta)).json;
    assert.equal(deAna.recibidas.length, 1);
    assert.equal(deAna.recibidas[0].de.id, BRUNO);
    assert.deepEqual(deAna.recibidas[0].rasgos, [rasgoDeKit(BRUNO)]);
    assert.equal(deAna.recibidas[0].texto, undefined);
  } finally { await app.cerrar(); }
});
