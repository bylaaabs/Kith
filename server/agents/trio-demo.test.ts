import { test } from "node:test";
import assert from "node:assert/strict";
import { readFileSync } from "node:fs";
import { dataset } from "./personas.ts";
import { construirRed, RUTA_JSON, PERSONA_DEMO, SIN_TRATO, type RedSembrada } from "./trio-demo.ts";

const { personas, relaciones } = dataset();
const red = construirRed(personas, relaciones);
const por = new Map(personas.map((p) => [p.id, p]));

test("la red de demo no incluye 'Contacto online sin trato' y la persona de demo tiene al menos 3 conexiones", () => {
  const sinTrato = relaciones.filter((r) => r.tipo === SIN_TRATO).length;
  assert.equal(red.conexiones.length, relaciones.length - sinTrato);
  assert.ok(red.conexiones.every((c) => c.tipo !== SIN_TRATO && c.hace_semanas >= 2 && c.hace_semanas <= 8));
  assert.ok(red.conexiones.filter((c) => c.a === PERSONA_DEMO || c.b === PERSONA_DEMO).length >= 3);
});

test("la pareja no está en la red de la persona de demo y sale al menos 1 presentación con cita literal", () => {
  assert.ok(!red.conexiones.some((c) => [c.a, c.b].includes(PERSONA_DEMO) && [c.a, c.b].includes(red.pareja.b)));
  assert.ok(red.presentaciones.length >= 1 && red.presentaciones.length <= 2);
  for (const s of red.presentaciones) {
    assert.ok([red.pareja.a, red.pareja.b].includes(s.presenta) && [red.pareja.a, red.pareja.b].includes(s.a_quien));
    assert.ok(por.get(s.presentado)!.campos[s.cita.campo].includes(s.cita.texto));
  }
});

test("red-sembrada.json está al día con el motor", () => {
  const fichero = JSON.parse(readFileSync(RUTA_JSON, "utf8")) as RedSembrada;
  assert.deepEqual(fichero, JSON.parse(JSON.stringify(red)));
});
