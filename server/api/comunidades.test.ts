import { test } from "node:test";
import assert from "node:assert/strict";
import { abrirDB } from "./db.ts";
import { dataset } from "./kit.ts";
import { comunidadesDe, compartenComunidad, nombreComunidad, comunidadEnComun, COMUNIDADES } from "./comunidades.ts";

test("el kit entero está en nova y los 40 del evento también en claude-community-madrid", () => {
  const db = abrirDB(":memory:");
  const ids = dataset.personas.map((p) => p.id);
  for (const id of ids) assert.ok(comunidadesDe(db, id).includes("nova"), id);
  for (const id of ids.slice(0, 40)) assert.deepEqual(comunidadesDe(db, id), ["nova", "claude-community-madrid"], id);
  for (const id of ids.slice(40)) assert.deepEqual(comunidadesDe(db, id), ["nova"], id);
});

test("compartenComunidad distingue a quien solo está en otra comunidad", () => {
  const db = abrirDB(":memory:");
  db.prepare("INSERT INTO usuarios (id, nombre, comunidades) VALUES ('U1', 'Solo CCM', ?)").run(JSON.stringify(["claude-community-madrid"]));
  const soloNova = dataset.personas[100].id; // fuera de los 40 del evento
  const delEvento = dataset.personas[0].id;
  assert.equal(compartenComunidad(db, "U1", soloNova), false);
  assert.equal(compartenComunidad(db, "U1", delEvento), true);
  assert.equal(compartenComunidad(db, "U1", "NO-EXISTE"), false);
});

test("nombres visibles y primera comunidad en común (Claude Community Madrid antes que Nova)", () => {
  const db = abrirDB(":memory:");
  assert.equal(nombreComunidad("nova"), "Nova");
  assert.equal(nombreComunidad("claude-community-madrid"), "Claude Community Madrid");
  assert.ok("nova" in COMUNIDADES);
  assert.equal(comunidadEnComun(db, dataset.personas[0].id, dataset.personas[1].id), "Claude Community Madrid");
  assert.equal(comunidadEnComun(db, dataset.personas[100].id, dataset.personas[101].id), "Nova");
  assert.equal(comunidadEnComun(db, dataset.personas[0].id, dataset.personas[100].id), "Nova");
});
