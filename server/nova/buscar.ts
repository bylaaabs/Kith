// "La persona que falta": busca fuera de la sala, en los perfiles de Nova Recruiter.
// Flujo de Nova: agent_search_criteria (texto -> criterios) -> search_update (guardar) -> search_execute.
// Buscar no gasta créditos de contacto, pero cada search_execute cuenta como una ejecución.
import type { Client } from "@modelcontextprotocol/sdk/client/index.js";
import { llamar } from "./cliente.ts";

export type PerfilNova = {
  profileId: string;
  nombre: string;
  cargo: string;
  titular: string;
  empresa: string | null;
  ciudad: string;
  anos: number | null;
  estudios: string | null;
  carrera: string | null; // solo el campo de estudios, sin centro
  encaje: number | null; // matchPercentage de Nova
  url: string;
};

type Criterios = { general?: Record<string, unknown> & { searchName?: string; locations?: unknown[] } } & Record<string, unknown>;
type RespuestaAgente = { criteria: Criterios; searchId: number; message?: string };
type FilaNova = {
  profileId: string; fullName: string; title: string | null; headline: string | null; location: string | null;
  totalYearsOfExperience: number | null; matchPercentage: number | null; novaUrl: string;
  latestExperience?: { company: string | null } | null;
  latestEducation?: { school: string | null; fieldOfStudy: string | null } | null;
};

async function criteriosDesdeTexto(cliente: Client, peticion: string, signal?: AbortSignal): Promise<RespuestaAgente> {
  // El agente de Nova a veces corta la llamada ("aborted"): hasta 3 intentos.
  const r = await llamar<Partial<RespuestaAgente>>(cliente, "agent_search_criteria", { message: peticion }, { timeoutMs: 60_000, reintentos: 2, signal });
  // Si no entiende la petición (p. ej. un nombre propio) responde con un mensaje y sin criterios.
  if (!r.criteria || typeof r.searchId !== "number") throw new Error(`Nova no pudo montar la búsqueda: ${(r.message ?? "sin criterios").slice(0, 120)}`);
  return r as RespuestaAgente;
}

// El agente devuelve algunos campos con otra forma de la que acepta search_update.
function adaptar(criteria: Criterios) {
  const { searchName, locations, ...general } = criteria.general ?? {};
  const locs = (locations ?? []).map((l) => (typeof l === "string" ? { value: l } : l));
  const searchCriteria = {
    roles: {}, companies: {}, languages: {}, educations: {}, ...criteria,
    general: { ...general, ...(locs.length ? { locations: locs } : {}) },
  };
  return { titulo: searchName ?? "Búsqueda laaabs", searchCriteria };
}

type Resultado = { data: FilaNova[]; totalCount: number };

const filaAPerfil = (f: FilaNova): PerfilNova => ({
  profileId: f.profileId,
  nombre: f.fullName,
  cargo: f.title ?? "",
  titular: f.headline ?? "",
  empresa: f.latestExperience?.company ?? null,
  ciudad: f.location ?? "",
  anos: f.totalYearsOfExperience,
  estudios: [f.latestEducation?.fieldOfStudy, f.latestEducation?.school].filter(Boolean).join(", ") || null,
  carrera: f.latestEducation?.fieldOfStudy ?? null,
  encaje: f.matchPercentage,
  url: f.novaUrl,
});

async function esperarResultados(cliente: Client, searchId: number, signal?: AbortSignal, intentos = 6): Promise<Resultado> {
  for (let i = 0; i < intentos; i++) {
    await new Promise((res) => setTimeout(res, 10_000));
    if (signal?.aborted) break;
    const r = await llamar<Resultado>(cliente, "search_results", { searchId, limit: 15 }, { signal, timeoutMs: 60_000 }).catch(() => null);
    if (r?.data?.length) return r;
  }
  throw new Error(`Nova no devolvió resultados de la búsqueda ${searchId}`);
}

/** Recoge los resultados de una búsqueda que Nova ya terminó (p. ej. tras un timeout de search_execute). No gasta ejecuciones. */
export async function recogerBusqueda(cliente: Client, searchId: number, limite = 8, encajeMinimo = 50) {
  const r = await llamar<Resultado>(cliente, "search_results", { searchId, limit: 15 }, { timeoutMs: 60_000 });
  const perfiles = r.data.map(filaAPerfil).filter((p) => (p.encaje ?? 0) >= encajeMinimo).sort((a, b) => (b.encaje ?? 0) - (a.encaje ?? 0)).slice(0, limite);
  return { searchId, total: r.totalCount, perfiles };
}

const traza = (msg: string) => { if (process.env.NOVA_DEBUG) console.error(`[nova ${(performance.now() / 1000).toFixed(1)}s] ${msg}`); };

// Nova pone delante perfiles con poco encaje (p. ej. "CPO" también como Chief People Officer):
// se piden 15, se ordenan por encaje y se quedan los que llegan al mínimo.
export async function buscarFuera(cliente: Client, peticion: string, limite = 5, encajeMinimo = 50, signal?: AbortSignal) {
  // El agente de Nova no es determinista: a veces devuelve criterios que search_update rechaza
  // (validación de esquema). Se vuelve a pedir y, en el último intento, sin las palabras clave.
  let agente: RespuestaAgente | undefined, titulo = "", searchCriteria: Record<string, unknown> = {};
  for (let intento = 0; intento < 3 && !agente; intento++) {
    traza(`criterios (intento ${intento + 1})...`);
    const r = await criteriosDesdeTexto(cliente, peticion, signal);
    const adaptado = adaptar(r.criteria);
    titulo = adaptado.titulo;
    searchCriteria = adaptado.searchCriteria;
    if (intento === 2) searchCriteria = { ...searchCriteria, general: { ...(searchCriteria.general as object), keywords: undefined } };
    traza(`criterios ok (search ${r.searchId}); guardando...`);
    try {
      await llamar(cliente, "search_update", { searchId: r.searchId, title: titulo, searchCriteria }, { signal });
      agente = r;
    } catch (e) {
      if (intento === 2 || !/validation|invalid/i.test((e as Error).message)) throw e;
      traza(`search_update rechazada (${(e as Error).message.slice(0, 80)}); repito`);
    }
  }
  traza("guardada; ejecutando...");
  const idBusqueda = agente!.searchId;
  let r: Resultado;
  try {
    r = await llamar<Resultado>(cliente, "search_execute", { searchId: idBusqueda, limit: 15 }, { signal });
  } catch (e) {
    // "Search execution timed out" / "GET /me/searches/N failed: timeout": en el staging de Nova la búsqueda suele
    // terminar igualmente unos segundos después. Se pregunta por los resultados hasta 6 veces (cada 10 s).
    traza(`search_execute falló (${(e as Error).message.slice(0, 80)}); espero los resultados`);
    if (signal?.aborted) throw e;
    r = await esperarResultados(cliente, idBusqueda, signal).catch(() => { throw e; });
  }

  traza(`ejecutada: ${r.totalCount} resultados`);
  const perfiles = r.data.map(filaAPerfil);
  const buenos = perfiles.filter((p) => (p.encaje ?? 0) >= encajeMinimo).sort((a, b) => (b.encaje ?? 0) - (a.encaje ?? 0)).slice(0, limite);
  return { searchId: idBusqueda, titulo, total: r.totalCount, criterios: searchCriteria, perfiles: buenos };
}
