// "Antes del café": tres temas, anónimos, sin preguntas de relleno; la caché versionada también.
import { test } from "node:test";
import assert from "node:assert/strict";
import { existsSync, mkdtempSync, readFileSync, writeFileSync } from "node:fs";
import { tmpdir } from "node:os";
import path from "node:path";
import { fileURLToPath } from "node:url";
import { dataset, type Persona } from "./personas.ts";
import { identificables, esAnonimo } from "./anonimato.ts";
import { charlaSegura, claveCharla, GENERICAS, olvidarCache, plantillaCharla, prepararCharla, textosDe, type Charla } from "./charla.ts";

process.env.DEMO = "1";
const CACHE_VERSIONADA = path.join(path.dirname(fileURLToPath(import.meta.url)), "cache", "charlas.json");
const por = new Map(dataset().personas.map((p) => [p.id, p]));
const kit = (id: string) => por.get(id)!;
const PARES: [string, string][] = [["R031", "R038"], ["R038", "R031"], ["R007", "R008"], ["R007", "R013"], ["R013", "R007"], ["R031", "R037"]];

function comprobar(c: Charla, yo: Persona, otro: Persona) {
  assert.equal(c.temas.length, 3, "tres temas");
  const prohibidos = identificables(otro, yo);
  for (const t of textosDe(c)) {
    assert.ok(t.trim().length > 0, "sin textos vacíos");
    assert.ok(esAnonimo(t, prohibidos), `delata: ${t}`);
    assert.ok(!GENERICAS.test(t), `pregunta de relleno: ${t}`);
  }
  for (const t of c.temas) for (const x of [t.titulo, t.pregunta, t.por_que]) assert.ok(x.length <= 120, `largo: ${x}`);
}

test("DEMO=1: prepararCharla devuelve 3 temas anónimos y sin genéricas", async () => {
  for (const [a, b] of PARES) {
    const c = await prepararCharla(kit(a), kit(b));
    comprobar(c, kit(a), kit(b));
    assert.ok(c.tu_aporte.length > 0 && c.llevate.length > 0);
    // Ni nombre ni empresa del otro, aunque sean palabras sueltas.
    const otro = kit(b);
    for (const t of textosDe(c)) {
      assert.ok(!t.includes(otro.nombre.split(" ")[0]), `nombre en: ${t}`);
      if (otro.empresaActual?.empresa) assert.ok(!t.includes(otro.empresaActual.empresa), `empresa en: ${t}`);
    }
  }
});

test("la plantilla cita las palabras del otro, no las de quien lee", () => {
  const c = plantillaCharla(kit("R031"), kit("R038"));
  assert.match(c.temas[0].pregunta, /fondo sin el típico currículum/);
  assert.equal(c.origen, "plantilla");
});

test("un perfil vacío o que delata sigue dando 3 temas", () => {
  const vacio: Persona = { ...kit("R038"), campos: { ...kit("R038").campos, p09_reto_profesional: "", p11_conexiones_que_buscas: "", p22_tema_mentoria: "" } };
  comprobar(plantillaCharla(kit("R031"), vacio), kit("R031"), vacio);
  const delata: Persona = { ...kit("R038"), campos: { ...kit("R038").campos, p09_reto_profesional: `Que ${kit("R038").nombre} deje de estar solo en esto. Escríbeme a ruben@correo.es` } };
  comprobar(plantillaCharla(kit("R031"), delata), kit("R031"), delata);
});

test("charlaSegura cambia lo que delata o es genérico por la plantilla", () => {
  const yo = kit("R031"), otro = kit("R038");
  const p = plantillaCharla(yo, otro);
  const mala: Charla = {
    temas: [
      { titulo: "Su nombre", pregunta: `Pregúntale a ${otro.nombre} por su fondo`, por_que: "Porque sí." },
      { titulo: "Charla", pregunta: "¿A qué te dedicas?", por_que: "Para romper el hielo." },
      { titulo: "Su reto", pregunta: "Pregúntale por «entrar en un fondo sin el típico currículum»", por_que: "Es su reto." },
    ],
    tu_aporte: "Puedes ayudarle a preparar entrevistas.", llevate: "Una idea concreta", origen: "claude",
  };
  const s = charlaSegura(mala, p, identificables(otro, yo));
  assert.deepEqual(s.temas[0], p.temas[0]);
  assert.deepEqual(s.temas[1], p.temas[1]);
  assert.equal(s.temas[2].pregunta, mala.temas[2].pregunta);
  assert.equal(s.origen, "claude");
  comprobar(s, yo, otro);
});

test("con Claude: herramienta forzada, y si Claude delata va la plantilla", async () => {
  process.env.KITH_ESTADO_DIR = mkdtempSync(path.join(tmpdir(), "kith-charla-"));
  process.env.KITH_CACHE_DIR = mkdtempSync(path.join(tmpdir(), "kith-charla-cache-"));
  olvidarCache();
  const yo = kit("R031"), otro = kit("R038");
  let pedido: any = null;
  const responde = (input: unknown) => ({
    messages: { create: async (req: unknown) => { pedido = req; return { stop_reason: "tool_use", usage: { input_tokens: 10, output_tokens: 10 }, content: [{ type: "tool_use", name: "dar_charla", input }] }; } },
  }) as any;
  const buena = {
    temas: [
      { titulo: "Entrar sin etiqueta", pregunta: "Pregúntale cómo intenta entrar en un fondo sin el típico currículum de banca.", por_que: "Es su reto de ahora." },
      { titulo: "El caso de inversión", pregunta: "Ofrécele repasar juntos su caso de inversión para las entrevistas.", por_que: "Lo pide con estas palabras." },
      { titulo: "Del plano al fondo", pregunta: "Pregúntale qué le enseñó pasar de arquitectura a inversión inmobiliaria.", por_que: "Es de lo que se ofrece a hablar." },
    ],
    tu_aporte: "Sabes preparar entrevistas: justo lo que busca para su caso de inversión.", llevate: "Una forma nueva de contar tu perfil.",
  };
  const c = await prepararCharla(yo, otro, { usarClaude: true, guardar: true, cliente: responde(buena) });
  assert.equal(c.origen, "claude");
  assert.equal(pedido.tool_choice.name, "dar_charla");
  assert.ok(!pedido.messages[0].content.includes(otro.nombre), "a Claude no le llega el nombre");
  assert.ok(!pedido.messages[0].content.includes(otro.empresaActual?.empresa ?? "@@"), "ni la empresa");
  // Guardada en la caché: la segunda vez no llama.
  pedido = null;
  const otra = await prepararCharla(yo, otro, { usarClaude: true, cliente: responde(buena) });
  assert.equal(pedido, null);
  assert.equal(otra.origen, "claude");

  olvidarCache();
  writeFileSync(path.join(process.env.KITH_CACHE_DIR, "charlas.json"), "{}");
  const conNombre = { ...buena, temas: [{ ...buena.temas[0], pregunta: `Pregúntale a ${otro.nombre} por su fondo sin el típico currículum` }, buena.temas[1], buena.temas[2]] };
  const c2 = await prepararCharla(yo, otro, { usarClaude: true, guardar: false, cliente: responde(conNombre) });
  assert.equal(c2.origen, "plantilla");
  comprobar(c2, yo, otro);
  delete process.env.KITH_CACHE_DIR;
  olvidarCache();
});

test("cache/charlas.json: todo lo guardado pasa el mismo filtro", () => {
  if (!existsSync(CACHE_VERSIONADA)) return;
  const tabla = JSON.parse(readFileSync(CACHE_VERSIONADA, "utf8")) as Record<string, Charla>;
  for (const [clave, c] of Object.entries(tabla)) {
    const [a, b] = clave.split("|");
    const yo = por.get(a), otro = por.get(b);
    assert.ok(yo && otro, `${clave}: personas del kit`);
    assert.equal(clave, claveCharla(yo!, otro!), `${clave}: hash al día con el kit`);
    comprobar(c, yo!, otro!);
  }
});

test("plantilla: no repite la misma cita en dos temas ni empieza una cita con nexo", () => {
  // Como un usuario real: reto y busca son el mismo texto, y lo que ofrece empieza por "experiencia en".
  const real = (id: string, busca: string, ofrece: string): Persona => ({
    ...kit("R007"), id, campos: { ...kit("R007").campos, p09_reto_profesional: busca, p11_conexiones_que_buscas: busca, p22_puede_ayudar: ofrece, p22_tema_mentoria: ofrece },
  });
  const yo = real("u1", "un cofundador técnico en fintech", "experiencia en producto y diseño");
  const otro = real("u2", "mi primer cliente en clínicas privadas", "experiencia en ventas y primeros clientes");
  const c = plantillaCharla(yo, otro);
  const citas = c.temas.map((t) => t.pregunta.match(/«(.+)»/)?.[1]).filter(Boolean);
  assert.equal(new Set(citas).size, citas.length, `cita repetida: ${citas.join(" | ")}`);
  assert.ok(!/«experiencia en/i.test(c.tu_aporte), c.tu_aporte);
  for (const a of dataset().personas.slice(0, 40)) for (const b of dataset().personas.slice(0, 40)) {
    if (a === b) continue;
    for (const t of plantillaCharla(a, b).temas) assert.ok(!/«(y|e|o|u|pero)\s/iu.test(t.pregunta), t.pregunta);
  }
});
