// Filtro anti-identificación: nada que nombre o describa a alguien antes del tap. Sin dependencias.
// Lo usan el motor (verificador y plantillas), el stub y el servidor sobre TODO lo que sale de una persona candidata
// (del kit, de Nova o usuario real): nombre, empresa, URL, email, teléfono, edad, género y pistas de identidad.
import { nombresEmpresas, type Persona } from "./personas.ts";
import { marcasEdad, marcasGenero } from "./genero.ts";

export { rolNeutro, marcasRol, marcasGenero, marcasEdad } from "./genero.ts";

// "Por cuenta propia" figura como empresa en el historial del kit: no es un nombre que ocultar.
const SIN_EMPRESA = /^(por cuenta propia|aut[oó]nom[oa]|freelance|sin empresa|ninguna|desemplead[oa]|en paro)$/i;
const PARTICULAS = new Set(["del", "los", "las", "van", "von", "der", "dos", "san", "mac"]);

// Nombre y apellidos de las dos personas y sus empresas (actual e historial).
export function identificables(...ps: Persona[]): string[] {
  const t = ps.flatMap((p) => [
    ...p.nombre.split(/\s+/).filter((w, i) => i === 0 || !PARTICULAS.has(w.toLowerCase())),
    ...p.historial.map((h) => h.empresa), p.empresaActual?.empresa ?? "",
  ]);
  return [...new Set(t.map((x) => x.trim().replace(/[.,;]$/, "")).filter((x) => x.length >= 3 && !SIN_EMPRESA.test(x)))];
}

const sinAcentos = (s: string) => s.normalize("NFD").replace(/[̀-ͯ]/g, "").toLowerCase();
const escapar = (s: string) => s.replace(/[.*+?^${}()|[\]\\]/g, "\\$&");
const compilados = new Map<string, RegExp>();
// Una sola expresión por lista de términos (sin acentos, sin mayúsculas, palabra completa).
function contieneAlguno(texto: string, terminos: string[]): string | undefined {
  const lista = terminos.map(sinAcentos).filter(Boolean);
  if (!lista.length) return undefined;
  const clave = lista.join("|");
  let re = compilados.get(clave);
  if (!re) {
    re = new RegExp(`(?<![\\p{L}\\p{N}])(${lista.map(escapar).join("|")})(?![\\p{L}\\p{N}])`, "u");
    compilados.set(clave, re);
  }
  return sinAcentos(texto).match(re)?.[1];
}

// ---- Patrones de datos de contacto y pistas de identidad
const URL_RE = /\b(?:https?:\/\/|www\.)\S+|\b[\w-]+\.(?:com|es|io|net|org|co|app|ai|eu|dev|me|ly|cat|info|xyz)\b(?:\/\S*)?/iu;
const EMAIL_RE = /[\w.+-]+@[\w-]+(?:\.[\w-]+)+/u;
const ARROBA_RE = /(?:^|\s)@\w{2,}/u;
const TELEFONO_RE = /(?<![\d])(?:\+?\d[\d\s().-]{7,}\d)(?![\d])/u;
const PISTAS_RE = [
  /empresas?\s+objetivo/iu, /confianza\s+en\s+com[uú]n/iu, /\bya\s+(os|se)\s+conoc/iu, /\bcoincid(?:ieron|isteis|ido|ís)\s+en\b/iu,
  /\btrabaja\s+en\s+\p{Lu}/u, /\(P\d+\)/u, /\bP26\b/u,
];
const tieneTelefono = (t: string) => (t.match(TELEFONO_RE)?.[0].replace(/\D/g, "").length ?? 0) >= 9 || /\+\d{2}\s?\d/.test(t);

/** Qué delata el texto antes del tap (lista vacía = anónimo). */
export function problemas(texto: string, prohibidos: string[] = []): string[] {
  const p: string[] = [];
  const nombre = contieneAlguno(texto, prohibidos);
  if (nombre) p.push(`nombre o empresa: ${nombre}`);
  const conocida = contieneAlguno(texto, empresasConocidas());
  if (conocida) p.push(`empresa: ${conocida}`);
  if (URL_RE.test(texto)) p.push("url");
  if (EMAIL_RE.test(texto) || ARROBA_RE.test(texto)) p.push("email");
  if (tieneTelefono(texto)) p.push("teléfono");
  for (const re of PISTAS_RE) if (re.test(texto)) p.push("pista de identidad");
  p.push(...marcasEdad(texto).map((x) => `edad: ${x}`), ...marcasGenero(texto).map((x) => `género: ${x}`));
  return p;
}
export const esAnonimo = (texto: string, prohibidos: string[]) => problemas(texto, prohibidos).length === 0;

// Campos que cuentan una biografía: no se citan antes del tap (cargo y trayectoria ya salen neutros en la ficha).
export const CAMPOS_PRIVADOS = new Set(["trayectoria", "rol_actual"]);

// Empresas de todo el kit: ninguna sale antes del tap, sea de quien sea.
let empresasKit: string[] | null = null;
export function empresasConocidas(): string[] {
  return (empresasKit ??= nombresEmpresas().filter((n) => n.length >= 4));
}

const FRASES_RE = /(?<=[.!?]["»]?\.?)\s+(?=[\p{Lu}¿¡])/u;
/**
 * Texto visible de un porqué/pregunta: conserva las frases anónimas. Una frase "Buscas…: «cita»" pierde la cita si
 * la cita delata; cualquier otra frase con problemas se descarta. "" si no queda nada utilizable.
 */
export function depurar(texto: string, prohibidos: string[]): string {
  const buenas = texto.split(FRASES_RE).map((f) => f.trim()).filter(Boolean).map((f) => {
    if (esAnonimo(f, prohibidos)) return f;
    if (!/^Buscas\b/.test(f)) return "";
    const sin = f.replace(/:?\s*«[^»]*»\.?/gu, (c) => (esAnonimo(c, prohibidos) ? c : "")).replace(/[:\s]+$/, "");
    return esAnonimo(sin, prohibidos) ? `${sin.replace(/\.$/, "")}.` : "";
  }).filter(Boolean);
  const limpio = buenas.join(" ").trim();
  return limpio.length >= 15 ? limpio : "";
}
