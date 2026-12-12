import { test } from "node:test";
import assert from "node:assert/strict";
import { aplicar, esAfirmacion, nucleo, repasoGuion } from "./repaso.ts";

const actual = ["Cofundador técnico para mi startup", "Inversores ángel en salud"];

test("repaso: una afirmación deja lo que buscas como estaba", () => {
  for (const t of ["Sí, sigue valiendo", "sí", "Todo igual", "Nada ha cambiado", "vale, lo mismo", "Sigo buscando lo mismo"]) {
    assert.ok(esAfirmacion(t), t);
    assert.deepEqual(repasoGuion(t, actual), { accion: "sigue", busca: actual }, t);
  }
  assert.equal(esAfirmacion("Ya no"), false);
});

test("repaso: los fragmentos sin contenido no se guardan", () => {
  assert.equal(repasoGuion("mira", actual), null);
  assert.equal(repasoGuion("eh", actual), null);
});

test("repaso: algo nuevo se añade el primero, sin muletillas ni duplicados", () => {
  const r = repasoGuion("Pues ahora busco alguien de ventas a hospitales", actual)!;
  assert.equal(r.accion, "anade");
  assert.deepEqual(r.busca, ["Alguien de ventas a hospitales", ...actual]);
  assert.equal(nucleo("Necesito conocer a una diseñadora de producto"), "Una diseñadora de producto");
  assert.equal(repasoGuion("cofundador técnico para mi startup", actual)!.accion, "sigue");
});

test("repaso: «ya no…» sustituye lo que buscabas", () => {
  const r = repasoGuion("Ya no busco inversores, ahora busco cofundador técnico", actual)!;
  assert.equal(r.accion, "sustituye");
  assert.deepEqual(r.busca, ["Cofundador técnico"]);
});

test("repaso: nunca más de 3", () => {
  const r = aplicar("anade", ["Primera cosa nueva aquí", "Segunda cosa nueva aquí"], actual);
  assert.equal(r.busca.length, 3);
});

test("repaso: las muletillas solo se quitan como palabras enteras", () => {
  assert.equal(nucleo("Sistemas de pago para marketplaces"), "Sistemas de pago para marketplaces");
  assert.equal(nucleo("Yoga para equipos remotos"), "Yoga para equipos remotos");
  assert.equal(nucleo("Mirando socios en Valencia"), "Mirando socios en Valencia");
});

test("repaso: «también» y «además» delante no se quedan en lo que buscas", () => {
  assert.equal(nucleo("Bueno, ahora también me interesa conocer a alguien de regulación sanitaria"), "Alguien de regulación sanitaria");
  assert.equal(nucleo("Además busco mentores de producto"), "Mentores de producto");
});
