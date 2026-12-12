// Datos visuales de una propuesta: encaje en cada sentido (0-100) y etiquetas cortas de lo que se aportan.
// Sin dependencias ni llamadas a Claude: las etiquetas salen de la caché del motor (server/agents/cache/etiquetas.json,
// hechas una vez con Claude) y, para los usuarios de la app, de unas palabras clave.
import { readFileSync } from "node:fs";
import { fileURLToPath } from "node:url";
import path from "node:path";

type Item = { etiqueta: string; prioridad?: number };
export type Etiquetado = { busca: Item[]; ofrece: Item[] };

// Taxonomía de server/agents/etiquetas.ts con nombres de chip (máx. 3 palabras).
export const CORTA: Record<string, string> = {
  mentoria: "Mentoría", empleo: "Trabajo", talento: "Contratar talento", entrevistas: "Preparar entrevistas",
  revisar_cv: "Revisar tu CV", presentaciones: "Contactos", inversion: "Inversión", asesoria_startup: "Asesorar startup",
  clientes: "Clientes", partners: "Partners", cofundador: "Cofundador/a", cambio_sector: "Cambiar de sector",
  mudanza: "Cambiar de ciudad", internacional: "Experiencia internacional", conocer_ciudad: "Gente de aquí",
  aprender_sector: "Aprender del sector", liderazgo: "Liderar equipos", pares: "Alguien como tú",
  mirada_fresca: "Mirada fresca", visibilidad: "Visibilidad",
  dom_tecnologia: "Tecnología", dom_datos_ia: "Datos e IA", dom_producto: "Producto", dom_diseno: "Diseño y UX",
  dom_marketing: "Marketing", dom_ventas: "Ventas", dom_finanzas: "Finanzas", dom_legal: "Derecho",
  dom_rrhh: "Personas y RR. HH.", dom_salud: "Salud", dom_educacion: "Educación", dom_industria: "Industria y energía",
  dom_logistica: "Logística", dom_turismo: "Turismo", dom_cultura: "Cultura y medios", dom_inmobiliaria: "Inmobiliaria",
  dom_agro: "Agroalimentación", dom_ciencia: "Investigación", dom_publico: "Sector público", dom_retail: "Retail y moda",
};

// Palabras clave mínimas para usuarios de la app (sin etiquetas en caché).
const CLAVES: [string, RegExp][] = [
  ["mentoria", /mentor|consejo|orient/], ["empleo", /trabajo|empleo|encargo/], ["talento", /contratar|fichar|talento/],
  ["presentaciones", /contacto|presentar|intro/], ["inversion", /inversi|ronda|financ/], ["clientes", /cliente|vender/],
  ["cofundador", /cofundador|soci[oa]/], ["liderazgo", /liderar|equipo|manager/], ["asesoria_startup", /startup|emprend/],
  ["dom_tecnologia", /desarroll|ingenier|software|program/], ["dom_datos_ia", /datos|\bdata\b|\bia\b|machine learning/],
  ["dom_producto", /producto|product/], ["dom_diseno", /dise|\bux\b/], ["dom_marketing", /marketing|growth|marca/],
  ["dom_ventas", /ventas|comercial/], ["dom_finanzas", /finanz|fintech|banca/], ["dom_logistica", /logistic|operaciones/],
];

const norm = (s: string) => s.toLowerCase().normalize("NFD").replace(/[̀-ͯ]/g, "");
export function etiquetarTexto(busca: string[], ofrece: string[]): Etiquetado {
  const de = (t: string[]) => CLAVES.filter(([, re]) => re.test(norm(t.join(" ")))).map(([etiqueta]) => ({ etiqueta, prioridad: 2 }));
  return { busca: de(busca), ofrece: de(ofrece) };
}

const RUTA = path.join(process.env.KITH_CACHE_DIR ?? fileURLToPath(new URL("../agents/cache", import.meta.url)), "etiquetas.json");
let cache: Record<string, Etiquetado> | null = null;
export function etiquetasEnCache(id: string): Etiquetado | undefined {
  if (!cache) {
    try { cache = JSON.parse(readFileSync(RUTA, "utf8")); } catch { cache = {}; }
  }
  return cache![id];
}

const porPrioridad = (xs: Item[]) => [...xs].sort((x, y) => (y.prioridad ?? 1) - (x.prioridad ?? 1)).map((i) => i.etiqueta);

// Lo que `de` busca y `para` ofrece; si no cruza nada, lo más fuerte que ofrece `para`.
function cruce(de: Etiquetado, para: Etiquetado, max = 3): string[] {
  const ofrece = new Set(para.ofrece.map((i) => i.etiqueta));
  const comunes = porPrioridad(de.busca).filter((e) => ofrece.has(e));
  const relleno = porPrioridad(para.ofrece).filter((e) => !comunes.includes(e));
  const lista = comunes.length >= 2 ? comunes : [...comunes, ...relleno];
  return [...new Set(lista.filter((e) => CORTA[e]).map((e) => CORTA[e]))].slice(0, max);
}

// Nunca vacío: si no hay etiquetas que cruzar, lo que aporta cualquier conversación con alguien de fuera.
const RELLENO = "Mirada fresca";
export function aportes(yo: Etiquetado, otro: Etiquetado) {
  const lleno = (xs: string[]) => (xs.length ? xs : [RELLENO]);
  return { te_aporta: lleno(cruce(yo, otro)), le_aportas: lleno(cruce(otro, yo)) };
}

// Encaje de un lado (0-100) cuando el motor no lo dio (propuestas antiguas, pares de evento, textos en caché sin
// puntuación por lado): lo que `de` busca y `para` ofrece, mezclado con la puntuación del par si la hay.
export function encajeEstimado(de: Etiquetado, para: Etiquetado, par?: number): number {
  const ofrece = new Set(para.ofrece.map((i) => i.etiqueta));
  const comunes = de.busca.filter((i) => ofrece.has(i.etiqueta)).length;
  const porEtiquetas = Math.min(92, 46 + 14 * Math.min(comunes, 3) + 2 * Math.min(para.ofrece.length, 4));
  return Math.round(par === undefined ? porEtiquetas : 0.6 * par + 0.4 * porEtiquetas);
}

// Puntuación de un lado del motor -> 0-100. Escalas: stub, puntos de la preselección (0-~15); plantilla [0,1]; Claude 1-5.
export function aPorcentaje(x: number | null | undefined, fuente?: string): number | undefined {
  if (x === null || x === undefined || !Number.isFinite(x)) return undefined;
  const r = fuente === "stub" ? 1 - Math.exp(-x / 5) : fuente === "claude" || x > 1 ? (x - 1) / 4 : x;
  return Math.round(Math.min(1, Math.max(0, r)) * 100);
}
