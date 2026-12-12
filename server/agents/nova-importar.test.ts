// Nova y Claude son independientes: sin clave de Claude, con sesión de Nova, se importa de verdad.
// Sin sesión o sin resultado, null (el perfil inventado de cache/nova-demo.json solo sale con DEMO=1).
import { test, beforeEach } from "node:test";
import assert from "node:assert/strict";
import { mkdtempSync, writeFileSync } from "node:fs";
import { tmpdir } from "node:os";
import path from "node:path";

const tmp = mkdtempSync(path.join(tmpdir(), "kith-nova-"));
process.env.KITH_ESTADO_DIR = path.join(tmp, "estado");
process.env.KITH_CACHE_DIR = path.join(tmp, "cache");
delete process.env.ANTHROPIC_API_KEY;
delete process.env.ANTHROPIC_AUTH_TOKEN;
delete process.env.DEMO;
delete process.env.KITH_NOVA;

const conSesion = path.join(tmp, "auth.json");
writeFileSync(conSesion, JSON.stringify({ tokens: { access_token: "x", refresh_token: "y" } }));
const sinSesion = path.join(tmp, "no-existe.json");

const { importarNova, proponerPara, turnoEntrevista, _reiniciarPropuestas } = await import("./index.ts");
const { pedirCriterios, _reiniciarPedidos, _reiniciarCache } = await import("./nova.ts");
const { parsearPrevia } = await import("./previa.ts");
const { clienteClaude } = await import("./comun.ts");
const { dataset } = await import("./personas.ts");

const novaFalsa = (n: { llamadas: number }, nombre = "Marta G.") => async () => {
  n.llamadas++;
  return { perfiles: [{ profileId: "p1", nombre, cargo: "Product Manager", titular: "PM", empresa: "Glovo", ciudad: "Barcelona", anos: 8, estudios: null }] };
};

beforeEach(() => {
  delete process.env.DEMO;
  process.env.NOVA_AUTH_FILE = conSesion;
  delete process.env.KITH_NOVA_IMPORTAR_MS;
});

test("sin sesión de Nova y sin DEMO: null, nunca el perfil inventado", async () => {
  process.env.NOVA_AUTH_FILE = sinSesion;
  const n = { llamadas: 0 };
  assert.equal(await importarNova("PM en Barcelona", novaFalsa(n)), null);
  assert.equal(n.llamadas, 0);
});

test("con sesión de Nova y sin clave de Claude: importa de verdad", async () => {
  const n = { llamadas: 0 };
  const p = await importarNova("PM en Barcelona", novaFalsa(n));
  assert.equal(p?.id, "NOVA-p1");
  assert.equal(p?.rol, "Product Manager");
  assert.equal(p?.empresa, "Glovo");
  assert.equal(p?.ciudad, "Barcelona");
  assert.notEqual(p?.nombre, "Lucía Ferrer");
});

test("misma consulta: una sola búsqueda a la vez y la siguiente sale de la caché", async () => {
  const n = { llamadas: 0 };
  const [a, b] = await Promise.all([importarNova("designer en Sevilla", novaFalsa(n)), importarNova("Designer en Sevilla ", novaFalsa(n))]);
  assert.equal(n.llamadas, 1);
  assert.deepEqual(a, b);
  await importarNova("designer en sevilla", novaFalsa(n));
  assert.equal(n.llamadas, 1);
});

test("si Nova tarda más que el tope: se aborta la búsqueda y devuelve null", async () => {
  process.env.KITH_NOVA_IMPORTAR_MS = "40";
  let señal: AbortSignal | undefined;
  const lenta = (_c: string, signal: AbortSignal) => new Promise<never>((_, rej) => { señal = signal; signal.addEventListener("abort", () => rej(signal.reason)); });
  assert.equal(await importarNova("abogada en Bilbao", lenta), null);
  assert.equal(señal?.aborted, true);
});

test("si Nova falla no se guarda el fallo: el siguiente intento vuelve a buscar", async () => {
  const n = { llamadas: 0 };
  assert.equal(await importarNova("data en Madrid", async () => { throw new Error("aborted"); }), null);
  assert.ok(await importarNova("data en Madrid", novaFalsa(n)));
  assert.equal(n.llamadas, 1);
});

test("DEMO=1: nada inventado, null (y no queda ningún perfil de demo en el repo)", async () => {
  process.env.DEMO = "1";
  assert.equal(await importarNova("lo que sea", async () => { throw new Error("no debería buscar"); }), null);
  const { existsSync } = await import("node:fs");
  assert.equal(existsSync(new URL("./cache/nova-demo.json", import.meta.url)), false);
});

test("criterios de Nova para usuarios reales: se piden sin clave de Claude y no se repiten tras un fallo inmediato", async () => {
  _reiniciarPedidos(); _reiniciarCache();
  const persona = { ...dataset().personas[0], id: "U-test", campos: { ...dataset().personas[0].campos, p11_conexiones_que_buscas: "un CPO en Barcelona" } };
  let pedidos = 0;
  const falla = async () => { pedidos++; throw new Error("aborted"); };
  pedirCriterios(persona, falla);
  await new Promise((r) => setTimeout(r, 20));
  pedirCriterios(persona, falla);
  assert.equal(pedidos, 1, "tras fallar espera antes de reintentar");
  _reiniciarPedidos();
  let ok = 0;
  pedirCriterios(persona, async () => { ok++; return { roles: ["CPO"], seniority: [], ubicaciones: ["Barcelona"], sectores: [], empresas: [], claves: [], fuente: "nova" }; });
  await new Promise((r) => setTimeout(r, 20));
  pedirCriterios(persona, async () => { ok++; throw new Error("no debería pedirse"); });
  assert.equal(ok, 1);
});

test("los valores de enum de Nova no entran como criterios (CURRENT_AND_PAST salía como rol)", async () => {
  const { normalizarCriterios } = await import("./nova.ts");
  const c = normalizarCriterios({ roles: { jobTitles: [{ value: "Head of Product" }, "CURRENT_AND_PAST", "CPO"] } });
  assert.deepEqual(c.roles, ["Head of Product", "CPO"]);
});

// --- Entrevista sin IA ------------------------------------------------------------------------
test("parsearPrevia saca puesto, empresa y ciudad", () => {
  assert.deepEqual(parsearPrevia("Soy product manager en Glovo, Barcelona"), { rol: "product manager", empresa: "Glovo", ciudad: "Barcelona" });
  assert.deepEqual(parsearPrevia("Arquitecta en Madrid."), { rol: "Arquitecta", empresa: "", ciudad: "Madrid" });
  assert.deepEqual(parsearPrevia("trabajo de abogado en Cuatrecasas desde Sevilla"), { rol: "abogado", empresa: "Cuatrecasas", ciudad: "Sevilla" });
  assert.deepEqual(parsearPrevia("Diseñadora freelance"), { rol: "Diseñadora freelance", empresa: "", ciudad: "" });
});

async function entrevistar(respuestas: string[], nova: Record<string, unknown> | null) {
  const historial: { quien: "agente" | "yo"; texto: string }[] = [];
  let r = await turnoEntrevista(historial, nova);
  for (const resp of respuestas) {
    historial.push({ quien: "agente", texto: r.pregunta! }, { quien: "yo", texto: resp });
    r = await turnoEntrevista(historial, nova);
  }
  return { r, preguntas: historial.filter((t) => t.quien === "agente").map((t) => t.texto) };
}

test("usuario real sin Nova: pregunta a qué se dedica y deja puesto, empresa y ciudad", async () => {
  const { r, preguntas } = await entrevistar(["Soy product manager en Glovo, Barcelona", "un CPO que me oriente", "producto y fundraising", "que sea directo"], null);
  assert.match(preguntas[0], /a qué te dedicas/);
  assert.equal(r.terminado, true);
  assert.equal(r.perfil?.rol, "product manager");
  assert.equal(r.perfil?.empresa, "Glovo");
  assert.equal(r.perfil?.ciudad, "Barcelona");
});

test("handler pasa un objeto vacío de Nova: se trata como sin Nova y no se salta la primera pregunta", async () => {
  const { preguntas } = await entrevistar([], { nombre: "Ana", puesto: "", empresa: "", ciudad: "Madrid" });
  assert.match(preguntas[0] ?? (await turnoEntrevista([], { nombre: "Ana", puesto: "", ciudad: "Madrid" })).pregunta!, /a qué te dedicas/);
});

test("si Nova llega a media entrevista el guion no se desplaza", async () => {
  const historial: { quien: "agente" | "yo"; texto: string }[] = [];
  let r = await turnoEntrevista(historial, null);
  historial.push({ quien: "agente", texto: r.pregunta! }, { quien: "yo", texto: "Arquitecta en Sevilla" });
  const nova = { nombre: "Ana", puesto: "Arquitecta técnica", empresa: "Estudio X", ciudad: "Sevilla" };
  r = await turnoEntrevista(historial, nova); // ahora ya hay Nova, pero la primera pregunta fue la previa
  assert.match(r.pregunta!, /café con alguien/);
  historial.push({ quien: "agente", texto: r.pregunta! }, { quien: "yo", texto: "un promotor hotelero" });
  r = await turnoEntrevista(historial, nova);
  historial.push({ quien: "agente", texto: r.pregunta! }, { quien: "yo", texto: "licencias" });
  r = await turnoEntrevista(historial, nova);
  historial.push({ quien: "agente", texto: r.pregunta! }, { quien: "yo", texto: "que sea concreto" });
  r = await turnoEntrevista(historial, nova);
  assert.equal(r.terminado, true);
  assert.deepEqual(r.perfil?.busca, ["un promotor hotelero"]);
  assert.equal(r.perfil?.rol, "Arquitecta técnica");
});

// --- Claude: tope por llamada y caché ------------------------------------------------------------
test("el cliente de Claude lleva timeout y no reintenta", async () => {
  process.env.ANTHROPIC_API_KEY = "sk-ant-prueba";
  try {
    const c = await clienteClaude();
    assert.equal(c.timeout, 15_000);
    assert.equal(c.maxRetries, 0);
  } finally {
    delete process.env.ANTHROPIC_API_KEY;
  }
});

test("proponerPara con Claude: la segunda vez sale de la caché y no vuelve a llamar", async () => {
  _reiniciarPropuestas();
  let llamadas = 0;
  const cliente = { messages: { parse: async () => { llamadas++; throw new Error("simulado: timeout"); } } } as never;
  const a = await proponerPara("R007", { usarClaude: true, cliente, cuantas: 2 });
  const tras1 = llamadas;
  assert.ok(tras1 > 0, "la primera vez intenta Claude");
  assert.ok(a.length > 0, "si Claude falla cae a la plantilla, no se queda sin propuestas");
  const b = await proponerPara("R007", { usarClaude: true, cliente, cuantas: 2 });
  assert.equal(llamadas, tras1, "sin llamadas nuevas");
  assert.deepEqual(b, a);
});

// --- Pool de Nova ---------------------------------------------------------------------------------
const fila = (profileId: string, extra = {}) => ({ profileId, nombre: "Esteban U.", cargo: "Chief Product Officer", titular: "CPO at Wallapop | Scout24", empresa: "Wallapop", ciudad: "Barcelona, Catalonia, Spain", anos: 21, estudios: "Economics, IESE", carrera: "Economics", encaje: 85, url: "https://nova/x", ...extra });

test("perfilDeCandidato: antes del revelado solo rol neutro, nivel, ciudad y frases; nada de empresa ni nombre", async () => {
  const { perfilDeCandidato, rolNeutro } = await import("./nova-pool.ts");
  assert.equal(rolNeutro("Chief Product Officer at Wallapop"), "Chief Product Officer");
  assert.equal(rolNeutro("CPO @ Trialing | AI"), "CPO");
  const p = perfilDeCandidato({ profileId: "abc", nombre: "Esteban U.", cargo: "Chief Product Officer", empresa: "Wallapop", ciudad: "Barcelona, Catalonia, Spain", anos: 21, carrera: "Economics", encaje: 85, url: "https://nova/x" });
  assert.equal(p.id, "NV-abc");
  assert.equal(p.ciudad, "Barcelona");
  assert.equal(p.nivel, "Director/a");
  const visible = JSON.stringify({ puesto: p.puesto, ciudad: p.ciudad, nivel: p.nivel, sector: p.sector, ofrece: p.ofrece, busca: p.busca });
  for (const prohibido of ["Esteban", "Wallapop", "nova/x", "IESE"]) assert.ok(!visible.includes(prohibido), `se cuela ${prohibido}`);
});

test("candidatosNova: sin sesión, vacío; con sesión busca una vez y guarda en el pool", async () => {
  const { candidatosNova, poolNova } = await import("./nova-pool.ts");
  process.env.NOVA_AUTH_FILE = sinSesion;
  assert.deepEqual(await candidatosNova("producto en fintech", async () => { throw new Error("no"); }), []);
  assert.deepEqual(poolNova(), [], "sin sesión el pool es solo el dataset");
  process.env.NOVA_AUTH_FILE = conSesion;
  let llamadas = 0;
  const buscar = async () => { llamadas++; return { perfiles: [fila("p1"), fila("p2", { cargo: "Head of Product" })] }; };
  const a = await candidatosNova("Producto en fintech", buscar);
  const b = await candidatosNova("producto   en FINTECH", buscar);
  assert.equal(llamadas, 1);
  assert.equal(a.length, 2);
  assert.deepEqual(b, a);
  assert.equal(poolNova().length, 2);
});

test("una persona de Nova entra en las propuestas de quien busca lo que ella es, y solo con datos neutros", async () => {
  const { configurarFuente } = await import("./index.ts");
  const { perfilDeCandidato, guardarEnPool } = await import("./nova-pool.ts");
  const cand = { profileId: "zz1", nombre: "Esteban U.", cargo: "Chief Product Officer", empresa: "Wallapop", ciudad: "Madrid, Spain", anos: 21, carrera: "Economics", encaje: 90 };
  guardarEnPool("x", [cand]);
  const nv = perfilDeCandidato(cand);
  const { desdePerfilTexto } = await import("./personas.ts");
  const nova = { ...desdePerfilTexto({ id: nv.id, nombre: nv.nombre, rol: nv.puesto, nivel: nv.nivel, ciudad: nv.ciudad, busca: [], ofrece: nv.ofrece, empresa: nv.empresa }) };
  const { dataset } = await import("./personas.ts");
  configurarFuente({ personas: () => [...dataset().personas, nova], relaciones: dataset().relaciones });
  _reiniciarPropuestas();
  const yo = { id: "U-prod", nombre: "Ana", rol: "Consultora", nivel: "Intermedio", ciudad: "Madrid", busca: ["Pasar de consultoría a producto: un chief product officer que me cuente cómo lo hizo"], ofrece: ["Estrategia y análisis de mercado"], regla: "que sea concreto" };
  const props = await proponerPara("U-prod", { extra: [yo], usarClaude: false, cuantas: 5 });
  const conNova = props.find((p) => p.b === nv.id);
  assert.ok(conNova, `Nova no entra: ${props.map((p) => p.b).join(", ")}`);
  const texto = `${conNova.porque_para_a} ${conNova.porque_para_b} ${conNova.pregunta} ${conNova.citas.map((c) => c.texto).join(" ")}`;
  for (const prohibido of ["Esteban", "Wallapop"]) assert.ok(!texto.includes(prohibido), `se cuela ${prohibido}: ${texto}`);
  assert.equal(conNova.verificada, true);
});
