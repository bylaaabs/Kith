// Calidad del emparejamiento sin clave de Claude: banco de 14 casos (bench/casos-reglas.ts).
// Antes de este cambio: 17/42 propuestas razonables y "ingeniero de caminos" para quien busca producto en fintech.
import { test } from "node:test";
import assert from "node:assert/strict";
import { medir, resumen } from "./bench/medir-reglas.ts";
import { destino, conceptosBusca, afinidad, objetivoDe } from "./objetivo.ts";
import { desdePerfilTexto } from "./personas.ts";
import { CONFIG } from "./puntuacion.ts";

test("destino: lo que quiere, no de dónde viene", () => {
  const t = "Busco pasar de consultoría a producto en una fintech: alguien que haya hecho ese salto y me cuente cómo";
  assert.deepEqual(conceptosBusca(t), ["producto", "fintech"]);
  assert.ok(!destino(t).includes("consultor"));
  assert.deepEqual(conceptosBusca("Quiero dejar el despacho y pasar a compliance en un banco"), ["finanzas", "compliance"]);
  assert.ok(conceptosBusca("Soy abogada y quiero un cofundador técnico, alguien que haya sido CTO").includes("cofundador"));
  assert.ok(!conceptosBusca("Soy abogada y quiero un cofundador técnico").includes("legal"));
});

test("afinidad: la experiencia del candidato (rol, puestos pasados, sector) cuenta aunque no lo diga en P22", () => {
  const user = desdePerfilTexto({ id: "U-t", rol: "Consultora", nivel: "", ciudad: "Madrid", busca: ["Quiero pasar a producto en una fintech"], ofrece: [] });
  const pm = desdePerfilTexto({ id: "U-pm", rol: "Senior product manager", nivel: "Senior", ciudad: "Madrid", sector: "Fintech / pagos", busca: [], ofrece: [] });
  const ingeniero = desdePerfilTexto({ id: "U-ic", rol: "Ingeniero de caminos en consultora de infraestructuras", nivel: "Senior", ciudad: "Madrid", busca: [], ofrece: [] });
  const exPm = desdePerfilTexto({ id: "U-ex", rol: "Directora comercial", nivel: "Senior", ciudad: "Madrid", trayectoria: "Antes fue product manager en una neobanca", busca: [], ofrece: [] });
  const o = objetivoDe(user);
  assert.ok(afinidad(o, pm) > 0.9);
  assert.equal(afinidad(o, ingeniero), 0);
  assert.ok(afinidad(o, exPm) > 0 && afinidad(o, exPm) < afinidad(o, pm));
});

test("banco sin clave: la mayoría del top 3 encaja con lo que se busca y nada es absurdo", async () => {
  const m = await medir(false);
  const r = resumen(m);
  assert.ok(r.aciertos >= 28, `solo ${r.aciertos}/${r.propuestas} buenas`);
  assert.equal(r.absurdos, 0);
  assert.equal(r.casosConAlgunAcierto, r.casos, "hay un caso sin ninguna propuesta razonable");
  assert.ok(m.every((x) => x.top.length === 3), "cada caso recibe 3 propuestas (máx. por semana)");
  const c01 = m.find((x) => x.caso.id === "U-C01")!;
  assert.ok(c01.top.every((t) => !/caminos/i.test(t.rol)), "el caso del ingeniero de caminos");
  assert.ok(c01.aciertos >= 1);
  assert.equal(CONFIG.capacidad, 3);
});

test("banco con el pool de Nova: las personas de Nova que encajan compiten", async () => {
  const m = await medir(true);
  const r = resumen(m);
  assert.ok(r.aciertos >= 30, `solo ${r.aciertos}/${r.propuestas} buenas`);
  assert.equal(r.absurdos, 0);
  const ideales: Record<string, string> = { "U-C01": "NV-t1", "U-C04": "NV-t5", "U-C08": "NV-t7", "U-C12": "NV-t10", "U-C14": "NV-t11" };
  for (const [caso, nv] of Object.entries(ideales)) {
    const x = m.find((y) => y.caso.id === caso)!;
    assert.ok(x.top.some((t) => t.id === nv || (t.id.startsWith("NV-") && t.bueno)), `${caso}: ninguna persona de Nova que encaja en el top 3 (${x.top.map((t) => t.rol).join(" | ")})`);
  }
});
