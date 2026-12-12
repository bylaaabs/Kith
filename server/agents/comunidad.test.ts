import { test } from "node:test";
import assert from "node:assert/strict";
import { dataset, type Persona } from "./personas.ts";
import { preseleccionar } from "./preseleccion.ts";
import { configurarFuente, proponerPara, proponerSemana } from "./index.ts";

const { personas, relaciones } = dataset();

test("preseleccionar solo devuelve candidatos con comunidad en común", () => {
  const quien: Persona = { ...personas[0], comunidades: ["ccm"] };
  const sala: Persona[] = personas.slice(1, 80).map((p, i) => ({ ...p, comunidades: i % 2 ? ["nova"] : ["nova", "ccm"] }));
  const salida = preseleccionar(quien, sala, relaciones, 80);
  assert.ok(salida.length > 0);
  for (const c of salida) assert.ok(c.persona.comunidades!.includes("ccm"), c.persona.id);
});

test("sin comunidades, preseleccionar se comporta como antes (y no se queda vacío)", () => {
  const quien = personas[0];
  const a = preseleccionar(quien, personas, relaciones, 80).map((c) => c.persona.id);
  const b = preseleccionar(quien, personas.map((p) => ({ ...p, comunidades: ["nova"] })), relaciones, 80).map((c) => c.persona.id);
  assert.ok(a.length > 0);
  assert.deepEqual(a, b);
});

test("el filtro es simétrico: sin comunidades en un lado no se descarta a nadie", () => {
  const sinCom = { ...personas[0], comunidades: undefined };
  const conCom = personas.slice(1, 80).map((p) => ({ ...p, comunidades: ["nova"] }));
  assert.ok(preseleccionar(sinCom, conCom, relaciones, 80).length > 0);
  const otro = { ...personas[1], comunidades: ["nova"] };
  const sala = personas.slice(2, 80).map((p) => ({ ...p, comunidades: undefined }));
  assert.ok(preseleccionar(otro, sala, relaciones, 80).length > 0);
});

// --- Motor real (index.ts): nadie cruza de comunidad -------------------------------------------
const kit = personas.slice(0, 80).map((p, i) => ({ ...p, comunidades: i % 2 ? ["nova"] : ["claude-community-madrid"] }));
const comDe = new Map(kit.map((p) => [p.id, p.comunidades![0]]));
const cruzan = (a: string, b: string) => comDe.get(a) !== comDe.get(b);

test("el motor real (proponerPara) no cruza de comunidad", async () => {
  configurarFuente({ personas: () => kit, relaciones });
  let total = 0;
  for (const p of kit.slice(0, 20)) {
    for (const x of await proponerPara(p.id, { usarClaude: false })) { total++; assert.ok(!cruzan(p.id, x.b), `${p.id} -> ${x.b}`); }
  }
  assert.ok(total > 0);
});

test("el motor real (proponerSemana) no cruza de comunidad ni usa la caché sin comunidades", async () => {
  configurarFuente({ personas: () => kit, relaciones });
  let total = 0;
  for (const [id, l] of await proponerSemana(undefined, { usarClaude: false })) {
    for (const x of l) { total++; assert.ok(!cruzan(id, x.b), `${id} -> ${x.b}`); }
  }
  assert.ok(total > 0);
});
