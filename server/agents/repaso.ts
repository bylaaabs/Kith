// Repaso semanal ("¿Sigue valiendo lo que buscas?"): qué hacer con lo que la persona dice.
// Sin dependencias: lo usan el stub del servidor (DEMO=1, sin Claude) y el motor real cuando Claude no está.
// Con Claude, server/agents/index.ts (interpretarRepaso) decide lo mismo entendiendo la intención.

export type AccionRepaso = "sigue" | "anade" | "sustituye";
export type ResultadoRepaso = { accion: AccionRepaso; busca: string[] };

export const MAX_BUSCA = 3;

const sinTildes = (t: string) => t.normalize("NFD").replace(/[̀-ͯ]/g, "").toLowerCase();
const palabras = (t: string) => sinTildes(t).replace(/[^a-z0-9ñ\s]/g, " ").split(/\s+/).filter(Boolean);

// Respuestas que solo dicen "sí, sigue igual": no son algo que buscar.
const AFIRMACIONES = new Set([
  "si", "sip", "vale", "ok", "okay", "claro", "correcto", "exacto", "eso", "igual", "mismo", "lo", "sigue", "siguen",
  "valiendo", "vale", "todo", "nada", "sin", "cambios", "cambio", "de", "momento", "por", "ahora", "mas", "menos",
  "perfecto", "bien", "yes", "sigo", "buscando", "busco", "que", "el", "la", "las", "los", "y", "asi", "tal", "cual",
  "totalmente", "sigues", "es", "esta", "estoy", "con", "le", "lo", "mismo", "misma", "no", "ha", "cambiado",
]);

/** "Sí, sigue valiendo", "todo igual", "nada ha cambiado"…: confirma lo que ya busca. */
export function esAfirmacion(texto: string): boolean {
  const p = palabras(texto);
  if (!p.length || p.length > 8) return false;
  // "no" a secas o "ya no" cambia el sentido: no es una afirmación.
  if (p[0] === "no" || p.includes("ya")) return false;
  return p.every((x) => AFIRMACIONES.has(x));
}

const PREFIJOS = /^(?:(?:pues|bueno|mira|vale|si|no|ya no busco[^,.;]*[,.;]\s*|ahora(?: mismo)?|tambien|ademas|lo que|y)\b\s*,?\s*)*(?:busco|necesito|quiero|me interesa|me gustaria|estoy buscando|ando buscando|me vendria bien|me ayudaria)?\b\s*(?:conocer a |conocer |hablar con |encontrar a |encontrar )?/i;

/** Lo que de verdad busca, sin muletillas delante. */
export function nucleo(texto: string): string {
  const t = texto.normalize("NFC").trim().replace(/\s+/g, " ");
  const sinPrefijo = sinTildes(t).match(PREFIJOS)?.[0].length ?? 0;
  const resto = t.slice(sinPrefijo).replace(/^[\s,.;:]+|[\s,.;:]+$/g, "");
  return resto ? resto.charAt(0).toUpperCase() + resto.slice(1) : "";
}

/** Una frase con contenido: al menos 2 palabras y 10 letras (no "mira", "eso" ni restos tras quitar un enlace). */
export const tieneContenido = (t: string) => palabras(t).length >= 2 && t.replace(/[^\p{L}\p{N}]/gu, "").length >= 10;

const igual = (a: string, b: string) => palabras(a).join(" ") === palabras(b).join(" ");

/**
 * Sin Claude: "sí / todo igual" deja lo que hay; "ya no…" o "ahora busco…" con algo nuevo lo sustituye;
 * cualquier otra frase con contenido se añade la primera (sin duplicados, máximo 3).
 * Devuelve null si no hay nada que entender (la frase es muy corta).
 */
export function repasoGuion(texto: string, actual: string[]): ResultadoRepaso | null {
  if (esAfirmacion(texto)) return { accion: "sigue", busca: actual };
  const nuevo = nucleo(texto);
  if (!tieneContenido(nuevo)) return null;
  return aplicar(/\bya no\b|\ben vez de\b|\bcambi(o|a|ar)\b|\bolvida\b/.test(sinTildes(texto)) ? "sustituye" : "anade", [nuevo], actual);
}

/** Aplica una decisión (del guion o de Claude) sobre la lista actual: sin duplicados ni fragmentos, máximo 3. */
export function aplicar(accion: AccionRepaso, nuevos: string[], actual: string[]): ResultadoRepaso {
  if (accion === "sigue") return { accion, busca: actual };
  const validos = nuevos.map((t) => t.trim()).filter(tieneContenido);
  if (!validos.length) return { accion: "sigue", busca: actual };
  const base = accion === "sustituye" ? validos : [...validos, ...actual];
  const busca: string[] = [];
  for (const t of base) if (!busca.some((b) => igual(b, t))) busca.push(t);
  const final = busca.slice(0, MAX_BUSCA);
  return { accion: final.length === actual.length && final.every((t, i) => igual(t, actual[i])) ? "sigue" : accion, busca: final };
}
