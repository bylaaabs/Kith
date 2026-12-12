import { test } from "node:test";
import assert from "node:assert/strict";
import { normalizarCriterios, encajeNova, criteriosReglas, tablaCriterios, type CriteriosNova } from "./nova.ts";
import { dataset, type Persona } from "./personas.ts";
import { etiquetasRapidas } from "./etiquetas.ts";
import { crearComunidad, valor, CONFIG } from "./puntuacion.ts";

const persona = (id: string) => dataset().personas.find((p) => p.id === id)!;
const vacio: CriteriosNova = { roles: [], seniority: [], ubicaciones: [], sectores: [], empresas: [], claves: [], fuente: "nova" };

test("normaliza la forma de agent_search_criteria", () => {
  const c = normalizarCriterios({
    general: { searchName: "Arquitectos hoteleros", locations: [{ value: "Madrid, Spain" }], seniority: ["Senior"] },
    roles: { jobTitles: [{ value: "Architect" }, "Project Manager"] },
    companies: { industries: ["Hospitality"], include: [{ name: "Meliá" }] },
    languages: { values: ["Spanish"] },
  }, 42);
  assert.deepEqual(c.roles, ["Architect", "Project Manager"]);
  assert.deepEqual(c.ubicaciones, ["Madrid, Spain"]);
  assert.deepEqual(c.seniority, ["Senior"]);
  assert.ok(c.sectores.includes("Hospitality"));
  assert.ok(c.empresas.includes("Meliá"));
  assert.ok(!JSON.stringify(c).includes("Arquitectos hoteleros"), "searchName no es un criterio");
  assert.equal(c.searchId, 42);
});

test("encaje: rol y ciudad cuentan, sin criterios no cuenta", () => {
  const B: Persona = persona("R001"); // arquitecta
  const si = encajeNova({ ...vacio, roles: ["Arquitecto"], ubicaciones: [B.ciudad] }, B);
  const no = encajeNova({ ...vacio, roles: ["Abogado laboralista"], ubicaciones: ["Tokio"] }, B);
  assert.ok(si.e > 0.9, `encaje alto: ${si.e}`);
  assert.ok(no.e < 0.2, `encaje bajo: ${no.e}`);
  assert.equal(encajeNova(vacio, B).dimensiones, 0);
});

test("reglas sacan criterios de P11 sin Nova", () => {
  const c = criteriosReglas(persona("R004")); // gran tecnológica en Madrid o Barcelona, entrevistador
  assert.equal(c.fuente, "reglas");
  assert.ok(c.ubicaciones.includes("Madrid") && c.ubicaciones.includes("Barcelona"));
  assert.ok(c.roles.includes("entrevistador"));
});

test("Nova mueve la puntuación: quien encaja con sus criterios sube", () => {
  const ps = dataset().personas;
  const com = crearComunidad(ps.map((p) => ({ persona: p, et: etiquetasRapidas(p) })), []);
  const A = com.perfiles.get("R004")!;
  const B = com.perfiles.get("R001")!; // arquitecta
  // Criterios propios en memoria (sin guardarCriterios, que escribiría en la caché versionada):
  // los reales de R004 en cache/nova-criterios.json están vacíos, así que el test no puede depender de ellos.
  const tabla = tablaCriterios();
  const antes = tabla["R004"];
  tabla["R004"] = { ...vacio, roles: ["Arquitecto"], ubicaciones: [B.persona.ciudad] };
  try {
    const conNova = valor(A, B, com);
    const sinNova = valor(A, B, com, { ...CONFIG, pesoNova: 0 });
    assert.ok(conNova.nova && conNova.nova.dimensiones > 0, "valor lleva el encaje de Nova");
    assert.ok(conNova.s > sinNova.s, `con Nova sube: ${conNova.s} > ${sinNova.s}`);
  } finally {
    if (antes) tabla["R004"] = antes; else delete tabla["R004"];
  }
});
