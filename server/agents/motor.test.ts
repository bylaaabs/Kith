import { test } from "node:test";
import assert from "node:assert/strict";
import { dataset, desdePerfilTexto, type Persona } from "./personas.ts";
import { etiquetarReglas, etiquetasRapidas, type Etiquetas } from "./etiquetas.ts";
import { crearComunidad, mutuo, valor, todosLosPares, armonica, CONFIG, type Perfil } from "./puntuacion.ts";
import { repartir } from "./reparto.ts";
import { verificarPar, propuestaPlantilla } from "./match.ts";
import { proponerPara, proponerSemana, turnoEntrevista, configurarFuente } from "./index.ts";

process.env.DEMO = "1";
const { personas, relaciones } = dataset();
const porId = new Map(personas.map((p) => [p.id, p]));
const perfiles = personas.map((p) => ({ persona: p, et: etiquetasRapidas(p) }));
const com = crearComunidad(perfiles, relaciones);
const P = (id: string) => com.perfiles.get(id)!;
const trozo = (s: string) => s.split(" ").slice(0, 8).join(" ");

// Perfiles sintéticos para controlar la puntuación.
function sintetico(id: string, et: Partial<Etiquetas>, extra: Partial<Persona> = {}): Perfil {
  const persona = { ...desdePerfilTexto({ id, rol: "Rol", nivel: "Senior", ciudad: "Madrid", busca: [], ofrece: [] }), ...extra };
  return { persona, et: { id, hash: "", fuente: "reglas", busca: [], ofrece: [], ...et } };
}

// --- Puntuación ------------------------------------------------------------------------------
test("la puntuación mira los dos sentidos y usa la media armónica", () => {
  const A = sintetico("X1", { busca: [{ etiqueta: "inversion", prioridad: 3 }], ofrece: [{ etiqueta: "mirada_fresca", prioridad: 3 }] });
  const B = sintetico("X2", { busca: [{ etiqueta: "mirada_fresca", prioridad: 3 }], ofrece: [{ etiqueta: "inversion", prioridad: 3 }] });
  const c = crearComunidad([A, B], []);
  const p = mutuo(A, B, c)!;
  assert.ok(p.sa > 0.75 && p.sb > 0.75, `${p.sa} ${p.sb}`); // 0,8: penalización por ofrecer una sola cosa
  assert.equal(p.h, Math.round(armonica(p.sa, p.sb) * 1000) / 1000);
  assert.equal(p.pasa, true);
});

test("un emparejamiento de un solo sentido no pasa el mínimo τ", () => {
  const A = sintetico("X1", { busca: [{ etiqueta: "inversion", prioridad: 3 }], ofrece: [{ etiqueta: "dom_salud", prioridad: 3 }] });
  const B = sintetico("X2", { busca: [{ etiqueta: "talento", prioridad: 3 }], ofrece: [{ etiqueta: "inversion", prioridad: 3 }] });
  const p = mutuo(A, B, crearComunidad([A, B], []))!;
  assert.ok(p.sa > CONFIG.tau);
  assert.equal(p.sb, 0);
  assert.equal(p.pasa, false);
});

test("los que ya se conocen no se proponen y un amigo de confianza en común suma", () => {
  const r = relaciones[0];
  assert.equal(mutuo(P(r.a), P(r.b), com), null);
  const A = sintetico("X1", { busca: [{ etiqueta: "mentoria", prioridad: 2 }], ofrece: [{ etiqueta: "mentoria", prioridad: 2 }] });
  const B = sintetico("X2", { busca: [{ etiqueta: "mentoria", prioridad: 2 }], ofrece: [{ etiqueta: "mentoria", prioridad: 2 }] });
  const sinAval = valor(A, B, crearComunidad([A, B], [])).s;
  const conAval = valor(A, B, crearComunidad([A, B], [
    { a: "X1", b: "X9", tipo: "", cercania: "", confianza: "Sí" }, { a: "X2", b: "X9", tipo: "", cercania: "", confianza: "Sí" },
  ])).s;
  assert.ok(conAval > sinAval);
});

test("dos juniors que ofrecen poco pueden emparejarse (pares y ciudad)", () => {
  const j = (id: string) => sintetico(id, {}, { seniority: "Junior", campos: { ...desdePerfilTexto({ id, rol: "Dev junior", nivel: "Junior", ciudad: "Sevilla", busca: [], ofrece: [] }).campos, p10_objetivos: "Conocer gente en mi ciudad; Cambiar de trabajo" } , ciudad: "Sevilla" });
  const [a, b] = [j("J1"), j("J2")].map((x) => ({ ...x, et: etiquetarReglas(x.persona) }));
  const p = mutuo(a, b, crearComunidad([a, b], []))!;
  assert.equal(p.pasa, true, `sa=${p.sa} sb=${p.sb}`);
});

// --- Reparto -----------------------------------------------------------------------------------
const ids = personas.map((p) => p.id);
const pares = todosLosPares(com);
const rep = repartir(pares, ids);

test("nadie recibe más de 3 propuestas y los más demandados, menos", () => {
  for (const [id, l] of rep.porPersona) assert.ok(l.length <= (rep.capacidad.get(id) ?? 3) && l.length <= 3, `${id}: ${l.length}`);
});

test("el reparto respeta el umbral en los dos lados y no repite parejas", () => {
  const vistos = new Set<string>();
  for (const l of rep.porPersona.values()) for (const p of l) {
    assert.ok(Math.min(p.sa, p.sb) >= CONFIG.tau);
    vistos.add(`${p.a}|${p.b}`);
  }
  const total = [...rep.porPersona.values()].reduce((s, l) => s + l.length, 0);
  assert.equal(vistos.size * 2, total);
});

test("0 propuestas si nadie encaja", () => {
  const A = sintetico("X1", { busca: [{ etiqueta: "inversion", prioridad: 3 }] });
  const B = sintetico("X2", { busca: [{ etiqueta: "talento", prioridad: 3 }] });
  const c = crearComunidad([A, B], []);
  assert.equal(repartir(todosLosPares(c), ["X1", "X2"]).porPersona.get("X1")!.length, 0);
});

// --- Verificador -------------------------------------------------------------------------------
const r7 = porId.get("R007")!, r8 = porId.get("R008")!;
// Citas de campos públicos (P11): la trayectoria es privada antes del tap.
const buena = () => ({
  porque_para_a: `Te puede orientar: ${trozo(r8.campos.p11_conexiones_que_buscas)}.`,
  porque_para_b: `Te cuenta su paso: ${trozo(r7.campos.p11_conexiones_que_buscas)}.`,
  pregunta: "¿Qué esperan aquí de un PM senior?",
  citas: [
    { persona_id: "R008", campo: "p11_conexiones_que_buscas" as const, texto: trozo(r8.campos.p11_conexiones_que_buscas) },
    { persona_id: "R007", campo: "p11_conexiones_que_buscas" as const, texto: trozo(r7.campos.p11_conexiones_que_buscas) },
  ],
});

test("verificarPar rechaza citas de campos privados, citas triviales, negativos, universidades, emojis y lados cruzados", () => {
  const conCita = (campo: "trayectoria" | "p11_conexiones_que_buscas", texto: string) => {
    const t = buena();
    t.citas[0] = { persona_id: "R008", campo: campo as never, texto };
    return verificarPar(t, r7, r8).fallos;
  };
  assert.ok(conCita("trayectoria", trozo(r8.campos.trayectoria)).includes("cita de un campo privado"));
  assert.ok(conCita("p11_conexiones_que_buscas", "a").includes("cita demasiado corta"));
  const conTexto = (porque: string) => verificarPar({ ...buena(), porque_para_a: porque }, r7, r8).fallos;
  for (const malo of [
    "Es product manager, aunque le falta experiencia en pagos.",
    "Carece de experiencia como product manager de pagos.",
    "Nunca ha sido product manager de pagos, pero sabe de producto.",
    "Su perfil de product manager tampoco encaja con lo que buscas.",
    "Es una experta product manager en salud.",
    "Estudió en la Complutense y lleva producto en salud.",
    "Tu experiencia como product manager en salud digital es justo lo que busca.",
    "¡¡Networking top!! 🚀 product manager en salud.",
    "Lleva producto en salud y sabe lo que cuesta cambiar de rumbo pasados los 30.",
  ]) assert.ok(conTexto(malo).length > 0, malo);
  // "producto" (español) cuenta como hablar de un "product manager".
  assert.deepEqual(conTexto("Trabaja en producto de salud y ha pasado de startup a empresa grande. Pregúntale cómo fue."), []);
});

test("verificarPar acepta porqués con citas literales de los dos lados", () => {
  const v = verificarPar(buena(), r7, r8);
  assert.deepEqual(v.fallos, []);
});

test("verificarPar rechaza citas inventadas", () => {
  const t = buena();
  t.citas[0].texto = "fue astronauta de la NASA durante diez años";
  assert.ok(verificarPar(t, r7, r8).fallos.includes("cita que no está literal en su campo"));
});

test("verificarPar rechaza un porqué que no habla del otro", () => {
  const t = { ...buena(), porque_para_a: "Tú buscas crecer y esto te viene genial para tu carrera." };
  assert.ok(verificarPar(t, r7, r8).fallos.includes("el porqué para A no habla de B"));
});

test("verificarPar rechaza nombres o empresas antes del tap", () => {
  const nombre = r8.nombre.split(" ")[0];
  assert.ok(verificarPar({ ...buena(), pregunta: `Pregúntale a ${nombre} por su paso` }, r7, r8).fallos.includes("sale un nombre o una empresa antes del tap"));
  const empresa = r8.historial[0]?.empresa;
  if (empresa) assert.ok(verificarPar({ ...buena(), porque_para_b: `${buena().porque_para_b} Trabaja en ${empresa}.` }, r7, r8).fallos.length > 0);
});

test("verificarPar exige los dos porqués", () => {
  assert.ok(verificarPar({ ...buena(), porque_para_b: "" }, r7, r8).fallos.includes("falta el porqué para B"));
});

test("las plantillas sin IA pasan el verificador", () => {
  const muestra = pares.slice(0, 300).map((p) => propuestaPlantilla(p, P(p.a), P(p.b)));
  const ok = muestra.filter((p) => p.verificada).length;
  assert.ok(ok / muestra.length > 0.95, `${ok}/${muestra.length}`);
});

// --- Interfaz -----------------------------------------------------------------------------------
test("proponerSemana y proponerPara en modo demo, con un usuario real extra", async () => {
  const semana = await proponerSemana(["R007"]);
  assert.ok((semana.get("R007") ?? []).every((p) => p.a === "R007" && p.verificada));
  const extra = [{ id: "U1", rol: "Desarrolladora junior", nivel: "Junior", ciudad: "Madrid", busca: ["Alguien senior de backend que me revise proyectos"], ofrece: ["Mirada fresca y tiempo para probar productos"] }];
  const props = await proponerPara("U1", { extra });
  assert.ok(props.length <= 3);
  assert.ok(props.every((p) => p.a === "U1" && p.verificada));
});

test("configurarFuente: el motor usa las personas del servidor", async () => {
  const u = desdePerfilTexto({ id: "U2", rol: "Product manager", nivel: "Senior", ciudad: "Barcelona", busca: ["Un head of product que me oriente sobre producto"], ofrece: ["Mentoría en producto de pagos"] });
  configurarFuente({ personas: () => [...personas, u], relaciones });
  const props = await proponerPara("U2");
  assert.ok(props.every((p) => p.a === "U2"));
  configurarFuente({ personas: () => personas, relaciones });
});

test("la entrevista sin IA hace 3-4 preguntas y devuelve busca/ofrece/regla", async () => {
  const h: { quien: "agente" | "yo"; texto: string }[] = [];
  const resp = ["Soy diseñadora en Valencia", "Alguien que haya montado un estudio", "Puedo revisar portfolios", "Mensajes cortos"];
  let r = await turnoEntrevista(h, null);
  for (const x of resp) { if (r.terminado) break; h.push({ quien: "agente", texto: r.pregunta! }, { quien: "yo", texto: x }); r = await turnoEntrevista(h, null); }
  assert.equal(r.terminado, true);
  assert.equal(r.perfil?.ciudad, "Valencia");
  assert.ok(r.perfil!.busca.length && r.perfil!.ofrece.length && r.perfil!.regla);
});
