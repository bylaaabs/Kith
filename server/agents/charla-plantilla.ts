// "Antes del café": tres temas y tu aporte sin IA. Sin dependencias (ni SDK ni disco): el servidor la usa
// aunque el motor no cargue, y charla.ts la usa cuando no hay Claude, en DEMO=1 o si Claude falla.
// Solo se leen los campos citables de las dos personas (reto, lo que busca, lo que ofrece); nunca nombre,
// empresa ni trayectoria. Todo lo que sale pasa el filtro anti-identificación antes del tap.
import { esAnonimo, identificables } from "./anonimato.ts";
import type { CampoCitable, Persona } from "./personas.ts";

export type Tema = { titulo: string; pregunta: string; por_que: string };
export type Charla = { temas: Tema[]; tu_aporte: string; llevate: string; origen: "claude" | "plantilla" };

// Campos que entran en la charla (los mismos para Claude y la plantilla).
export const CAMPOS_CHARLA = ["p09_reto_profesional", "p11_conexiones_que_buscas", "p22_puede_ayudar", "p22_tema_mentoria"] as const satisfies readonly CampoCitable[];
export const MAX_CAMPO = 120;
export const LLEVATE = "Una idea concreta para tu reto de este trimestre";

// Preguntas de relleno que prometemos quitar: si sale alguna, el texto no vale.
export const GENERICAS = /(a\s+qu[eé]\s+te\s+dedicas|a\s+qu[eé]\s+se\s+dedica|qu[eé]\s+tal\s+(el|tu|su)\s+(trabajo|d[ií]a|semana)|de\s+d[oó]nde\s+eres|qu[eé]\s+estudiaste|h[aá]blame\s+de\s+ti|cu[eé]ntame\s+(algo\s+)?(de|sobre)\s+ti|en\s+qu[eé]\s+trabajas|c[oó]mo\s+te\s+va\s+todo)/iu;

// Frases enteras: corta en fin de frase seguido de mayúscula, en ";" o en salto de línea (no en "arquitecto...)").
export const frases = (texto: string) => String(texto ?? "").split(/(?<=[.!?…])\s+(?=[\p{Lu}¿¡])|[;\n]+/u)
  .map((f) => f.trim().replace(/[.\s]+$/u, "")).filter((f) => f.length >= 8 && /^[\p{L}¿¡«"]/u.test(f));
const sinAcentos = (s: string) => s.toLowerCase().normalize("NFD").replace(/[̀-ͯ]/g, "");
const VACIAS = new Set("de en mi tu su la el lo los las un una unos unas a o y e u que con por para del al se me te le es no si mas muy hay como pero algo alguien tambien esto eso este esta aqui alli ya mis tus sus nos les".split(" "));
export const palabras = (t: string) => new Set(sinAcentos(t).match(/[a-zñ0-9]+/g)?.filter((w) => w.length >= 2 && !VACIAS.has(w)).map((w) => w.replace(/(es|s)$/, "")) ?? []);

// Corta en una palabra entera y marca el corte; con minúscula inicial para que encaje en la frase.
export function cita(f: string, max: number): string {
  let t = f.trim().replace(/[.,;:\s]+$/u, "");
  if (t.length > max) {
    // Mejor una cláusula entera (hasta la última coma) que un corte a media idea.
    const coma = t.slice(0, max).lastIndexOf(",");
    t = coma >= 30 ? t.slice(0, coma) : `${t.slice(0, max - 1).replace(/\s+\S*$/u, "").replace(/[,;:\s]+$/u, "")}…`;
  }
  return /^\p{Lu}(?!\p{Lu})/u.test(t) ? t[0].toLowerCase() + t.slice(1) : t;
}

export const textosDe = (c: Pick<Charla, "temas" | "tu_aporte" | "llevate">) => [...c.temas.flatMap((t) => [t.titulo, t.pregunta, t.por_que]), c.tu_aporte, c.llevate];
/** Un texto se puede enseñar antes del tap: anónimo, sin pregunta de relleno y corto. */
export const textoValido = (t: string, prohibidos: string[], max = MAX_CAMPO) =>
  typeof t === "string" && t.trim().length > 0 && t.length <= max && esAnonimo(t, prohibidos) && !GENERICAS.test(t);

type Molde = { campo: CampoCitable; titulo: string; antes: string; despues?: string; por_que: string };
const MOLDES: Molde[] = [
  { campo: "p09_reto_profesional", titulo: "Su reto de ahora", antes: "Pregúntale cómo está resolviendo esto: «", por_que: "Lo escribió como su reto profesional. Es lo que más le ocupa estos meses." },
  { campo: "p11_conexiones_que_buscas", titulo: "Lo que busca", antes: "Cuéntale tu experiencia con esto que busca: «", por_que: "Es justo lo que vino a buscar. Si no lo tienes tú, quizá conozcas a quien sí." },
  { campo: "p22_tema_mentoria", titulo: "Lo que sabe contar", antes: "Pregúntale qué aprendió en esto: «", por_que: "Es de lo que se ofrece a hablar. Ahí tiene mucho que contarte." },
];
// Si un campo falta o delata, un tema concreto que no depende del perfil (y no es relleno).
const RESERVA: Tema[] = [
  { titulo: "Lo que le trae aquí", pregunta: "Pregúntale qué le gustaría llevarse de este café.", por_que: "Así sabéis desde el principio hacia dónde tirar." },
  { titulo: "Lo próximo", pregunta: "Pregúntale qué quiere tener resuelto antes del verano.", por_que: "Habla de lo que le importa ahora, no de su currículum." },
  { titulo: "Tu reto", pregunta: "Cuéntale tu reto de este trimestre y pídele su mirada.", por_que: "Una mirada de fuera a veces desbloquea lo que llevas semanas pensando." },
];

// "Y gestores que…" o "Pero…": una frase que empieza con nexo se lee como un trozo suelto dentro de «».
const sinNexo = (f: string) => f.replace(/^(y\s+además|además|pero|y|e|o|u)\s+/iu, "");

// `usadas`: citas ya puestas en otro tema. En usuarios reales reto y busca son el mismo texto: sin esto saldría dos veces.
function temaDe(m: Molde, otro: Persona, prohibidos: string[], usadas: Set<string>): Tema | null {
  const hueco = MAX_CAMPO - m.antes.length - 1;
  for (const f of frases(otro.campos[m.campo])) {
    const trozo = cita(sinNexo(f), hueco);
    const clave = [...palabras(trozo)].sort().join(" ");
    if (usadas.has(clave)) continue;
    const pregunta = `${m.antes}${trozo}»`;
    if (textoValido(pregunta, prohibidos)) { usadas.add(clave); return { titulo: m.titulo, pregunta, por_que: m.por_que }; }
  }
  return null;
}

// Lo que yo ofrezco (p22_puede_ayudar, opciones separadas por ";") que encaja con lo que el otro busca o su reto.
function tuAporte(yo: Persona, otro: Persona, prohibidos: string[]): string {
  const busca = palabras(`${otro.campos.p11_conexiones_que_buscas} ${otro.campos.p09_reto_profesional}`);
  const opciones = String(yo.campos.p22_puede_ayudar ?? "").split(/[;\n]+/).map((x) => x.trim()).filter(Boolean);
  const encaja = opciones.filter((o) => [...palabras(o)].some((w) => w.length >= 4 && busca.has(w)));
  const candidatos: string[] = [];
  if (encaja.length) candidatos.push(`Puedes ayudarle con algo que busca: ${encaja.slice(0, 2).map((x) => cita(x, 50)).join(" y ")}.`);
  // Las opciones del alta ya empiezan por "experiencia en…": sin quitarlo saldría "Tu experiencia en «experiencia en…»".
  for (const f of frases(yo.campos.p22_tema_mentoria)) candidatos.push(`Tu experiencia en «${cita(f.replace(/^experiencia\s+(en\s+)?/iu, ""), 70)}» le puede dar otra mirada.`);
  if (opciones.length) candidatos.push(`Puedes ofrecerle esto: ${cita(opciones[0], 60)}.`);
  candidatos.push("Tu mirada desde fuera: a veces es justo lo que falta para desbloquear un reto.");
  return candidatos.find((t) => textoValido(t, prohibidos, 160)) ?? candidatos[candidatos.length - 1];
}

/** Charla sin IA a partir de las propias palabras del otro. Siempre devuelve 3 temas anónimos. */
export function plantillaCharla(yo: Persona, otro: Persona): Charla {
  const prohibidos = identificables(otro, yo);
  const temas: Tema[] = [];
  const usadas = new Set<string>();
  for (const m of MOLDES) {
    const t = temaDe(m, otro, prohibidos, usadas);
    if (t) temas.push(t);
  }
  for (const r of RESERVA) if (temas.length < 3 && !temas.some((t) => t.titulo === r.titulo)) temas.push(r);
  return { temas: temas.slice(0, 3), tu_aporte: tuAporte(yo, otro, prohibidos), llevate: LLEVATE, origen: "plantilla" };
}

/** Deja una charla lista para salir antes del tap: cada texto que falle el filtro se cambia por el de la plantilla. */
export function charlaSegura(c: Charla, plantilla: Charla, prohibidos: string[]): Charla {
  const temas = plantilla.temas.map((p, i) => {
    const t = c.temas?.[i];
    return t && [t.titulo, t.pregunta, t.por_que].every((x) => textoValido(x, prohibidos)) ? t : p;
  });
  const tu_aporte = textoValido(c.tu_aporte, prohibidos, 160) ? c.tu_aporte : plantilla.tu_aporte;
  const llevate = textoValido(c.llevate, prohibidos) ? c.llevate : plantilla.llevate;
  // Si no queda ningún tema de Claude, ya no es "Preparado con Claude".
  return { temas, tu_aporte, llevate, origen: temas.every((t, i) => t === plantilla.temas[i]) ? "plantilla" : c.origen };
}
