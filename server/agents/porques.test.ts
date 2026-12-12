// Porqués de plantilla: suenan a persona (sin «comillas» ni "Buscas X: ") y tres seguidos no empiezan igual.
import { test } from "node:test";
import assert from "node:assert/strict";
import { dataset } from "./personas.ts";
import { etiquetasRapidas } from "./etiquetas.ts";
import { crearComunidad, mutuo, orientar, todosLosPares, type Par } from "./puntuacion.ts";
import { propuestaPlantilla, arranque, VARIANTES_PLANTILLA } from "./match.ts";

process.env.DEMO = "1";
const { personas, relaciones } = dataset();
const com = crearComunidad(personas.map((p) => ({ persona: p, et: etiquetasRapidas(p) })), relaciones);
const PALABRAS_PROHIBIDAS = /networking|conectar|\bmatch\b|la ia\b|[!¡]/i;

test("porqués de plantilla: sin comillas pegadas, sin 'Buscas X: «' y sin palabras fuera de la voz", () => {
  let n = 0;
  for (const par of todosLosPares(com).slice(0, 300)) {
    const pm = propuestaPlantilla(par, com.perfiles.get(par.a)!, com.perfiles.get(par.b)!);
    for (const t of [pm.porque_para_a, pm.porque_para_b]) {
      assert.doesNotMatch(t, /Buscas [^:]{1,60}: ?«/, t);
      assert.doesNotMatch(t, /[«»"“”]/, t);
      assert.doesNotMatch(t, PALABRAS_PROHIBIDAS, t);
      assert.ok(t.length < 420 && /[.]$/.test(t) && !/ {2}/.test(t), `corto y completo: ${t}`);
    }
    n++;
  }
  assert.ok(n >= 200);
});

test("tres propuestas de plantilla seguidas no empiezan igual (con y sin variación forzada)", () => {
  const yo = [...com.perfiles.keys()].find((id) => /^R\d+$/.test(id))!;
  const pares: Par[] = [...com.perfiles.values()]
    .map((o) => mutuo(com.perfiles.get(yo)!, o, com))
    .filter((p): p is Par => !!p?.pasa)
    .slice(0, 3)
    .map((p) => orientar(p, yo));
  assert.equal(pares.length, 3);
  // Misma variante para las tres: empezarían igual; rotándola, no.
  const igual = pares.map((p) => arranque(propuestaPlantilla(p, com.perfiles.get(p.a)!, com.perfiles.get(p.b)!, 0).porque_para_a));
  assert.equal(new Set(igual).size, 1);
  const distintos = pares.map((p, i) => arranque(propuestaPlantilla(p, com.perfiles.get(p.a)!, com.perfiles.get(p.b)!, i).porque_para_a));
  assert.equal(new Set(distintos).size, 3, distintos.join(" | "));
  assert.ok(VARIANTES_PLANTILLA >= 3);
});

// --- Textos de Claude: nada negativo, nada cruzado, nada con género ---------------------------------
import { mkdtempSync } from "node:fs";
import { tmpdir } from "node:os";
import path from "node:path";
import { ENCAJE_NEGATIVO, LADOS_CRUZADOS, explicarConClaude } from "./match.ts";
import { marcasGenero } from "./anonimato.ts";

process.env.KITH_ESTADO_DIR = mkdtempSync(path.join(tmpdir(), "kith-porques-"));

test("encaje negativo: los textos que dicen lo que no hay se detectan; los positivos, no", () => {
  for (const t of [
    "No es la persona que te enseñe ese salto.", "Te aporta poco para cofundar.", "Aquí aportarías poco en el negocio.",
    "No encaja del todo con tu idea.", "No ha hecho el salto de consultoría a producto.", "No viene de consultoría, así que no conoce tu caso.",
    "Tiene experiencia, pero no en fintech.", "Sabe de ventas, aunque no de producto.",
  ]) assert.match(t, ENCAJE_NEGATIVO, t);
  for (const t of [
    "Lleva años en producto de pagos y llegó desde ventas, así que conoce el salto que quieres dar. Pregúntale qué le habría gustado saber.",
    "Ha fundado una startup de herramientas para ganadería y busca a alguien técnico para montarla.",
  ]) assert.doesNotMatch(t, ENCAJE_NEGATIVO, t);
});

test("lados cruzados: 'Ya has levantado una startup…' (la otra persona en segunda) se detecta; 'Si llevas años…' no", () => {
  for (const t of ["Ya has levantado una startup y has vivido un cierre.", "Llegas al sector desde recepción de hotel.", "Tú llevas años en modelos.", "Eres CTO en salud digital."])
    assert.ok(LADOS_CRUZADOS.test(t), t);
  for (const t of ["Lleva años en producto de pagos.", "Si llevas años en consultoría, te sirve su salto.", "Tiene una startup y busca a alguien técnico.", "Quieres pasar a producto y esta persona lo hizo."])
    assert.ok(!LADOS_CRUZADOS.test(t), t);
});

const parClaro = () => {
  const par = todosLosPares(com)[0];
  return { par, A: com.perfiles.get(par.a)!, B: com.perfiles.get(par.b)! };
};
const clienteFalso = (o: Record<string, unknown>) => ({ messages: { parse: async () => ({ parsed_output: o, stop_reason: "end_turn", usage: { input_tokens: 10, output_tokens: 10 } }) } }) as never;
const salida = (a: string, b: string, punt = 4) => ({ puntuacion_a: punt, puntuacion_b: punt, a_lee_sobre_b: a, b_lee_sobre_a: b, pregunta: "¿Qué te habría ahorrado tiempo?", citas: [] });

test("Claude con encaje flojo (puntuación < 3) no se propone: ni él ni la plantilla", async () => {
  const { par, A, B } = parClaro();
  const r = await explicarConClaude(par, A, B, clienteFalso(salida("Lleva años en esto. Pregúntale cómo empezó.", "Lleva años en esto. Pregúntale cómo empezó.", 2)));
  assert.equal(r.verificada, false);
  assert.match(r.fallos?.join(" ") ?? "", /encaje flojo/);
});

test("Claude con texto negativo, cruzado o con género: el texto final es la plantilla, sin marcas", async () => {
  const { par, A, B } = parClaro();
  for (const malo of [
    "No es la persona que te enseñe ese salto. Pregúntale cómo empezó.",
    "Ya has levantado una startup y has vivido un cierre. Cuéntale qué buscas.",
    "Es un cofundador con mucha experiencia en logística. Pregúntale cómo empezó.",
    "Es una mentora con mucha experiencia en logística. Pregúntale cómo empezó.",
  ]) {
    const r = await explicarConClaude(par, A, B, clienteFalso(salida(malo, malo)));
    assert.equal(r.fuente, "plantilla", malo);
    for (const t of [r.porque_para_a, r.porque_para_b]) {
      assert.notEqual(t, malo);
      assert.doesNotMatch(t, ENCAJE_NEGATIVO);
      assert.deepEqual(marcasGenero(t), [], t);
    }
  }
});

test("el filtro de género mira cómo se describe a la persona, no el tema: 'busca cofundador o socios' pasa, 'es un cofundador' no", () => {
  assert.deepEqual(marcasGenero("Tiene una empresa que busca cofundador o socios técnicos para escalarla."), []);
  assert.deepEqual(marcasGenero("Busca un socio con experiencia en cocina."), []);
  assert.notDeepEqual(marcasGenero("Es un cofundador con experiencia."), []);
  assert.notDeepEqual(marcasGenero("Es una socia con experiencia."), []);
});
