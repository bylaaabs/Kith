import { test } from "node:test";
import assert from "node:assert/strict";
import { dataset, type Persona } from "./personas.ts";
import { preseleccionar } from "./preseleccion.ts";

const { personas, relaciones } = dataset();

test("preseleccionar solo devuelve candidatos con comunidad en común", () => {
  const quien: Persona = { ...personas[0], comunidades: ["ccm"] };
  const sala: Persona[] = personas.slice(1, 80).map((p, i) => ({ ...p, comunidades: i % 2 ? ["nova"] : ["nova", "ccm"] }));
  const salida = preseleccionar(quien, sala, relaciones, 80);
  assert.ok(salida.length > 0);
  for (const c of salida) assert.ok(c.persona.comunidades!.includes("ccm"), c.persona.id);
});

test("sin comunidades, preseleccionar se comporta como antes", () => {
  const quien = personas[0];
  const a = preseleccionar(quien, personas, relaciones, 80).map((c) => c.persona.id);
  const b = preseleccionar(quien, personas.map((p) => ({ ...p, comunidades: ["nova"] })), relaciones, 80).map((c) => c.persona.id);
  assert.deepEqual(a, b);
});
