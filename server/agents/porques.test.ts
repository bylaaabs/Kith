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
