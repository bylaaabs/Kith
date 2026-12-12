// "Antes del café": Claude prepara tres temas de conversación y "Lo que tú le aportas" con los dos perfiles.
// Una llamada con herramienta forzada (dar_charla), caché en cache/charlas.json por pareja + hash de los campos
// usados, y la plantilla de charla-plantilla.ts si no hay Claude, en DEMO=1 o si algo no pasa el filtro.
import { createHash } from "node:crypto";
import type Anthropic from "@anthropic-ai/sdk";
import { clienteClaude, conPresupuesto, escribirJSON, hayClaude, leerJSON, MODELO_TEXTO, rutaCache } from "./comun.ts";
import { identificables } from "./anonimato.ts";
import type { Persona } from "./personas.ts";
import { CAMPOS_CHARLA, charlaSegura, GENERICAS, LLEVATE, MAX_CAMPO, palabras, plantillaCharla, textosDe, textoValido, type Charla } from "./charla-plantilla.ts";

export type { Charla, Tema } from "./charla-plantilla.ts";
export { plantillaCharla, charlaSegura, GENERICAS, textosDe } from "./charla-plantilla.ts";

export const RUTA_CHARLAS = () => rutaCache("charlas.json");
type Entrada = Charla & { generado: string };
let tabla: Record<string, Entrada> | null = null;
const charlas = () => (tabla ??= leerJSON<Record<string, Entrada>>(RUTA_CHARLAS(), {}));
/** Solo tests: vuelve a leer la caché del disco. */
export const olvidarCache = () => { tabla = null; };

export function hashCharla(yo: Persona, otro: Persona): string {
  const base = [yo, otro].flatMap((p) => CAMPOS_CHARLA.map((c) => p.campos[c] ?? "")).join("\u0001");
  return createHash("sha1").update(base).digest("hex").slice(0, 12);
}
export const claveCharla = (yo: Persona, otro: Persona) => `${yo.id}|${otro.id}|${hashCharla(yo, otro)}`;

const SISTEMA = `Preparas a una persona para un café a ciegas con alguien de su comunidad profesional. Aún no sabe quién es: no lo sabrá hasta encontrarse.
Escribe en español, de tú, cálido y breve, con lenguaje neutro en género (nada de "él/ella", "un/una", "o/a": usa "esta persona", "le", "pregúntale").
Devuelve con la herramienta dar_charla:
- temas: exactamente 3. Cada uno con
  - titulo: 2 a 5 palabras.
  - pregunta: lo que puede preguntar o contar. Tiene que salir de una frase literal de la OTRA persona; cita entre «» un trozo corto de sus palabras.
  - por_que: una frase de por qué ese tema va a funcionar.
- tu_aporte: qué puede aportarle quien lee, cruzando lo que ofrece con lo que la otra persona busca. Concreto, una o dos frases.
- llevate: qué podría llevarse de este café, en una frase.
Prohibido: preguntas genéricas ("¿a qué te dedicas?", "¿qué tal el trabajo?", "¿de dónde eres?", "háblame de ti"); nombres de personas o empresas; edad, género, nacionalidad o cualquier dato que identifique; inventar nada que no esté en los textos.
Cada campo, 120 caracteres como máximo (tu_aporte, 160).`;

const HERRAMIENTA = {
  name: "dar_charla",
  description: "Devuelve los tres temas de conversación, lo que aporta quien lee y lo que puede llevarse.",
  input_schema: {
    type: "object" as const,
    properties: {
      temas: {
        type: "array", minItems: 3, maxItems: 3,
        items: {
          type: "object",
          properties: { titulo: { type: "string", maxLength: MAX_CAMPO }, pregunta: { type: "string", maxLength: MAX_CAMPO }, por_que: { type: "string", maxLength: MAX_CAMPO } },
          required: ["titulo", "pregunta", "por_que"],
        },
      },
      tu_aporte: { type: "string", maxLength: 160 },
      llevate: { type: "string", maxLength: MAX_CAMPO },
    },
    required: ["temas", "tu_aporte", "llevate"],
  },
};

const ficha = (p: Persona) => [
  `- Su reto profesional: ${p.campos.p09_reto_profesional || "(no lo dice)"}`,
  `- Qué conexiones busca: ${p.campos.p11_conexiones_que_buscas || "(no lo dice)"}`,
  `- En qué puede ayudar: ${p.campos.p22_puede_ayudar || "(no lo dice)"}`,
  `- Tema de mentoría: ${p.campos.p22_tema_mentoria || "(no lo dice)"}`,
].join("\n");

/** La charla de Claude pasa si los 3 temas son anónimos, no genéricos, y cada pregunta sale de palabras del otro. */
export function charlaValida(c: Pick<Charla, "temas" | "tu_aporte" | "llevate">, yo: Persona, otro: Persona): boolean {
  if (!Array.isArray(c?.temas) || c.temas.length !== 3) return false;
  const prohibidos = identificables(otro, yo);
  const propias = palabras(CAMPOS_CHARLA.map((k) => otro.campos[k] ?? "").join(" "));
  const deSuPerfil = (t: string) => [...palabras(t)].filter((w) => w.length >= 4 && propias.has(w)).length >= 2;
  return c.temas.every((t) => [t.titulo, t.pregunta, t.por_que].every((x) => textoValido(x, prohibidos)) && deSuPerfil(t.pregunta))
    && textoValido(c.tu_aporte, prohibidos, 160) && textoValido(c.llevate, prohibidos);
}

async function conClaude(yo: Persona, otro: Persona, cliente: Anthropic): Promise<Charla> {
  const r = await conPresupuesto("charla", () => cliente.messages.create({
    model: MODELO_TEXTO,
    max_tokens: 700,
    ...(MODELO_TEXTO.includes("haiku") ? { thinking: { type: "disabled" as const } } : {}),
    system: SISTEMA,
    tools: [HERRAMIENTA],
    tool_choice: { type: "tool", name: "dar_charla" },
    messages: [{ role: "user", content: `LA OTRA PERSONA (con quien va a tomar café):\n${ficha(otro)}\n\nQUIEN LEE (tú le hablas a esta persona):\n${ficha(yo)}` }],
  }), MODELO_TEXTO);
  const uso = r.content.find((b) => b.type === "tool_use");
  if (!uso || uso.type !== "tool_use") throw new Error(`sin dar_charla (stop_reason: ${r.stop_reason})`);
  const o = uso.input as Pick<Charla, "temas" | "tu_aporte" | "llevate">;
  const c: Charla = {
    temas: (o.temas ?? []).map((t) => ({ titulo: String(t.titulo ?? "").trim(), pregunta: String(t.pregunta ?? "").trim(), por_que: String(t.por_que ?? "").trim() })),
    tu_aporte: String(o.tu_aporte ?? "").trim(), llevate: String(o.llevate ?? LLEVATE).trim(), origen: "claude",
  };
  if (!charlaValida(c, yo, otro)) throw new Error("la charla de Claude no pasa el filtro (anonimato, genéricas o sin citar)");
  return c;
}

type Opciones = { usarClaude?: boolean; guardar?: boolean; cliente?: Anthropic };

/**
 * Tres temas y tu aporte para el café de `yo` con `otro`. Orden: caché válida, Claude (si se puede), plantilla.
 * Nunca lanza: ante cualquier fallo sale la plantilla. Lo que devuelve ya pasa el filtro anti-identificación.
 */
export async function prepararCharla(yo: Persona, otro: Persona, o: Opciones = {}): Promise<Charla> {
  const plantilla = plantillaCharla(yo, otro);
  const clave = claveCharla(yo, otro);
  const ya = charlas()[clave];
  if (ya && charlaValida(ya, yo, otro)) return { temas: ya.temas, tu_aporte: ya.tu_aporte, llevate: ya.llevate, origen: ya.origen };
  if (!(o.usarClaude ?? hayClaude())) return plantilla;
  try {
    const c = await conClaude(yo, otro, o.cliente ?? clienteClaude());
    // Solo las personas del kit (R…) van a la caché versionada; los usuarios reales viven en memoria.
    if (o.guardar ?? (/^R/.test(yo.id) && /^R/.test(otro.id))) {
      charlas()[clave] = { ...c, generado: new Date().toISOString() };
      escribirJSON(RUTA_CHARLAS(), charlas());
    }
    return charlaSegura(c, plantilla, identificables(otro, yo));
  } catch (e) {
    console.warn(`[charla] ${yo.id}-${otro.id}: ${(e as Error).message}; va la plantilla`);
    return plantilla;
  }
}

export { textoValido };
export const esGenerica = (t: string) => GENERICAS.test(t);
