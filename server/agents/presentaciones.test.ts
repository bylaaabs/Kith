import { test } from "node:test";
import assert from "node:assert/strict";
import { desdePerfilTexto, type Persona } from "./personas.ts";
import { sugerirPresentaciones } from "./presentaciones.ts";

const P = (id: string, nombre: string, busca: string[], ofrece: string[], rol = "Consultor"): Persona =>
  ({ ...desdePerfilTexto({ id, nombre, rol, nivel: "Senior", ciudad: "Madrid", busca, ofrece }) });

const ana = P("A", "Ana", ["inversores para una startup de logística"], ["diseño de producto"]);
const bruno = P("B", "Bruno", ["diseñadores de producto para mi startup"], ["inversores en startups de logística"]);
const carla = P("C", "Carla", [], ["Invierto en startups de logística en fase semilla"], "Inversora");
const dani = P("D", "Dani", [], ["Diseño de producto y sistemas de diseño para startups"], "Diseñador");
const eva = P("E", "Eva", [], ["Cocina vegana y fermentos"], "Chef");
const fran = P("F", "Fran", [], ["Invierto en startups de logística"], "Inversor");

const todas = [ana, bruno, carla, dani, eva, fran];
const redes: Record<string, string[]> = { A: ["D", "E"], B: ["C", "E"], C: ["B"], D: ["A"], E: [], F: [] };
const base = { a: ana, b: bruno, personas: todas, redDe: (id: string) => redes[id] ?? [], umbral: 0.5 }; // corpus de 6: los pesos son bajos

test("(1) devuelve como máximo 2", () => {
  const redesMuchas = { ...redes, A: ["D", "E"], B: ["C", "F", "E"] };
  const s = sugerirPresentaciones({ ...base, redDe: (id) => redesMuchas[id] ?? [] });
  assert.equal(s.length, 2); // 3 candidatas buenas, tope 2
});

test("(2) si nadie supera el umbral devuelve []", () => {
  const s = sugerirPresentaciones({ ...base, redDe: (id) => ({ A: ["E"], B: ["E"] } as Record<string, string[]>)[id] ?? [] });
  assert.deepEqual(s, []);
});

test("(3) nunca sugiere a quien ya está en la red del otro, a a, a b ni a un bloqueado", () => {
  const compartida = { ...redes, A: ["C", "D", "B"], B: ["D", "A", "C"] };
  const s = sugerirPresentaciones({ ...base, redDe: (id) => compartida[id] ?? [] });
  assert.deepEqual(s, []); // C y D están en las dos redes, A y B son ellos mismos
  const bloq = sugerirPresentaciones({ ...base, bloqueados: ["C", "D"] });
  assert.deepEqual(bloq, []);
});

test("(4) cada cita aparece literal en el campo citado del presentado", () => {
  const s = sugerirPresentaciones(base);
  assert.ok(s.length > 0);
  for (const x of s) {
    const presentado = todas.find((p) => p.id === x.presentado)!;
    assert.ok(presentado.campos[x.cita.campo].includes(x.cita.texto), `${x.cita.campo}: ${x.cita.texto}`);
    assert.ok(x.porque.includes(x.cita.texto));
  }
});

test("el umbral por defecto descarta el encaje flojo del ejemplo", () => {
  assert.deepEqual(sugerirPresentaciones({ a: ana, b: bruno, personas: todas, redDe: base.redDe }), []);
});

test("(5) busca en los dos sentidos", () => {
  const s = sugerirPresentaciones(base);
  const ids = s.map((x) => `${x.presenta}>${x.a_quien}:${x.presentado}`).sort();
  assert.deepEqual(ids, ["A>B:D", "B>A:C"]);
});
