import { test } from "node:test";
import assert from "node:assert/strict";
import { cargarDataset } from "./personas.ts";
import { verificar } from "./match.ts";

const { personas } = cargarDataset();
const porId = new Map(personas.map((p) => [p.id, p]));
const r007 = porId.get("R007")!;
const r008 = porId.get("R008")!;
const trozo = (s: string) => s.split(" ").slice(0, 8).join(" ");

const base = { persona_id: "R008", porque: "x", primera_pregunta: "x", como_respeta_su_regla: "x" };

test("acepta citas literales de las dos fichas", () => {
  const [m] = verificar([{ ...base, citas: [
    { persona_id: "R007", campo: "p11_conexiones_que_buscas", texto: trozo(r007.campos.p11_conexiones_que_buscas) },
    { persona_id: "R008", campo: "trayectoria", texto: `  ${trozo(r008.campos.trayectoria).toUpperCase()}.` },
  ] }], porId, new Set(["R008"]));
  assert.equal(m.verificada, true);
});

test("rechaza una cita inventada", () => {
  const [m] = verificar([{ ...base, citas: [
    { persona_id: "R008", campo: "trayectoria", texto: trozo(r008.campos.trayectoria) },
    { persona_id: "R007", campo: "p11_conexiones_que_buscas", texto: "quiero conocer a astronautas de la NASA" },
  ] }], porId, new Set(["R008"]));
  assert.equal(m.verificada, false);
  assert.equal(m.citas[1].valida, false);
});

test("rechaza una cita real puesta en el campo equivocado", () => {
  const [m] = verificar([{ ...base, citas: [
    { persona_id: "R008", campo: "p25_que_te_hace_contestar", texto: trozo(r008.campos.trayectoria) },
  ] }], porId, new Set(["R008"]));
  assert.equal(m.verificada, false);
});

test("descarta candidatos que no estaban en la preselección", () => {
  assert.equal(verificar([{ ...base, persona_id: "R150", citas: [] }], porId, new Set(["R008"])).length, 0);
});
