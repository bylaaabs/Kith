// Nova Recruiter en el centro del matching.
//
// 1. Lo que busca cada persona (P11, texto libre) lo estructura el agente de búsqueda de Nova
//    (agent_search_criteria): roles, seniority, ubicaciones, sectores, empresas. Es la misma
//    interpretación con la que Nova encuentra talento en 800M de perfiles.
// 2. encajeNova(A, B) mide cuánto encaja B con esos criterios de A. Entra en s(A←B) con peso
//    CONFIG.pesoNova (puntuacion.ts), así que Nova decide a quién se propone, no solo lo adorna.
// 3. "La persona que falta": si nadie de la comunidad pasa τ para alguien, se busca fuera con
//    search_execute (buscarFuera) y se sugiere invitarla.
//
// Los criterios salen del texto anonimizado del kit, así que cache/nova-criterios.json se versiona
// (base del modo demo). Los perfiles reales que devuelve search_execute son datos de Nova sin
// anonimizar: van a estado/ (sin versionar); cache/nova-fuera-demo.json son inventados.
import type { Persona } from "./personas.ts";
import { leerJSON, escribirJSON, rutaCache, rutaEstado } from "./comun.ts";
import { destino } from "./objetivo.ts";
import { haySesionNova } from "../nova/sesion.ts";

export type CriteriosNova = {
  roles: string[];
  seniority: string[];
  ubicaciones: string[];
  sectores: string[];
  empresas: string[];
  claves: string[];
  fuente: "nova" | "reglas";
  searchId?: number;
  texto?: string; // lo que buscaba la persona cuando se pidieron (usuarios reales)
};

// --- Normalizar la respuesta del agente de Nova --------------------------------------------
// La forma exacta de `criteria` puede cambiar: se recorre entera y cada texto se clasifica por la
// ruta de claves donde aparece. Lo que no se reconoce va a `claves`.
const IGNORAR = /searchname|^id$|ids?$|weight|operator|mode|type|boolean|required|exclude|negat/i;
// Valores de enumerado del esquema de Nova (prioridad, periodo, nivel de idioma): no son criterios.
const ENUM_NOVA = /^(MUST|SHOULD|NICE_TO_HAVE|CURRENT|PAST|ANY|NONE|[A-Z]+(_[A-Z0-9]+)+)$/;
const CLASES: [keyof Omit<CriteriosNova, "fuente" | "searchId">, RegExp][] = [
  ["seniority", /senior|level|nivel|experience/i],
  ["ubicaciones", /locat|city|cities|country|region|ubicac/i],
  ["sectores", /industr|sector/i],
  ["empresas", /compan|employer|organi/i],
  ["roles", /role|title|job|position|function|puesto/i],
];

export function normalizarCriterios(raw: unknown, searchId?: number): CriteriosNova {
  const c: CriteriosNova = { roles: [], seniority: [], ubicaciones: [], sectores: [], empresas: [], claves: [], fuente: "nova", searchId };
  const visitar = (v: unknown, ruta: string[]) => {
    if (v == null || typeof v === "boolean" || typeof v === "number") return;
    if (typeof v === "string") {
      const t = v.trim();
      // Valores de enum de Nova ("CURRENT_AND_PAST", "ANY"...) no son criterios.
      if (!t || t.length > 80 || ENUM_NOVA.test(t)) return;
      const r = ruta.join(".");
      const clase = CLASES.find(([, re]) => re.test(r))?.[0] ?? "claves";
      if (!c[clase].includes(t)) c[clase].push(t);
      return;
    }
    if (Array.isArray(v)) return v.forEach((x) => visitar(x, ruta));
    for (const [k, x] of Object.entries(v as Record<string, unknown>)) {
      if (IGNORAR.test(k) && typeof x !== "object") continue;
      // {value: "..."} y {name: "..."} heredan la ruta del padre.
      visitar(x, /^(value|name|label|values|items|include|included)$/i.test(k) ? ruta : [...ruta, k]);
    }
  };
  visitar(raw, []);
  return c;
}

// --- Sin Nova: mismos criterios, sacados con reglas del texto (modo demo / sin sesión) -------
const CIUDADES = ["Madrid", "Barcelona", "Valencia", "Sevilla", "Bilbao", "Málaga", "Zaragoza", "Granada", "Andalucía", "España", "remoto"];
const NIVELES: [RegExp, string][] = [
  [/\b(junior|júnior|primer empleo|empezando|recién)/i, "junior"],
  [/\b(senior|sénior|experiencia|veteran|con años)/i, "senior"],
  [/\b(responsable|manager|mánager|lead|jef[ae])/i, "manager"],
  [/\b(director|directora|head|vp|ceo|cto|cfo|socio|socia|fundador)/i, "director"],
];
// Roles frecuentes en el kit (P11): raíz → rol.
// Siempre desde el inicio de palabra: "candidatos" no es "datos" ni "mi producto" es buscar un PM.
const ROLES: [RegExp, string][] = [
  [/\barquitect/i, "arquitecto"], [/\bproject manager|\bjef[ae] de proyecto/i, "project manager"],
  [/\bdesarroll|\bdeveloper|\bingenier[oa] de software|\bbackend|\bfrontend/i, "desarrollador"],
  [/\bdiseñ|\bux\b|\bui\b/i, "diseñador"], [/\bproduct manager|\bpms?\b|\b(gente|alguien|persona|responsable|head|equipo|director[a]?)\s+de\s+producto\b/i, "product manager"],
  [/\brecruiter|\breclut|\bselección\b|\brrhh\b|\brecursos humanos|\btalento\b/i, "recursos humanos"],
  [/\binvers|\bbusiness angel|\bvc\b|\bcapital riesgo/i, "inversor"], [/\babogad|\bjurídic|\blegal\b/i, "abogado"],
  [/\bmédic|\benfermer|\bsanitari|\bclínic/i, "sanitario"], [/\bperiodist|\bcomunicaci/i, "comunicación"],
  [/\bmarketing\b|\bgrowth\b|\bredes sociales/i, "marketing"], [/\bventas\b|\bcomercial|\bsales\b/i, "ventas"],
  [/\bdatos?\b|\bdata\b|\banalista/i, "datos"], [/\bprofesor|\bdocente|\beduca/i, "educación"],
  // Quien quiere levantar una ronda busca a quien ya la ha levantado.
  [/\bfundador|\bemprendedor|\bstartups?\b|\bronda\b|\bseed\b/i, "fundador"], [/\binvestigador|\bcientífic/i, "investigador"],
  [/\bentrevistador|\bhiring manager/i, "entrevistador"], [/\bconsultor/i, "consultor"],
];

export function criteriosReglas(p: Persona): CriteriosNova {
  const t = destino(p.campos.p11_conexiones_que_buscas ?? "");
  const roles = ROLES.filter(([re]) => re.test(t)).map(([, r]) => r);
  const seniority = NIVELES.filter(([re]) => re.test(t)).map(([, n]) => n);
  const ubicaciones = CIUDADES.filter((c) => new RegExp(`\\b${c}\\b`, "i").test(t));
  return { roles, seniority, ubicaciones, sectores: [], empresas: [], claves: [], fuente: "reglas" };
}

// --- Caché de criterios -------------------------------------------------------------------
const RUTA = () => rutaCache("nova-criterios.json");
let tabla: Record<string, CriteriosNova> | null = null;
export const tablaCriterios = () => (tabla ??= leerJSON<Record<string, CriteriosNova>>(RUTA(), {}));
export function guardarCriterios(id: string, c: CriteriosNova) {
  tablaCriterios()[id] = c;
  escribirJSON(RUTA(), tablaCriterios());
}
export function _reiniciarCache() { tabla = null; tablaU = null; }

// Usuarios reales (U…): sus criterios van a estado/ (sin versionar), no a cache/.
const RUTA_U = () => rutaEstado("nova-criterios-usuarios.json");
let tablaU: Record<string, CriteriosNova> | null = null;
const tablaUsuarios = () => (tablaU ??= leerJSON<Record<string, CriteriosNova>>(RUTA_U(), {}));

const vacios = (c: CriteriosNova) => !c.roles.length && !c.ubicaciones.length && !c.sectores.length && !c.seniority.length && !c.empresas.length;
// Limpia en lectura las cachés generadas antes del filtro de enumerados.
const limpiar = (c: CriteriosNova): CriteriosNova => {
  const f = (xs: string[] = []) => xs.filter((x) => !ENUM_NOVA.test(x));
  return { ...c, roles: f(c.roles), seniority: f(c.seniority), ubicaciones: f(c.ubicaciones), sectores: f(c.sectores), empresas: f(c.empresas), claves: f(c.claves) };
};
export function criteriosDe(p: Persona): CriteriosNova {
  const guardado = tablaCriterios()[p.id] ?? tablaUsuarios()[p.id];
  const c = guardado && limpiar(guardado);
  // Si Nova no sacó nada útil de su texto, mejor las reglas que no contar.
  return c && !vacios(c) ? c : criteriosReglas(p);
}

// Al darse de alta: se pide a Nova en segundo plano (4-24 s). Mientras llega, cuentan las reglas;
// la siguiente tirada ya usa los criterios de Nova.
// Clave = id + texto: si el usuario cambia lo que busca se vuelve a pedir. Tras un fallo se espera
// REINTENTO_MS (la comunidad se recalcula en cada petición y no debe martillear a Nova si está caído).
const REINTENTO_MS = 5 * 60_000;
const pedidos = new Map<string, number>(); // clave -> cuándo se pidió
export function _reiniciarPedidos() { pedidos.clear(); }
export function pedirCriterios(p: Persona, pedir: (texto: string) => Promise<CriteriosNova> = criteriosDesdeNova): void {
  const texto = p.campos.p11_conexiones_que_buscas?.trim();
  if (!texto || !hayNova() || tablaCriterios()[p.id]) return;
  const guardado = tablaUsuarios()[p.id];
  if (guardado && guardado.texto === texto) return;
  const clave = `${p.id}|${texto}`;
  const antes = pedidos.get(clave);
  if (antes !== undefined && Date.now() - antes < REINTENTO_MS) return;
  pedidos.set(clave, Date.now());
  pedir(texto)
    .then((c) => { tablaUsuarios()[p.id] = { ...c, texto }; escribirJSON(RUTA_U(), tablaUsuarios()); console.error(`[nova] criterios de ${p.id}: ${c.roles.slice(0, 3).join(", ")}`); })
    .catch((e) => console.error(`[nova] sin criterios para ${p.id}: ${(e as Error).message.slice(0, 120)}`));
}

// --- Encaje de B con los criterios de A ----------------------------------------------------
const norm = (s: string) => s.normalize("NFD").replace(/\p{M}/gu, "").toLowerCase();
// Siglas de cargo (CTO, CFO…): cortas pero dicen mucho; se comparan enteras.
const SIGLAS = new Set(["ceo", "cto", "cfo", "cpo", "cmo", "cio", "coo", "cso", "cro", "msl", "vp", "pm", "ux", "ui", "qa", "sre"]);
const palabras = (s: string) => norm(s).split(/[^a-z0-9]+/).filter((w) => w.length > 3 || SIGLAS.has(w));
// Raíz de 7 letras: "arquitecta"/"arquitecto", "product"/"producto", pero no "producto"/"producción".
const raiz = (w: string) => w.slice(0, 7);
// Palabras de cargo que no dicen de qué es: "product manager" no encaja con "store manager".
const GENERICAS = new Set(["manager", "mánager", "director", "directora", "senior", "junior", "head", "lead", "jefe", "jefa", "responsable", "gerente", "engineer", "officer", "chief", "specialist"]);
const distintivas = (s: string) => { const ps = palabras(s); const d = ps.filter((w) => !GENERICAS.has(w)); return d.length ? d : ps; };

function nivelPersona(s: string): string {
  if (/junior|estudiante/i.test(s)) return "junior";
  if (/intermedio/i.test(s)) return "mid";
  if (/m[aá]nager/i.test(s)) return "manager";
  if (/director|c-level/i.test(s)) return "director";
  return "senior";
}
const NIVEL_NOVA: [RegExp, string[]][] = [
  [/junior|entry|intern|trainee|pr[aá]ctic/i, ["junior"]],
  [/mid|intermedi|associate/i, ["mid", "senior"]],
  [/senior|s[eé]nior|experienced/i, ["senior", "manager"]],
  [/manager|lead|responsable|head|jef/i, ["manager", "director"]],
  [/director|vp|chief|c-level|cxo|executive|owner|partner|founder|socio/i, ["director"]],
];
const nivelesAceptados = (crit: string[]) => new Set(crit.flatMap((s) => NIVEL_NOVA.filter(([re]) => re.test(s)).flatMap(([, n]) => n)));

export type Encaje = { e: number; motivos: string[]; dimensiones: number };

// e ∈ [0,1] sobre las dimensiones que Nova rellenó. Sin criterios útiles: dimensiones = 0 y no cuenta.
export function encajeNova(c: CriteriosNova, B: Persona): Encaje {
  const textoB = [B.campos.rol_actual, B.empresaActual?.puesto, B.area, B.sector, B.campos.trayectoria, B.campos.p22_puede_ayudar, ...B.historial.map((h) => h.puesto)].filter(Boolean).join(" ");
  const raicesB = new Set(palabras(textoB).map(raiz));
  const motivos: string[] = [];
  let peso = 0, total = 0, n = 0;
  const dim = (w: number, ok: number, motivo?: string) => { peso += w; n++; total += w * ok; if (ok > 0 && motivo) motivos.push(motivo); };

  if (c.roles.length) {
    // Un rol encaja si comparte alguna palabra significativa con lo que es o ha sido B.
    const hit = c.roles.find((r) => distintivas(r).some((w) => raicesB.has(raiz(w))));
    dim(0.5, hit ? 1 : 0, hit ? `rol: ${hit}` : undefined);
  }
  if (c.sectores.length) {
    const hit = c.sectores.find((s) => palabras(s).some((w) => raicesB.has(raiz(w))));
    dim(0.2, hit ? 1 : 0, hit ? `sector: ${hit}` : undefined);
  }
  if (c.seniority.length) {
    const ok = nivelesAceptados(c.seniority);
    if (ok.size) dim(0.15, ok.has(nivelPersona(B.seniority)) ? 1 : 0, ok.has(nivelPersona(B.seniority)) ? `nivel: ${B.seniority}` : undefined);
  }
  if (c.ubicaciones.length) {
    const u = c.ubicaciones.map(norm);
    const remoto = u.some((x) => /remot|spain|espana/.test(x));
    // Sin ciudad no hay acierto: norm("") está dentro de cualquier texto.
    const cb = norm(B.ciudad ?? "").trim();
    const hit = remoto || (!!cb && u.some((x) => !!x && (x.includes(cb) || cb.includes(x))));
    dim(0.15, hit ? 1 : 0.3, hit ? `ubicación: ${B.ciudad}` : undefined);
  }
  if (c.empresas.length) {
    const emp = norm(B.empresaActual?.empresa ?? "");
    const hit = emp && c.empresas.some((x) => norm(x) === emp);
    if (hit) { total += 0.2; motivos.push(`empresa: ${B.empresaActual?.empresa}`); }
  }
  if (!peso) return { e: 0, motivos: [], dimensiones: 0 };
  return { e: Math.min(1, Math.round((total / peso) * 1000) / 1000), motivos, dimensiones: n };
}

// --- Nova en vivo (generar-nova.ts y "la persona que falta") --------------------------------
// Nova y Claude son independientes: con sesión de Nova guardada se usa Nova aunque no haya clave de Claude.
// DEMO=1 o KITH_NOVA=0 la apagan.
export const hayNova = () => process.env.DEMO !== "1" && process.env.KITH_NOVA !== "0" && haySesionNova();

export async function criteriosDesdeNova(texto: string): Promise<CriteriosNova> {
  const { conectar, llamar } = await import("../nova/cliente.ts");
  const cliente = await conectar({ interactivo: false });
  try {
    type R = { criteria: unknown; searchId: number };
    let r: R;
    r = await llamar<R>(cliente, "agent_search_criteria", { message: texto }, { timeoutMs: 60_000, reintentos: 2 });
    if (!r.criteria) throw new Error("Nova no devolvió criterios");
    // Respuesta en bruto (sale de texto anonimizado) para revisar el normalizador si Nova cambia la forma.
    const ruta = rutaEstado("nova-crudo.json");
    escribirJSON(ruta, [{ texto, criteria: r.criteria }, ...leerJSON<unknown[]>(ruta, [])].slice(0, 10));
    return normalizarCriterios(r.criteria, r.searchId);
  } finally {
    await cliente.close().catch(() => {});
  }
}

export type Invitable = { profileId: string; nombre: string; cargo: string; empresa: string | null; ciudad: string; encaje: number | null; url?: string; fuente: "nova" | "demo" };

// Para alguien sin pareja en la comunidad: perfiles de Nova que encajan con lo que busca.
// Tarda ~2 min (search_execute): se lanza en segundo plano y se guarda en estado/nova-fuera.json.
export async function personaQueFalta(p: Persona, opts: { enVivo?: boolean } = {}): Promise<Invitable[]> {
  const guardado = leerJSON<Record<string, Invitable[]>>(rutaEstado("nova-fuera.json"), {});
  if (guardado[p.id]) return guardado[p.id];
  const demo = (): Invitable[] => []; // nada inventado: sin Nova no hay "persona que falta"
  if (!opts.enVivo || !hayNova()) return demo();
  try {
    const { conectar } = await import("../nova/cliente.ts");
    const { buscarFuera } = await import("../nova/buscar.ts");
    const cliente = await conectar({ interactivo: false });
    try {
      const r = await buscarFuera(cliente, p.campos.p11_conexiones_que_buscas, 3, 50);
      const lista = r.perfiles.map((n): Invitable => ({ profileId: n.profileId, nombre: n.nombre, cargo: n.cargo || n.titular, empresa: n.empresa, ciudad: n.ciudad, encaje: n.encaje, url: n.url, fuente: "nova" }));
      escribirJSON(rutaEstado("nova-fuera.json"), { ...guardado, [p.id]: lista });
      return lista;
    } finally {
      await cliente.close().catch(() => {});
    }
  } catch (e) {
    console.error(`[nova] persona que falta sin Nova (${(e as Error).message})`);
    return demo();
  }
}
