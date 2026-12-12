import { test } from "node:test";
import assert from "node:assert/strict";
import { desdePerfilTexto, type Persona } from "./personas.ts";
import { sugerirPresentaciones } from "./presentaciones.ts";
import { readFileSync } from "node:fs";
import { dataset } from "./personas.ts";
import { identificables, esAnonimo } from "./match.ts";
import { RUTA_JSON, type RedSembrada } from "./trio-demo.ts";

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

// --- Revisión PR #71 ---
test("la cita sale de lo que la persona declara para ayudar, nunca de su puesto ni su trayectoria", () => {
  const soloPuesto = { ...dani, campos: { ...dani.campos, p22_puede_ayudar: "", p22_tema_mentoria: "", rol_actual: "Diseño de producto y sistemas de diseño para startups" } };
  const s = sugerirPresentaciones({ ...base, personas: [ana, bruno, carla, soloPuesto, eva, fran], redDe: (id) => ({ A: ["D"], B: [] } as Record<string, string[]>)[id] ?? [] });
  assert.deepEqual(s, []);
  for (const x of sugerirPresentaciones(base)) assert.ok(x.cita.campo === "p22_puede_ayudar" || x.cita.campo === "p22_tema_mentoria", x.cita.campo);
});

test("el porqué de la red sembrada no lleva nombre ni empresa del presentado ni cita su puesto", () => {
  const { personas } = dataset();
  const red = JSON.parse(readFileSync(RUTA_JSON, "utf8")) as RedSembrada;
  const por = new Map(personas.map((p) => [p.id, p]));
  assert.ok(red.presentaciones.length > 0);
  for (const s of red.presentaciones) {
    assert.ok(esAnonimo(s.porque, identificables(por.get(s.presentado)!)), s.porque);
    assert.ok(s.cita.campo.startsWith("p22_"), s.cita.campo);
  }
});

test("no sugiere a alguien que no comparte comunidad con quien recibe", () => {
  const con = (p: Persona, c: string[]) => ({ ...p, comunidades: c });
  const a = con(ana, ["nova", "ccm"]), b = con(bruno, ["ccm"]);
  const s = sugerirPresentaciones({ a, b, personas: [a, b, con(carla, ["nova"]), con(dani, ["ccm"]), eva, fran], redDe: base.redDe, umbral: 0.5 });
  assert.ok(s.some((x) => x.a_quien === "B" && x.presentado === "D"));
  assert.ok(!s.some((x) => x.a_quien === "B" && x.presentado === "C")); // C es solo de nova y B solo de ccm
});

test("nunca sugiere a a ni a b aunque b esté en la red de a y encaje consigo mismo", () => {
  const yo = P("B", "Bruno", ["inversores en startups de logística"], ["inversores en startups de logística"]);
  const s = sugerirPresentaciones({ ...base, b: yo, personas: [ana, yo, carla, dani, eva, fran], redDe: (id) => ({ A: ["B", "D"], B: ["A", "C"] } as Record<string, string[]>)[id] ?? [] });
  assert.ok(s.length > 0);
  for (const x of s) assert.ok(x.presentado !== "A" && x.presentado !== "B", `${x.presenta}>${x.a_quien}:${x.presentado}`);
});

test("una sola raíz en común no basta, aunque el umbral sea 0", () => {
  const x = P("X", "Xavi", [], ["Logística"]);
  const y = P("Y", "Yago", ["logística y finanzas"], []);
  const s = sugerirPresentaciones({ a: ana, b: y, personas: [ana, y, x, eva, fran, carla], redDe: (id) => ({ A: ["X"] } as Record<string, string[]>)[id] ?? [], umbral: 0 });
  assert.deepEqual(s, []);
});

test("con la red de demo sembrada, un encuentro sin encaje devuelve 0", () => {
  const { personas } = dataset();
  const red = JSON.parse(readFileSync(RUTA_JSON, "utf8")) as RedSembrada;
  const redDe = (id: string) => red.conexiones.flatMap((c) => (c.a === id ? [c.b] : c.b === id ? [c.a] : []));
  const demo = personas.find((p) => p.id === red.persona_demo)!;
  const sin = personas.filter((x) => x.id !== demo.id && sugerirPresentaciones({ a: demo, b: x, personas, redDe }).length === 0);
  assert.ok(sin.length > 0);
});
