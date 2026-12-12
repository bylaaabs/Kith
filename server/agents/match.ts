// Claude elige el top 3 entre los preseleccionados, con un porqué citado y una primera pregunta.
// Después, un verificador sin IA comprueba que cada cita existe de verdad en la ficha que dice.
import { CAMPOS_CITABLES, type Persona } from "./personas.ts";
import { sdk, type Anthropic } from "./sdk.ts";
import type { Candidato } from "./preseleccion.ts";
import { identificables, esAnonimo, problemas, rolNeutro, rolVisible, CAMPOS_PRIVADOS } from "./anonimato.ts";

export { MODELO } from "./comun.ts";
import { MODELO, MODELO_TEXTO, conPresupuesto, clienteClaude } from "./comun.ts";

type Cita = { persona_id: string; campo: CampoCitable; texto: string };
type Recomendacion = { persona_id: string; porque: string; citas: Cita[]; primera_pregunta: string; como_respeta_su_regla: string };

// zod solo se carga si se llama a Claude: con DEMO=1 el motor arranca sin node_modules.
async function respuestaZ() {
  const { z } = await sdk();
  const Cita = z.object({
    persona_id: z.string(),
    campo: z.enum(CAMPOS_CITABLES),
    texto: z.string(),
  });
  const Recomendacion = z.object({
    persona_id: z.string(),
    porque: z.string(),
    citas: z.array(Cita),
    primera_pregunta: z.string(),
    como_respeta_su_regla: z.string(),
  });
  return z.object({ recomendaciones: z.array(Recomendacion) });
}

export type CitaVerificada = Cita & { valida: boolean };
export type Match = Omit<Recomendacion, "citas"> & { citas: CitaVerificada[]; verificada: boolean };

const SISTEMA = `Eres el motor de emparejamiento de un evento de networking profesional.
Recibes a una persona que busca algo y una lista corta de candidatos. Elige como mucho 3 con los que más le merece la pena hablar hoy.
Reglas:
- Solo personas de la lista. Si ninguna encaja de verdad, devuelve menos (o ninguna).
- El porqué en 1-2 frases, concreto, sin adjetivos vacíos.
- Cada recomendación lleva citas LITERALES copiadas carácter a carácter de las fichas (de 4 a 25 palabras cada una): al menos una de quien busca y una del candidato. Indica persona_id y campo exactos. Nunca parafrasees dentro de una cita.
- primera_pregunta: lo que quien busca puede decir al acercarse, en una frase, específica de los dos (nada de "¿a qué te dedicas?").
- como_respeta_su_regla: el candidato tiene una regla para contestar a desconocidos (p25_que_te_hace_contestar). Explica en una frase por qué esta primera pregunta la cumple.
- Escribe en español neutro.
- Anonimato: nada que identifique a la otra persona. Sin nombres, empresas, universidades, URL, emails ni teléfonos; sin edad (ni "joven"); sin género: habla de la otra persona como "esta persona" o por su ámbito, y evita ella/él y los oficios, adjetivos o participios con género ("ingeniera", "interesado": usa "ingeniería", "con interés"). Esto incluye cofundador/a, socio/a, mentor/a, fundador/a: di "para cofundar", "con quien montarlo", "mentoría", "ha fundado".`;

function ficha(p: Persona, pistas: string[] = []): string {
  const campos = CAMPOS_CITABLES.filter((c) => p.campos[c]).map((c) => `  ${c}: ${p.campos[c]}`).join("\n");
  const extra = pistas.length ? `\n  pistas_de_la_preseleccion: ${pistas.join(" | ")}` : "";
  return `[${p.id}] ${p.nombre} · ${p.ciudad} · ${p.area} · ${p.seniority}\n${campos}${extra}`;
}

export const normalizar = (s: string) =>
  s.toLowerCase().replace(/[“”«»"']/g, "").replace(/\s+/g, " ").trim().replace(/[.,;:]+$/, "");

export function verificar(recs: Recomendacion[], porId: Map<string, Persona>, idsValidos: Set<string>): Match[] {
  return recs
    .filter((r) => idsValidos.has(r.persona_id))
    .map((r) => {
      const citas = r.citas.map((c) => {
        const fuente = porId.get(c.persona_id)?.campos[c.campo] ?? "";
        return { ...c, valida: c.texto.trim().length > 0 && normalizar(fuente).includes(normalizar(c.texto)) };
      });
      // Verificada = al menos una cita real del candidato y ninguna inventada.
      const verificada = citas.some((c) => c.valida && c.persona_id === r.persona_id) && citas.every((c) => c.valida);
      return { ...r, citas, verificada };
    });
}

export async function emparejar(quien: Persona, candidatos: Candidato[], clienteDado?: Anthropic): Promise<Match[]> {
  if (candidatos.length === 0) return [];
  const cliente = clienteDado ?? await clienteClaude();
  const { zodOutputFormat } = await sdk();
  const Respuesta = await respuestaZ();
  const usuario = `QUIEN BUSCA:\n${ficha(quien)}\n\nCANDIDATOS:\n${candidatos.map((c) => ficha(c.persona, c.pistas)).join("\n\n")}`;

  const respuesta = await conPresupuesto("emparejar_v0", () => cliente.messages.parse({
    model: MODELO,
    max_tokens: 16000,
    output_config: { effort: "medium", format: zodOutputFormat(Respuesta) },
    system: SISTEMA,
    messages: [{ role: "user", content: usuario }],
  }));

  if (respuesta.stop_reason === "refusal") throw new Error(`Claude rechazó la petición (${respuesta.stop_details?.category ?? "sin categoría"})`);
  if (!respuesta.parsed_output) throw new Error(`Respuesta sin JSON válido (stop_reason: ${respuesta.stop_reason})`);

  const porId = new Map([quien, ...candidatos.map((c) => c.persona)].map((p) => [p.id, p]));
  return verificar(respuesta.parsed_output.recomendaciones, porId, new Set(candidatos.map((c) => c.persona.id)));
}

// --- v1: porqués para los dos lados, verificador ampliado y plantilla sin IA -------------------
import { normalizarTexto, nombreEtiqueta, esDominio, type Etiqueta } from "./etiquetas.ts";
import { armonica, type Par, type Perfil } from "./puntuacion.ts";
import type { CampoCitable } from "./personas.ts";

export type CitaMotor = { persona_id: string; campo: CampoCitable; texto: string; valida?: boolean };
export type PropuestaMotor = {
  a: string; b: string;
  puntuacion: number; puntuacion_a: number; puntuacion_b: number;
  porque_para_a: string; porque_para_b: string; pregunta: string;
  citas: CitaMotor[];
  verificada: boolean;
  fuente: "claude" | "plantilla";
  fallos?: string[];
  /** Texto de Claude correcto pero con encaje justo: solo entra para rellenar hasta tener las propuestas pedidas. */
  relleno?: boolean;
};
type Textos = Pick<PropuestaMotor, "porque_para_a" | "porque_para_b" | "pregunta" | "citas">;

const VACIAS_V = new Set("sobre entre desde hasta para porque donde cuando quien quiere puede tiene tienes buscas busca ofrece persona alguien gente otros otras mucho muchos todos todas tambien ademas puedes podria esta este estos estas".split(" "));
const significativas = (s: string) => new Set(normalizarTexto(s).split(/[^a-z0-9]+/).filter((w) => w.length >= 5 && !VACIAS_V.has(w)));
// Raíz corta para comparar inglés y español ("product" / "producto", "developer" / "desarrollo" no, pero "design" / "diseño" sí).
const raizV = (w: string) => w.slice(0, 5);
const raicesV = (s: string) => new Set([...significativas(s)].map(raizV));
// Emojis y exclamaciones: la voz del producto no los usa.
const EMOJI = /[\p{Extended_Pictographic}\u{FE0F}\u{200D}]/gu;
const TIENE_EMOJI = /\p{Extended_Pictographic}/u;
const sinEmojis = (t: string) => t.replace(EMOJI, "").replace(/\s{2,}/g, " ").trim();

export { identificables, esAnonimo };

// Un porqué solo cuenta lo que suma: si dice lo que la otra persona no tiene o por qué no encaja, ese candidato no se propone.
export const ENCAJE_NEGATIVO = /\bno\s+(encaja|es\s+(la|una|tu|su)\b|ha\s+(hecho|pasado|trabajado)|viene\s+de|tiene|cubre|aporta|trabaja|est[aá]\s+en|es\s+exactamente|es\s+logística|es\s+lo\s+que)|\b(aport(a|ar[ií]as|an)\s+(muy\s+)?poco|poco\s+que\s+ver|lejos\s+de\s+lo|as[ií]\s+que\s+no|aunque\s+no|pero\s+no|sin\s+embargo\s+no|otro\s+mundo|no\s+es\s+su\s+campo|queda\s+lejos|le\s+falta|les\s+falta|carece|nunca\s+ha|tampoco|no\s+conoce|no\s+sabe|sin\s+experiencia|todav[ií]a\s+no\s+ha|a[uú]n\s+no\s+ha)\b/iu;
// "Ya has levantado una startup…" / "Llegas al sector desde…": el texto describe a la otra persona en segunda persona, como si fuera quien lee.
// Segunda persona de verbos de hechos suyos, en las primeras palabras y sin condicional ("Si llevas años..." vale).
const VERBOS_2P = /^(has|llevas|trabajas|eres|tienes|vienes|haces|sabes|conoces|lideras|diriges|ofreces|est[aá]s|llegas|dirigiste|fundaste|levantaste|llegaste|pasaste|hiciste|montaste|cerraste|creaste|lanzaste|trabajaste|fuiste|llevaste)$/iu;
export const LADOS_CRUZADOS = { test: (t: string) => {
  // "Tu experiencia como PM es justo lo que busca": habla de quien lee como si fuera lo que aporta.
  if (/^\s*tu\s+(experiencia|trayectoria|perfil|bagaje|recorrido|conocimiento)\b/iu.test(t) && /\blo\s+que\s+(busca|necesita|quiere)\b/iu.test(t)) return true;
  const palabras = t.trim().split(/\s+/).slice(0, 4);
  if (/^(si|cuando|como|porque|aunque|para|quieres|buscas|necesitas)$/iu.test(palabras[0] ?? "")) return false;
  return palabras.slice(0, 3).some((w) => VERBOS_2P.test(w.replace(/[^\p{L}]/gu, ""))) || /^\s*t[uú]\s+(has|llevas|eres|trabajas|tienes|lideras|diriges|vienes|llegas)\b/iu.test(t);
} };

// Comprueba: (a) citas literales en su campo; (b) cada porqué habla del otro (cita suya y palabras de su ficha);
// (c) nada identificable (nombre, empresa) antes del tap; (d) los dos porqués y la pregunta presentes.
export function verificarPar(t: Textos, A: Persona, B: Persona, opts: { exigirCita?: boolean } = {}): { ok: boolean; fallos: string[]; citas: CitaMotor[] } {
  const fallos: string[] = [];
  const porId = new Map([[A.id, A], [B.id, B]]);
  const deClaude = opts.exigirCita !== false;
  const citas = t.citas.map((c) => {
    const fuente = porId.get(c.persona_id)?.campos[c.campo] ?? "";
    return { ...c, valida: c.texto.trim().length > 0 && normalizar(fuente).includes(normalizar(c.texto)) };
  });
  if (citas.some((c) => !c.valida)) fallos.push("cita que no está literal en su campo");
  // La biografía (trayectoria, cargo) no se cita antes del tap; y una cita de una o dos palabras no es una cita.
  if (citas.some((c) => CAMPOS_PRIVADOS.has(c.campo))) fallos.push("cita de un campo privado");
  if (deClaude && citas.some((c) => c.texto.trim().split(/\s+/).length < 4)) fallos.push("cita demasiado corta");
  if (!t.porque_para_a?.trim() || t.porque_para_a.trim().length < 15) fallos.push("falta el porqué para A");
  if (!t.porque_para_b?.trim() || t.porque_para_b.trim().length < 15) fallos.push("falta el porqué para B");
  if (!t.pregunta?.trim()) fallos.push("falta la pregunta");
  const hablaDe = (porque: string, otro: Persona) => {
    const suyas = citas.filter((c) => c.valida && c.persona_id === otro.id);
    // Las plantillas pueden no citar a la otra persona si todo lo suyo delata (género, edad…): entonces vale su cargo.
    if (!suyas.length && opts.exigirCita !== false) return false;
    const material = raicesV([...suyas.map((c) => c.texto), otro.campos.rol_actual, rolNeutro(otro.campos.rol_actual)].join(" "));
    return [...raicesV(porque)].some((w) => material.has(w));
  };
  if (!hablaDe(t.porque_para_a ?? "", B)) fallos.push("el porqué para A no habla de B");
  if (!hablaDe(t.porque_para_b ?? "", A)) fallos.push("el porqué para B no habla de A");
  for (const [lado, texto] of [["A", t.porque_para_a], ["B", t.porque_para_b]] as const) {
    if (ENCAJE_NEGATIVO.test(texto ?? "")) fallos.push(`el porqué para ${lado} habla de lo que no encaja`);
    if (LADOS_CRUZADOS.test(texto ?? "")) fallos.push(`el porqué para ${lado} habla de la otra persona como si fueras tú`);
    if (/[\p{Extended_Pictographic}!¡]/u.test(texto ?? "")) fallos.push(`el porqué para ${lado} lleva exclamaciones o emojis`);
  }
  const prohibidos = identificables(A, B);
  const visibles = [t.porque_para_a, t.porque_para_b, t.pregunta, ...citas.map((c) => c.texto)].join(" \n ");
  const delata = problemas(visibles, prohibidos);
  if (delata.some((d) => d.startsWith("nombre") || d.startsWith("empresa"))) fallos.push("sale un nombre o una empresa antes del tap");
  const otras = delata.filter((d) => !d.startsWith("nombre") && !d.startsWith("empresa"));
  if (otras.length) fallos.push(`delata antes del tap: ${otras.slice(0, 3).join("; ")}`);
  return { ok: fallos.length === 0, fallos, citas };
}

const PREGUNTAS: Partial<Record<Etiqueta, string>> = {
  mentoria: "¿Qué consejo te habría gustado recibir cuando estabas donde estoy yo ahora?",
  empleo: "¿Qué miráis de verdad cuando contratáis a alguien para un puesto como el mío?",
  talento: "¿Qué tendría que tener un proyecto para que te plantearas cambiar?",
  entrevistas: "¿Qué pregunta de entrevista te pilló más desprevenido y cómo la contestarías hoy?",
  revisar_cv: "Si tuvieras dos minutos con mi perfil, ¿qué es lo primero que cambiarías?",
  presentaciones: "¿A quién de tu entorno crees que le interesaría lo que estoy haciendo?",
  inversion: "¿Qué tiene que ver un inversor en los primeros diez minutos para seguir escuchando?",
  asesoria_startup: "¿Qué decisión de tus primeros meses montando algo volverías a tomar sin dudar?",
  clientes: "¿Cómo decidís en tu equipo a qué proveedor nuevo dar una oportunidad?",
  partners: "¿Qué os falta hoy que os gustaría encontrar fuera de casa?",
  cofundador: "¿Qué parte del proyecto no harías nunca solo?",
  cambio_sector: "¿Qué fue lo más difícil de cambiar de sector y qué te sirvió de lo anterior?",
  mudanza: "¿Qué te habría ahorrado meses cuando llegaste a la ciudad?",
  internacional: "¿Qué valoran aquí que no valoraban donde trabajabas antes?",
  aprender_sector: "¿Qué es lo que la gente de fuera no entiende de vuestro sector?",
  liderazgo: "¿Qué cambió en tu forma de trabajar la primera vez que tuviste equipo?",
  mirada_fresca: "¿Qué es lo primero que te chirría cuando ves cómo trabajamos los que llevamos más tiempo?",
  pares: "¿Qué estás probando tú ahora que te esté funcionando?",
  conocer_ciudad: "¿Cuál es tu sitio para un café tranquilo por aquí?",
  visibilidad: "¿Dónde te ha merecido más la pena contar lo que haces?",
};

// --- Porqués de plantilla: dos frases en segunda persona, sin citas pegadas -----------------------
// Qué quiere conseguir quien busca, como infinitivo ("Para ___", "Si quieres ___").
const OBJETIVO: Partial<Record<Etiqueta, string>> = {
  mentoria: "que alguien te oriente", empleo: "encontrar trabajo o encargos", talento: "dar con la gente que quieres contratar",
  entrevistas: "preparar entrevistas", revisar_cv: "repasar tu CV o tu portfolio", presentaciones: "que te abran puertas",
  inversion: "levantar inversión", asesoria_startup: "sacar adelante tu proyecto", clientes: "dar con tus primeros clientes",
  partners: "encontrar proveedores o socios de confianza", cofundador: "encontrar con quién montarlo",
  cambio_sector: "cambiar de sector", mudanza: "aterrizar en una ciudad nueva", internacional: "trabajar fuera",
  aprender_sector: "entender mejor tu sector", liderazgo: "liderar a tu equipo", mirada_fresca: "ver tu trabajo con otros ojos",
  pares: "hablar con alguien en tu misma situación", conocer_ciudad: "conocer gente de tu ciudad", visibilidad: "darte a conocer",
};
type Grupo = "camino" | "trabajo" | "negocio" | "dominio";
const GRUPO: Partial<Record<Etiqueta, Grupo>> = {
  empleo: "trabajo", talento: "trabajo", entrevistas: "trabajo", revisar_cv: "trabajo", presentaciones: "trabajo", visibilidad: "trabajo",
  inversion: "negocio", asesoria_startup: "negocio", clientes: "negocio", partners: "negocio", cofundador: "negocio",
};
// Qué puede preguntarle: una frase por tipo de encaje, con varias formas.
const PUEDES_PREGUNTAR: Record<Grupo, string[]> = {
  camino: [
    "Pregúntale qué le habría ahorrado tiempo al empezar.",
    "Puedes preguntarle qué errores evitaría si empezara hoy.",
    "Empieza por preguntarle cuál fue el primer paso que dio.",
    "Pregúntale qué le sorprendió más cuando estuvo donde estás tú.",
  ],
  trabajo: [
    "Pregúntale qué mira de verdad quien decide en su ámbito.",
    "Puedes preguntarle qué se valora de entrada en su sector.",
    "Pregúntale cómo se entra sin conocer a nadie.",
    "Empieza por preguntarle qué haría en tu lugar esta semana.",
  ],
  negocio: [
    "Pregúntale qué decisión de los primeros meses repetiría.",
    "Puedes preguntarle qué no haría nunca en solitario.",
    "Pregúntale en qué se equivocó al principio y cómo lo arregló.",
    "Empieza por preguntarle qué le habría gustado saber antes de empezar.",
  ],
  dominio: [
    "Pregúntale qué no se ve desde fuera en su trabajo.",
    "Puedes preguntarle cómo es un día normal en su ámbito.",
    "Pregúntale qué le explicaría a alguien que llega de otro sector.",
    "Empieza por preguntarle qué se le da mejor a quien triunfa ahí.",
  ],
};
const minuscula = (t: string) => (/^\p{Lu}\p{Ll}/u.test(t) ? t[0].toLowerCase() + t.slice(1) : t);
// "sin empleo (antes: X)" -> "ha trabajado en X"; el resto, sin paréntesis.
function limpiarRol(r: string): string {
  const antes = r.match(/^sin empleo\s*\(antes:\s*([^)]+)\)/i);
  if (antes) return `~${minuscula(antes[1].trim())}`;
  // "Product Manager" -> "product manager": las palabras de cargo en minúscula (siglas y nombres propios se quedan).
  const cargo = r.replace(/\s*\([^)]*\)/g, "").trim()
    .replace(/\b(Product|Project|Manager|Engineer|Developer|Designer|Analyst|Lead|Head|Senior|Junior|Owner|Officer|Director|Executive|Scientist|Consultant|Marketing|Sales|Data|Software)\b/g, (w) => w.toLowerCase());
  return minuscula(cargo);
}
const CARGO = /\b(manager|engineer|executive|analyst|developer|designer|ceo|cto|cfo|cpo|coo)\b|^(~|senior|junior|jefe|jefa|jefatura|responsable|director|direcci|coordinaci|cto|ceo|cpo|coo|cofounder|founder|head|product|account|revenue|principal|lead|gerente|fundaci|socio|propiedad|dueñ)/i;
// Puestos en castellano ("analista de datos junior", "ingeniera de software"): son personas, no campos.
const PUESTO_ES = /(^|\s)(analista|ingenier[oa]|desarrollador|diseñador|consultor|técnic[oa]|gestor|especialista|programador|asesor|abogad[oa]|arquitect[oa]|comercial|becari[oa]|administrativ[oa]|enfermer[oa]|médic[oa]|profesor|investigador|científic[oa]|contable|auditor|reclutador|recruiter|emprendedor|vendedor|redactor|periodista|economista|psicólog[oa]|junior|senior|trainee|intern)/i;
// "trabaja como senior product manager" / "se dedica a anestesiología" / "ha trabajado en X".
export function quienEs(rol: string): string {
  if (rol.startsWith("~")) return `ha trabajado en ${rol.slice(1)}`;
  return CARGO.test(rol) || PUESTO_ES.test(rol) ? `trabaja como ${rol}` : `se dedica a ${rol}`;
}
const huella = (t: string) => [...t].reduce((n, c) => (n * 31 + c.charCodeAt(0)) % 9973, 7);
/** Primeras dos palabras de un porqué: dos propuestas seguidas no deberían compartirlas. */
export const arranque = (t: string) => t.trim().toLowerCase().split(/\s+/).slice(0, 2).join(" ");
export const VARIANTES_PLANTILLA = 4;

function textoPlantilla(grupo: Grupo, objetivo: string, trabaja: string, variante: number): string {
  const v = ((variante % VARIANTES_PLANTILLA) + VARIANTES_PLANTILLA) % VARIANTES_PLANTILLA;
  const primera = [
    `Si quieres ${objetivo}, esta persona ${trabaja} y puede contarte cómo lo ve desde dentro.`,
    `Para ${objetivo} te viene bien alguien que ${trabaja}.`,
    `Aquí hay alguien que ${trabaja}: encaja con lo que buscas, que es ${objetivo}.`,
    `Quieres ${objetivo} y esta persona ${trabaja}, así que tiene mucho que contarte.`,
  ][v];
  return `${primera} ${PUEDES_PREGUNTAR[grupo][v]}`;
}

const CAMPOS_OFERTA: CampoCitable[] = ["p22_puede_ayudar", "p22_tema_mentoria"];
const CAMPOS_BUSQUEDA: CampoCitable[] = ["p10_objetivos", "p11_conexiones_que_buscas", "p09_reto_profesional"];

// Cuando el motor no ve nada de lo que buscas en la otra persona: honesto, sin "encaja con lo que buscas".
function textoSinCobertura(trabaja: string, variante: number): string {
  const v = ((variante % VARIANTES_PLANTILLA) + VARIANTES_PLANTILLA) % VARIANTES_PLANTILLA;
  return [
    `Esta persona ${trabaja} y puede darte una mirada distinta a la tuya. Pregúntale cómo empezó.`,
    `Alguien que ${trabaja}: un café para salir de tu burbuja. Pregúntale qué está aprendiendo ahora.`,
    `Esta persona ${trabaja} y ve las cosas desde otro sitio. Pregúntale qué le ocupa estos días.`,
    `Fuera de lo que buscas, pero cerca de ti: esta persona ${trabaja}. Pregúntale qué haría en tu lugar.`,
  ][v];
}

// Porqués de plantilla a partir de las coberturas: siempre con citas literales y sin datos identificables.
// `variante` rota la estructura (cuatro formas) para que varias propuestas seguidas no empiecen igual.
export function plantilla(par: Par, A: Perfil, B: Perfil, variante?: number): Textos {
  const prohibidos = identificables(A.persona, B.persona);
  const citas: CitaMotor[] = [];
  const poner = (persona: Persona, c?: { campo: CampoCitable; texto: string }) => {
    if (!c || CAMPOS_PRIVADOS.has(c.campo) || !esAnonimo(c.texto, prohibidos) || citas.some((x) => x.persona_id === persona.id && x.texto === c.texto)) return undefined;
    citas.push({ persona_id: persona.id, campo: c.campo, texto: c.texto });
    return c.texto;
  };
  const lado = (yo: Perfil, otro: Perfil, v: Par["va"], desplazamiento: number) => {
    const top = v.cubiertas[0];
    // El cargo sale neutro (sin género) y como texto propio, nunca como cita literal del campo.
    // Sin empresa (ni la suya ni la de nadie del kit), sin género y sin emojis.
    const visible = sinEmojis(rolVisible(otro.persona.campos.rol_actual, prohibidos, otro.persona.sector ?? ""));
    const rol = /^Profesional\b/.test(visible) ? "" : limpiarRol(visible);
    const n = (variante ?? huella(otro.persona.id)) + desplazamiento;
    let citaOtro: string | undefined;
    let campoOtro: CampoCitable | undefined;
    if (top) {
      poner(yo.persona, top.busca.cita);
      // Para mentoría, mejor el tema concreto (P22) que la casilla marcada.
      const tema22 = top.busca.etiqueta === "mentoria" && otro.persona.campos.p22_tema_mentoria
        ? { campo: "p22_tema_mentoria" as CampoCitable, texto: otro.persona.campos.p22_tema_mentoria.split(/(?<=[.;])\s+/)[0].replace(/[.;]$/, "") } : undefined;
      citaOtro = poner(otro.persona, [tema22, top.ofrece.cita].find((c) => c && !CAMPOS_PRIVADOS.has(c.campo) && esAnonimo(c.texto, prohibidos)));
    }
    const etiqueta = top?.busca.etiqueta;
    const grupo: Grupo = etiqueta ? (esDominio(etiqueta) ? "dominio" : GRUPO[etiqueta] ?? "camino") : "camino";
    const objetivo = etiqueta ? (OBJETIVO[etiqueta] ?? `moverte en ${minuscula(nombreEtiqueta(etiqueta))}`) : "";
    let trabaja = rol ? quienEs(rol) : "conoce tu situación de cerca";
    // Cargos cortos (chef, CTO) no dan palabras que el verificador pueda reconocer: se añade lo que esa persona ofrece, sin comillas.
    if (!citaOtro && significativas(rol).size === 0) {
      // Ni cargo ni cita sirven al verificador: se apoya en otro campo suyo que no delate.
      // Lo que ofrece se cuenta como oferta; lo que busca, como búsqueda (nunca "se ofrece para" lo que necesita).
      const campo = ([...CAMPOS_OFERTA, ...CAMPOS_BUSQUEDA] as CampoCitable[])
        .find((c) => otro.persona.campos[c] && !TIENE_EMOJI.test(otro.persona.campos[c]) && significativas(otro.persona.campos[c]).size > 0 && esAnonimo(otro.persona.campos[c], prohibidos));
      if (campo) {
        citaOtro = poner(otro.persona, { campo, texto: otro.persona.campos[campo].split(/(?<=[.;])\s+/)[0].replace(/[.;]$/, "") });
        campoOtro = campo;
      }
    }
    if (citaOtro && significativas(rol).size === 0) {
      const enlace = campoOtro && CAMPOS_BUSQUEDA.includes(campoOtro) ? "y ahora busca" : "y se ofrece para";
      trabaja = `${trabaja} ${enlace} ${minuscula(citaOtro)}`.slice(0, 160);
    }
    // Los extras del motor ("trabaja en una de tus empresas objetivo", "persona de confianza en común") delatan: solo cuentan en la puntuación.
    // Sin nada de lo que busca cubierto, no se afirma un encaje que no hay.
    return objetivo ? textoPlantilla(grupo, objetivo, trabaja, n) : textoSinCobertura(trabaja, n);
  };
  const porque_para_a = lado(A, B, par.va, 0);
  let porque_para_b = lado(B, A, par.vb, 1);
  // Dos perfiles parecidos (p. ej. dos senior PM que buscan orientación) daban el mismo texto a los dos lados.
  for (let d = 2; porque_para_b === porque_para_a && d < 2 + VARIANTES_PLANTILLA; d++) porque_para_b = lado(B, A, par.vb, d);
  const conPregunta = par.va.cubiertas.filter((c) => PREGUNTAS[c.busca.etiqueta]);
  const n = Number(B.persona.id.replace(/\D/g, "")) || 0;
  const tema = conPregunta.length ? conPregunta[n % Math.min(2, conPregunta.length)].busca.etiqueta : undefined;
  return { porque_para_a, porque_para_b, pregunta: (tema && PREGUNTAS[tema]) || "¿En qué estás ahora que te esté costando más de lo que esperabas?", citas };
}

export function propuestaPlantilla(par: Par, A: Perfil, B: Perfil, variante?: number): PropuestaMotor {
  const t = plantilla(par, A, B, variante);
  const v = verificarPar(t, A.persona, B.persona, { exigirCita: false });
  return {
    a: par.a, b: par.b, puntuacion: par.h, puntuacion_a: par.sa, puntuacion_b: par.sb,
    ...t, citas: v.citas, verificada: v.ok, fuente: "plantilla", ...(v.ok ? {} : { fallos: v.fallos }),
  };
}

// --- Claude reordena: una llamada por pareja y sentido, dos pasadas con A y B cambiados ---------
async function salidaPar() {
  const { z } = await sdk();
  return z.object({
    puntuacion_a: z.number().int(),
    puntuacion_b: z.number().int(),
    // Lo que LEE cada persona: a_lee_sobre_b habla de B en tercera persona y de A en segunda.
    a_lee_sobre_b: z.string(),
    b_lee_sobre_a: z.string(),
    pregunta: z.string(),
    citas: z.array(z.object({ de: z.enum(["A", "B"]), campo: z.enum(CAMPOS_CITABLES), texto: z.string() })),
  });
}

const SISTEMA_PAR = `Eres el motor de emparejamiento de una comunidad profesional: propone cafés a ciegas solo si ganan los dos.
Recibes dos perfiles anónimos, A y B. Devuelves:
- puntuacion_a (1-5): cuánto le aporta B a A, según lo que A busca. puntuacion_b (1-5): cuánto le aporta A a B. Sé honesto aquí, y solo aquí.
- a_lee_sobre_b: el texto que lee A. La primera frase habla SOLO de B, en tercera persona ("Tiene", "Lleva", "Ha pasado por", "Sabe de"); nunca cuentes cosas de B en segunda persona. La segunda frase es una sugerencia para A ("Pregúntale...", "Cuéntale...").
- b_lee_sobre_a: el texto que lee B, igual pero al revés: la primera frase habla solo de A en tercera persona y la segunda es una sugerencia para B.
- pregunta: lo primero que A puede preguntarle a B al sentarse, específica de los dos y que cumpla lo que B pide para contestar (p25_que_te_hace_contestar).
- citas: LITERALES, copiadas carácter a carácter (4-20 palabras): al menos una de A y una de B, con el campo exacto.

Cada texto lleva dos frases: primero lo que esa persona puede aportarte y por qué os conviene sentaros (algo concreto de su ficha); luego qué puedes preguntarle o contarle.
Los textos son solo para vender el café: cuentan lo que SÍ aporta. Nunca escribas lo que la otra persona no tiene, no ha hecho o no es, ni por qué no encaja ("no ha hecho", "no viene de", "aporta poco", "no es la persona", "no encaja", "así que no", "aunque no", "pero no"). Si aporta poco, baja la puntuación y escribe igualmente el texto con lo que sí hay.

Ejemplo (A busca pasar de consultoría a producto en fintech; B lleva producto en pagos y vino de ventas):
- a_lee_sobre_b correcto: "Lleva años en producto de pagos y llegó desde ventas, así que conoce el salto que quieres dar. Pregúntale qué le habría gustado saber en tu mismo punto."
- a_lee_sobre_b incorrecto: "Ya has llevado producto de pagos y llegaste desde ventas." (habla de B como si fuera A) o "No ha hecho el salto desde consultoría." (negativo).

Voz: la de una persona que te cuenta por qué os sentáis a tomar un café. Tuteo, frases cortas. Sin tecnicismos y sin las palabras "networking", "conectar", "match", "perfil", "la IA" ni "el algoritmo". Sin exclamaciones ni emojis. No empieces siempre igual: alterna "Tiene...", "Lleva...", "Ya ha...", "Si buscas...". Nunca escribas "A" ni "B" en los textos: llama al otro "esta persona" o por su ámbito ("alguien de producto en pagos"). Español neutro, sin adjetivos vacíos.
Anonimato, obligatorio: nada que identifique a nadie antes del encuentro. Prohibido: nombres, empresas, universidades, URL, emails, teléfonos, edad (ni "joven") y género. Nunca ella/él ni oficios, adjetivos o participios con género ("diseñadora", "interesado": di "diseño", "con interés"). Esto incluye cofundador/a, socio/a, mentor/a, fundador/a: di "para cofundar", "con quien montarlo", "mentoría", "ha fundado". Las citas literales que tengan alguna de esas marcas no las uses.`;

function fichaAnonima(p: Persona): string {
  const prohibidos = identificables(p);
  const campos = CAMPOS_CITABLES.filter((c) => p.campos[c] && !CAMPOS_PRIVADOS.has(c) && esAnonimo(p.campos[c], prohibidos)).map((c) => `  ${c}: ${p.campos[c]}`).join("\n");
  return `Cargo: ${rolVisible(p.campos.rol_actual, prohibidos, p.sector ?? "")} · Nivel: ${p.seniority} · Área: ${p.area} · Sector: ${p.sector ?? ""} · Ciudad: ${p.ciudad}\n${campos}`;
}

async function pasada(A: Perfil, B: Perfil, pistas: string, cliente: Anthropic) {
  const { zodOutputFormat } = await sdk();
  const SalidaPar = await salidaPar();
  const r = await conPresupuesto("explicar", () => cliente.messages.parse({
    model: MODELO_TEXTO,
    max_tokens: 3000,
    // Texto corto: sin razonamiento previo (Haiku 5.5 lo admite) y esfuerzo bajo; con Haiku el porqué sale en 2-3 s en vez de 10.
    ...(MODELO_TEXTO.includes("haiku") ? { thinking: { type: "disabled" as const } } : MODELO_TEXTO.includes("sonnet-5-5") ? { thinking: { type: "between_tools" as const } } : {}),
    output_config: { effort: "low" as const, format: zodOutputFormat(SalidaPar) },
    system: SISTEMA_PAR,
    messages: [{ role: "user", content: `PERSONA A:\n${fichaAnonima(A.persona)}\n\nPERSONA B:\n${fichaAnonima(B.persona)}\n\nCoincidencias que ve el motor: ${pistas}` }],
  }), MODELO_TEXTO);
  if (!r.parsed_output) throw new Error(`Sin JSON (stop_reason: ${r.stop_reason})`);
  const o = r.parsed_output;
  const citas = o.citas.map((c) => ({ persona_id: c.de === "A" ? A.persona.id : B.persona.id, campo: c.campo, texto: c.texto }));
  return { puntuacion_a: o.puntuacion_a, puntuacion_b: o.puntuacion_b, porque_para_a: o.a_lee_sobre_b, porque_para_b: o.b_lee_sobre_a, pregunta: o.pregunta, citas };
}

export const UMBRAL_ENCAJE = Number(process.env.KITH_UMBRAL_ENCAJE ?? 3);
const acotar = (n: number) => Math.min(5, Math.max(1, n));

export async function explicarConClaude(par: Par, A: Perfil, B: Perfil, clienteDado?: Anthropic): Promise<PropuestaMotor> {
  const cliente = clienteDado ?? await clienteClaude();
  const pistas = [
    ...par.va.cubiertas.slice(0, 3).map((c) => `A busca ${nombreEtiqueta(c.busca.etiqueta)} y B lo ofrece`),
    ...par.vb.cubiertas.slice(0, 3).map((c) => `B busca ${nombreEtiqueta(c.busca.etiqueta)} y A lo ofrece`),
  ].join("; ") || "pocas";
  const [p1, p2] = await Promise.all([pasada(A, B, pistas, cliente), pasada(B, A, pistas, cliente)]);
  const llmA = (acotar(p1.puntuacion_a) + acotar(p2.puntuacion_b)) / 2;
  const llmB = (acotar(p1.puntuacion_b) + acotar(p2.puntuacion_a)) / 2;
  const opciones: Textos[] = [
    { porque_para_a: p1.porque_para_a, porque_para_b: p1.porque_para_b, pregunta: p1.pregunta, citas: p1.citas },
    { porque_para_a: p2.porque_para_b, porque_para_b: p2.porque_para_a, pregunta: p1.pregunta, citas: p2.citas },
  ];
  const rechazos: string[][] = [];
  for (const t of opciones) {
    const v = verificarPar(t, A.persona, B.persona);
    if (!v.ok) { rechazos.push(v.fallos); continue; }
    const puntuacion = Math.round((0.5 * par.h + 0.5 * armonica((llmA - 1) / 4, (llmB - 1) / 4)) * 1000) / 1000;
    const base = { a: par.a, b: par.b, puntuacion, puntuacion_a: llmA, puntuacion_b: llmB, ...t, citas: v.citas, fuente: "claude" as const };
    if (llmA >= UMBRAL_ENCAJE && llmB >= UMBRAL_ENCAJE - 1) return { ...base, verificada: true };
    // Encaje justo: texto bueno pero Claude lo puntúa bajo. Solo sirve de relleno (un paso menos de umbral); más flojo, no se propone.
    const relleno = llmA >= UMBRAL_ENCAJE - 1 && llmB >= UMBRAL_ENCAJE - 2;
    return { ...base, verificada: false, relleno, fallos: [`encaje flojo según Claude (${llmA.toFixed(1)} / ${llmB.toFixed(1)})`] };
  }
  // Ninguna pasada pasa el verificador: plantilla (con las puntuaciones de reglas).
  console.warn(`[motor] ${par.a}-${par.b}: Claude no pasa el verificador, va la plantilla (${rechazos.map((f) => f.join(", ")).join(" | ")})`);
  return propuestaPlantilla(par, A, B);
}
