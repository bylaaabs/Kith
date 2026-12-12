// Filtro anti-identificación: nada que nombre o describa a alguien antes del tap. Sin dependencias.
// Lo usan el motor (verificador y plantillas), el stub y el servidor sobre TODO lo que sale de una persona candidata
// (del kit, de Nova o usuario real): nombre, empresa, URL, email, teléfono, edad, género y pistas de identidad.
import { nombresEmpresas, type Persona } from "./personas.ts";
import { marcasEdad, marcasGenero, marcasRol, quitarEdad, rolNeutro } from "./genero.ts";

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
// Una sola expresión por lista de términos (sin acentos, sin mayúsculas, palabra completa). La lista fija de empresas del kit
// se compila una vez; las listas de cada pareja se compilan en cada llamada (no se acumulan).
const compilados = new WeakMap<string[], RegExp>();
function compilar(terminos: string[]): RegExp {
  return new RegExp(`(?<![\\p{L}\\p{N}])(${terminos.map(sinAcentos).filter(Boolean).map(escapar).join("|")})(?![\\p{L}\\p{N}])`, "u");
}
function contieneAlguno(texto: string, terminos: string[]): string | undefined {
  if (!terminos.some(Boolean)) return undefined;
  let re = compilados.get(terminos);
  if (!re) { re = compilar(terminos); compilados.set(terminos, re); }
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
  // Universidad o escuela con nombre ("Universidad Politécnica de Madrid", "IESE", "la Complutense"). "La universidad" a secas no delata.
  /\b(?:[Uu]niversi(?:dad|tat|ty)|[Ff]acultad|[Ee]scuela|[Ii]nstituto|[Cc]olegio)[^\S\n]+(?:(?:de|del|de[^\S\n]+la)[^\S\n]+)?\p{Lu}/u,
  /\b(?:business\s+school|escuela\s+de\s+negocios|complutense|polit[eé]cnica\s+de|carlos\s+iii|deusto|comillas|icade|pompeu\s+fabra|aut[oó]noma\s+de\s+(?:madrid|barcelona))\b/iu,
  /\b(?:IESE|ESADE|EADA|INSEAD|UPM|UCM|UC3M|UAM|UPF|UAB|UPV|EOI|ISDI|MIT|LSE|MBA\s+(?:en|por|de)\s+\p{Lu})\b/u,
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

// ---- Lo que se guarda de texto libre de usuarios reales (busca / ofrece / regla / repaso) y luego se cita a otras personas
const URL_G = new RegExp(URL_RE.source, "giu");
const EMAIL_G = new RegExp(EMAIL_RE.source, "gu");
const TITULO = String.raw`CEO|CTO|CFO|COO|CMO|CPO|VP|founder|cofounder|fundador(?:a)?|cofundador(?:a)?|socio|socia|director(?:a)?|gerente|manager|head|lead|responsable|ingenier[oa]|desarrollador(?:a)?|consultor(?:a)?|jefe|jefa|empleado|empleada|trabajo|trabajamos|trabajaba|trabajé|llevo|estoy`;
// Sin la marca "i" para que \p{Lu} sea de verdad mayúscula; el título y la preposición sí son insensibles a la caja.
const EMPRESA_TRAS_TITULO = new RegExp(String.raw`\b((?i:${TITULO}))\s+(?:(?i:en|at|para|by)|@)\s+\p{Lu}[\p{L}&.'’-]*(?:\s+(?:\p{Lu}[\p{L}&.'’-]*|&|y)){0,3}`, "gu");
const EMPRESA_DE = new RegExp(String.raw`\b((?i:CEO|CTO|CFO|COO|CMO|CPO|fundador(?:a)?|cofundador(?:a)?|founder|cofounder|socio|socia))\s+(?i:de)\s+\p{Lu}[\p{L}&.'’-]*(?:\s+(?:\p{Lu}[\p{L}&.'’-]*|&|y)){0,3}`, "gu");
const NOMBRE_PROPIO = /\b(?i:soy|me llamo|mi nombre es|llamadme|llámame)\s+\p{Lu}[\p{L}'’-]+(?:\s+(?:de|del|de la|van|von|y)?\s*\p{Lu}[\p{L}'’-]+){0,3}/gu;
const MAX_TEXTO_LIBRE = 300;

/** Texto libre de una persona real listo para guardarse y citarse: sin URL, email, teléfono, edad, nombre ni empresa. Máx. 300. */
export function limpiarTextoLibre(texto: string, propios: string[] = [], max = MAX_TEXTO_LIBRE): string {
  let t = String(texto ?? "").normalize("NFC");
  t = t.replace(EMAIL_G, " ").replace(URL_G, " ").replace(/(?:^|\s)@\w{2,}/gu, " ");
  t = t.replace(/\+?\d[\d\s().-]{7,}\d/gu, (m) => (m.replace(/\D/g, "").length >= 9 ? " " : m));
  t = t.replace(NOMBRE_PROPIO, " ").replace(EMPRESA_TRAS_TITULO, "$1").replace(EMPRESA_DE, "$1");
  t = quitarEdad(t);
  const sueltos = [...new Set([...propios, ...propios.flatMap((p) => p.split(/\s+/))].map((x) => x.trim()).filter((x) => x.length >= 3 && !SIN_EMPRESA.test(x)))];
  t = ocultar(t, sueltos);
  t = ocultar(t, empresasConocidas());
  t = t.replace(/\s+([,.;:])/gu, "$1").replace(/(?:[,;]\s*){2,}/gu, ", ").replace(/^[\s,;:.\-–—]+/u, "").replace(/\s{2,}/g, " ").trim();
  if (t.length > max) t = t.slice(0, max).replace(/\s+\S*$/u, "").replace(/[,;:\s]+$/u, "");
  return t;
}
function ocultar(texto: string, terminos: string[]): string {
  const lista = terminos.filter(Boolean);
  if (!lista.length) return texto;
  const re = new RegExp(`(?<![\\p{L}\\p{N}])(?:${lista.map(escapar).join("|")})(?![\\p{L}\\p{N}])`, "giu");
  return texto.replace(re, " ");
}

// ---- Cargo que se enseña antes del tap: neutro, sin empresa ni datos de contacto.
/** Cargo sin la empresa: "Ex-Google | Senior PM - Wallapop" -> "Senior PM"; "Product Manager en Cabify" -> "Product Manager". */
export function cargoSinEmpresa(cargo: string): string {
  const trozos = String(cargo ?? "").split("|").map((t) => t.trim()).filter(Boolean);
  // "Ex-Google": un trozo que solo dice dónde estuvo no es un cargo.
  let r = trozos.find((t) => !/^ex[-\s]/i.test(t)) ?? trozos[0] ?? "";
  r = r.replace(/^ex[-\s]+\S+\s*/i, "")
    .replace(/\s*@.*$/u, "")
    .replace(/\s+(?:at|en|in|para|for)\s+(?:(?:la|el|los|las)\s+)?\p{Lu}.*$/u, "")
    .replace(/\s+[-–—·]\s+.*$/u, "")
    .replace(/\s*,.*$/u, "");
  return r.trim();
}

export function rolVisible(rol: string, prohibidos: string[], sector = ""): string {
  let r = cargoSinEmpresa(String(rol ?? "").trim());
  for (const t of prohibidos) r = r.replace(new RegExp(`\\s*(?:\\b(?:en|@|at|de|para|por)\\s+)?(?<![\\p{L}\\p{N}])${escapar(t)}(?![\\p{L}\\p{N}]).*$`, "iu"), "").trim();
  r = rolNeutro(r.replace(/[\s,;:@-]+$/u, ""));
  const cae = !r || marcasRol(r).length > 0 || problemas(r, prohibidos).some((p) => !p.startsWith("género"));
  if (!cae) return r;
  const s = problemas(sector, prohibidos).length === 0 ? sector.trim() : "";
  return s ? `Profesional de ${s[0].toLowerCase()}${s.slice(1)}` : "Profesional";
}

const NIVELES = /^(junior|intermedio|mid|senior|sénior|mánager|manager|c-level|director\/a|fundador\/a|lead|staff|principal|becario\/a|prácticas)$/iu;
/** Nivel o seniority: solo valores conocidos (nunca edad). */
export const nivelVisible = (nivel: string) => (NIVELES.test(String(nivel ?? "").trim()) ? String(nivel).trim() : "");
