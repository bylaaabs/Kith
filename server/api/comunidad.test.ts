// Comunidad en el alta, en las propuestas y en las vistas; registro con correo y estadísticas.
import { test } from "node:test";
import assert from "node:assert/strict";
import type { AddressInfo } from "node:net";
import { crearApp, type Opciones } from "./app.ts";
import { dataset } from "./kit.ts";
import { crearMotorStub } from "./motor-stub.ts";
import { abrirDB } from "./db.ts";
import { comunidadesDe, compartenComunidad, esComunidad } from "./comunidades.ts";
import { mkdtempSync, rmSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";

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
const comunidadesDeId = (app: any, id: string): string[] => JSON.parse(comunidadesEnBD(app, id));
const SOLO_NOVA = dataset.personas[100].id; // los 40 primeros son también de claude-community-madrid
const DEL_EVENTO = dataset.personas[0].id;

async function altaSoloCcm(llamar: any, n: string) {
  const r = (await llamar("POST", "/api/alta", undefined, {
    apple_user: `ap-${n}`, nombre: `Persona ${n}`, disponibilidad: ["lab-tarde"],
  })).json;
  return r as { token: string; usuario: { id: string } };
}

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

test("propuestas: un usuario solo de claude-community-madrid nunca recibe a alguien solo de nova (stub)", async () => {
  const { app, llamar } = await arrancar();
  try {
    const { token, usuario } = await altaSoloCcm(llamar, "stub");
    const { json } = await llamar("GET", "/api/propuestas", token);
    assert.ok(json.propuestas.length > 0, "el kit del evento le da candidatos");
    const filas = app.db.prepare("SELECT a, b FROM propuestas WHERE a = ? OR b = ?").all(usuario.id, usuario.id) as any[];
    for (const f of filas) {
      const otro = f.a === usuario.id ? f.b : f.a;
      assert.ok(comunidadesDeId(app, otro).includes("claude-community-madrid"), `${otro} no es de su comunidad`);
    }
  } finally {
    await app.cerrar();
  }
});

test("la comunidad sale en propuestas, en Mi red y en el usuario (nombres visibles)", async () => {
  const { app, llamar } = await arrancar();
  try {
    const ccm = await altaSoloCcm(llamar, "vista");
    assert.deepEqual((await llamar("GET", "/api/yo", ccm.token)).json.comunidades, ["Claude Community Madrid"]);
    assert.deepEqual(ccm.usuario, (await llamar("GET", "/api/yo", ccm.token)).json); // el alta devuelve lo mismo
    const { json } = await llamar("GET", "/api/propuestas", ccm.token);
    assert.ok(json.propuestas.length > 0);
    for (const p of json.propuestas) assert.equal(p.comunidad, "Claude Community Madrid");

    const nova = (await llamar("POST", "/api/alta", undefined, { apple_user: "ap-nv", nombre: "Nova", comunidad: "nova" })).json;
    assert.deepEqual(nova.usuario.comunidades, ["Nova"]);
    const pn = (await llamar("GET", "/api/propuestas", nova.token)).json.propuestas;
    assert.ok(pn.length > 0);
    for (const p of pn) assert.equal(p.comunidad, "Nova");

    // Una persona del evento (nova + ccm) con otra del evento: gana Claude Community Madrid.
    const kit = (await llamar("POST", "/api/demo/entrar", undefined, { persona_id: DEL_EVENTO })).json;
    assert.deepEqual(kit.usuario.comunidades, ["Nova", "Claude Community Madrid"]);
    app.db.prepare("INSERT INTO conexiones (id, a, b, donde, cuando, origen) VALUES ('C1', ?, ?, 'Café', ?, 'encuentro')")
      .run(DEL_EVENTO, dataset.personas[1].id, new Date().toISOString());
    app.db.prepare("INSERT INTO conexiones (id, a, b, donde, cuando, origen) VALUES ('C2', ?, ?, 'Café', ?, 'encuentro')")
      .run(DEL_EVENTO, SOLO_NOVA, new Date().toISOString());
    const red = (await llamar("GET", "/api/red", kit.token)).json as any[];
    assert.equal(red.find((c) => c.id === "C1").comunidad, "Claude Community Madrid");
    assert.equal(red.find((c) => c.id === "C2").comunidad, "Nova");
  } finally {
    await app.cerrar();
  }
});

test("registro: pide nombre y correo válidos, guarda uno por correo y /api/stats cuenta por comunidad", async () => {
  const { app, llamar } = await arrancar();
  try {
    const demo = (await llamar("POST", "/api/demo/entrar", undefined, { persona_id: "R007" })).json;
    const ccm = await altaSoloCcm(llamar, "reg");
    assert.equal((await llamar("POST", "/api/registro", undefined, { nombre: "A", email: "a@b.co" })).status, 401);
    for (const mal of [{ nombre: "", email: "a@b.co" }, { nombre: "Ana" }, { nombre: "Ana", email: "a@b" }, { nombre: "Ana", email: "no es correo@x.com" }]) {
      assert.equal((await llamar("POST", "/api/registro", demo.token, mal)).status, 400, JSON.stringify(mal));
    }
    assert.deepEqual((await llamar("GET", "/api/stats")).json, { altas: { total: 0, por_comunidad: {} } });

    assert.deepEqual((await llamar("POST", "/api/registro", demo.token, { nombre: "Ana Ruiz", email: "Ana@Ejemplo.com" })).json, { ok: true });
    await llamar("POST", "/api/registro", demo.token, { nombre: "Ana R.", email: "ana@ejemplo.com" }); // mismo correo: no duplica
    await llamar("POST", "/api/registro", ccm.token, { nombre: "Luis", email: "luis@ejemplo.com" });
    const fila = app.db.prepare("SELECT * FROM registros WHERE email = 'ana@ejemplo.com'").get() as any;
    assert.equal(fila.nombre, "Ana R.");
    assert.equal(fila.usuario, "R007");
    assert.equal(fila.comunidad, "nova"); // R007 es de las dos: manda la de origen del alta (la primera guardada), no la primera por orden
    assert.deepEqual((await llamar("GET", "/api/stats")).json, { altas: { total: 2, por_comunidad: { nova: 1, "claude-community-madrid": 1 } } });
    assert.equal((await llamar("POST", "/api/registro", demo.token, { nombre: "Eva", email: "eva@ejemplo.com", comunidad: "inventada" })).status, 400);
    await llamar("POST", "/api/registro", demo.token, { nombre: "Eva", email: "eva@ejemplo.com", comunidad: "nova" });
    assert.deepEqual((await llamar("GET", "/api/stats")).json, { altas: { total: 3, por_comunidad: { nova: 2, "claude-community-madrid": 1 } } });
  } finally {
    await app.cerrar();
  }
});

test("el stub solo propone dentro de la comunidad de la persona", async () => {
  const personas = dataset.personas.map((p, i) => ({ ...p, comunidades: i === 0 ? ["claude-community-madrid"] : i < 60 ? ["claude-community-madrid"] : ["nova"] }));
  const motor = crearMotorStub({ personas: () => personas as any, relaciones: dataset.relaciones });
  const propuestas = await motor.proponerPara(personas[0].id);
  assert.ok(propuestas.length > 0);
  const soloCcm = new Set(personas.filter((p) => p.comunidades.includes("claude-community-madrid")).map((p) => p.id));
  for (const p of propuestas) assert.ok(soloCcm.has(p.b), `${p.b} es de otra comunidad`);
});

test("propuestas: la comprobación del servidor basta aunque el motor devuelva a alguien de otra comunidad", async () => {
  const { app, llamar } = await arrancar();
  try {
    const { token, usuario } = await altaSoloCcm(llamar, "motor");
    const pm = (b: string) => ({
      a: usuario.id, b, puntuacion: 1, puntuacion_a: 1, puntuacion_b: 1, porque_para_a: "x", porque_para_b: "y",
      pregunta: "¿?", citas: [], verificada: true,
    });
    // Un motor que ignora la comunidad: primero alguien solo de Nova, luego uno del evento.
    app.motor.proponerPara = async () => [pm(SOLO_NOVA), pm(DEL_EVENTO)];
    const { json } = await llamar("GET", "/api/propuestas", token);
    assert.equal(json.propuestas.length, 1);
    const filas = app.db.prepare("SELECT a, b FROM propuestas WHERE a = ?").all(usuario.id) as any[];
    assert.deepEqual(filas.map((f) => f.b), [DEL_EVENTO]);
  } finally {
    await app.cerrar();
  }
});

test("sala del evento: tampoco cuela a alguien de otra comunidad", async () => {
  const { app, llamar } = await arrancar();
  try {
    const { token, usuario } = await altaSoloCcm(llamar, "sala");
    app.db.prepare("INSERT OR IGNORE INTO checkins VALUES ('E001', ?, 0)").run(SOLO_NOVA);
    const pm = (b: string) => ({
      a: usuario.id, b, puntuacion: 1, puntuacion_a: 1, puntuacion_b: 1, porque_para_a: "x", porque_para_b: "y",
      pregunta: "¿?", citas: [], verificada: true,
    });
    app.motor.proponerSemana = async () => new Map([[usuario.id, [pm(SOLO_NOVA), pm(DEL_EVENTO)]]]);
    const { json } = await llamar("GET", "/api/eventos/E001/sala", token);
    assert.equal(json.propuestas.length, 1);
    assert.deepEqual((app.db.prepare("SELECT b FROM propuestas WHERE a = ? AND evento = 'E001'").all(usuario.id) as any[]).map((f) => f.b), [DEL_EVENTO]);
  } finally {
    await app.cerrar();
  }
});

test("agitar: dos que agitan sin ninguna comunidad en común no se emparejan", async () => {
  const { app, llamar } = await arrancar();
  try {
    const a = (await llamar("POST", "/api/alta", undefined, { apple_user: "ag-a", nombre: "A", comunidad: "nova" })).json;
    const b = (await llamar("POST", "/api/alta", undefined, { apple_user: "ag-b", nombre: "B", comunidad: "claude-community-madrid" })).json;
    const en = new Date().toISOString();
    const [ra, rb] = await Promise.all([
      llamar("POST", "/api/eventos/E001/agitar", a.token, { en }),
      llamar("POST", "/api/eventos/E001/agitar", b.token, { en }),
    ]);
    assert.deepEqual(ra.json, {});
    assert.deepEqual(rb.json, {});
  } finally {
    await app.cerrar();
  }
});

test("el stub no cuela a otra comunidad aunque la suya quede al final de la lista (en las dos direcciones)", async () => {
  const n = dataset.personas.length;
  const ccmAlFinal = dataset.personas.map((p, i) => ({ ...p, comunidades: i >= n - 60 ? ["claude-community-madrid"] : ["nova"] }));
  const motor = crearMotorStub({ personas: () => ccmAlFinal as any, relaciones: dataset.relaciones });
  const ccm = new Set(ccmAlFinal.filter((p) => p.comunidades[0] === "claude-community-madrid").map((p) => p.id));
  const delFinal = await motor.proponerPara(ccmAlFinal[n - 1].id);
  assert.ok(delFinal.length > 0);
  for (const p of delFinal) assert.ok(ccm.has(p.b), `${p.b} no es de claude-community-madrid`);
  const delPrincipio = await motor.proponerPara(ccmAlFinal[0].id);
  assert.ok(delPrincipio.length > 0);
  for (const p of delPrincipio) assert.ok(!ccm.has(p.b), `${p.b} es de otra comunidad`);
});

test("propuestas: una persona de nova no recibe a alguien solo de claude-community-madrid", async () => {
  const { app, llamar } = await arrancar();
  try {
    const nova = (await llamar("POST", "/api/alta", undefined, { apple_user: "ap-dir", nombre: "Nova", comunidad: "nova" })).json;
    app.db.prepare("INSERT INTO usuarios (id, nombre, comunidades) VALUES ('U-CCM', 'Solo CCM', ?)").run(JSON.stringify(["claude-community-madrid"]));
    const pm = (b: string) => ({
      a: nova.usuario.id, b, puntuacion: 1, puntuacion_a: 1, puntuacion_b: 1, porque_para_a: "x", porque_para_b: "y",
      pregunta: "¿?", citas: [], verificada: true,
    });
    app.motor.proponerPara = async () => [pm("U-CCM"), pm(SOLO_NOVA)];
    await llamar("GET", "/api/propuestas", nova.token);
    assert.deepEqual((app.db.prepare("SELECT b FROM propuestas WHERE a = ?").all(nova.usuario.id) as any[]).map((f) => f.b), [SOLO_NOVA]);
  } finally {
    await app.cerrar();
  }
});

test("sala: el filtro de comunidad va antes del tope, así los de fuera no gastan los huecos", async () => {
  const { app, llamar } = await arrancar();
  try {
    const { token, usuario } = await altaSoloCcm(llamar, "tope");
    const pm = (b: string) => ({
      a: usuario.id, b, puntuacion: 1, puntuacion_a: 1, puntuacion_b: 1, porque_para_a: "x", porque_para_b: "y",
      pregunta: "¿?", citas: [], verificada: true,
    });
    const soloNova = [dataset.personas[101].id, dataset.personas[102].id, dataset.personas[103].id];
    app.motor.proponerSemana = async () => new Map([[usuario.id, [...soloNova.map(pm), pm(DEL_EVENTO)]]]);
    const { json } = await llamar("GET", "/api/eventos/E001/sala", token);
    assert.equal(json.propuestas.length, 1);
  } finally {
    await app.cerrar();
  }
});

test("agitar: con el kit activado solo se empareja con alguien del kit de su comunidad", async () => {
  const { app, llamar } = await arrancar({ kitAgita: true });
  try {
    const { token, usuario } = await altaSoloCcm(llamar, "kit");
    // En la sala solo hay una persona del kit y es solo de nova: no puede salir.
    app.db.prepare("DELETE FROM checkins WHERE evento = 'E001'").run();
    app.db.prepare("INSERT INTO checkins VALUES ('E001', ?, 0)").run(SOLO_NOVA);
    const r = await llamar("POST", "/api/eventos/E001/agitar", token, { en: new Date().toISOString() });
    // La de la sala no comparte comunidad: le devuelve el agitado otra persona del kit que sí.
    const p = app.db.prepare("SELECT a, b FROM propuestas WHERE a = ? OR b = ?").get(usuario.id, usuario.id) as any;
    assert.ok(r.json.otro && p, "sale alguien del kit");
    assert.notEqual(p.a === usuario.id ? p.b : p.a, SOLO_NOVA, "nunca alguien que no comparte comunidad");
  } finally {
    await app.cerrar();
  }
});

test("migración: los usuarios reales de antes pasan a claude-community-madrid y el kit sigue en nova", async () => {
  const dir = mkdtempSync(join(tmpdir(), "kith-migra-"));
  const ruta = join(dir, "kith.db");
  try {
    const viejo = abrirDB(ruta);
    viejo.prepare("INSERT INTO usuarios (id, nombre, kit) VALUES ('U-VIEJO', 'Real de antes', 0)").run();
    viejo.exec("ALTER TABLE usuarios DROP COLUMN comunidades"); // BD de antes de las comunidades
    viejo.close();
    const db = abrirDB(ruta);
    assert.deepEqual(comunidadesDe(db, "U-VIEJO"), ["claude-community-madrid"]);
    db.prepare("INSERT INTO usuarios (id, nombre, comunidades) VALUES ('U-NUEVO', 'Real nuevo', ?)").run(JSON.stringify(["claude-community-madrid"]));
    assert.equal(compartenComunidad(db, "U-VIEJO", "U-NUEVO"), true);
    assert.ok(comunidadesDe(db, dataset.personas[100].id).includes("nova"));
    // Reabrir no vuelve a tocar nada.
    db.prepare("UPDATE usuarios SET comunidades = ? WHERE id = 'U-VIEJO'").run(JSON.stringify(["nova"]));
    db.close();
    assert.deepEqual(comunidadesDe(abrirDB(ruta), "U-VIEJO"), ["nova"]);
  } finally {
    rmSync(dir, { recursive: true, force: true });
  }
});

test("alta: ids heredados del prototipo (constructor, __proto__) no son comunidades", async () => {
  const { app, llamar } = await arrancar();
  try {
    for (const comunidad of ["constructor", "toString", "__proto__"]) {
      assert.equal((await llamar("POST", "/api/alta", undefined, { apple_user: `ap-${comunidad}`, nombre: "X", comunidad })).status, 400, comunidad);
    }
    assert.equal(esComunidad("constructor"), false);
  } finally {
    await app.cerrar();
  }
});

test("alta y registro con comunidad: null equivalen a no mandarla (un cliente JS manda null)", async () => {
  const { app, llamar } = await arrancar();
  try {
    const alta = await llamar("POST", "/api/alta", undefined, { apple_user: "demo-nulo", nombre: "Nulo", comunidad: null });
    assert.equal(alta.status, 200);
    assert.deepEqual(comunidadesDeId(app, alta.json.usuario.id), ["claude-community-madrid"]);
    const reg = await llamar("POST", "/api/registro", alta.json.token, { nombre: "Nulo", email: "nulo@example.com", comunidad: null });
    assert.equal(reg.status, 200);
  } finally { await app.cerrar(); }
});
