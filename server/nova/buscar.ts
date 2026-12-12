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

async function criteriosDesdeTexto(cliente: Client, peticion: string): Promise<RespuestaAgente> {
  try {
    return await llamar<RespuestaAgente>(cliente, "agent_search_criteria", { message: peticion });
  } catch {
    // El agente de Nova a veces corta la primera llamada ("aborted"); un segundo intento suele ir.
    return await llamar<RespuestaAgente>(cliente, "agent_search_criteria", { message: peticion });
  }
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

const traza = (msg: string) => { if (process.env.NOVA_DEBUG) console.error(`[nova ${(performance.now() / 1000).toFixed(1)}s] ${msg}`); };

// Nova pone delante perfiles con poco encaje (p. ej. "CPO" también como Chief People Officer):
// se piden 15, se ordenan por encaje y se quedan los que llegan al mínimo.
export async function buscarFuera(cliente: Client, peticion: string, limite = 5, encajeMinimo = 50) {
  traza("criterios...");
  const agente = await criteriosDesdeTexto(cliente, peticion);
  traza(`criterios ok (search ${agente.searchId}); guardando...`);
  const { titulo, searchCriteria } = adaptar(agente.criteria);
  await llamar(cliente, "search_update", { searchId: agente.searchId, title: titulo, searchCriteria });
  traza("guardada; ejecutando...");
  const r = await llamar<{ data: FilaNova[]; totalCount: number }>(cliente, "search_execute", { searchId: agente.searchId, limit: 15 });

  traza(`ejecutada: ${r.totalCount} resultados`);
  const perfiles = r.data.map((f): PerfilNova => ({
    profileId: f.profileId,
    nombre: f.fullName,
    cargo: f.title ?? "",
    titular: f.headline ?? "",
    empresa: f.latestExperience?.company ?? null,
    ciudad: f.location ?? "",
    anos: f.totalYearsOfExperience,
    estudios: [f.latestEducation?.fieldOfStudy, f.latestEducation?.school].filter(Boolean).join(", ") || null,
    encaje: f.matchPercentage,
    url: f.novaUrl,
  }));
  const buenos = perfiles.filter((p) => (p.encaje ?? 0) >= encajeMinimo).sort((a, b) => (b.encaje ?? 0) - (a.encaje ?? 0)).slice(0, limite);
  return { searchId: agente.searchId, titulo, total: r.totalCount, criterios: searchCriteria, perfiles: buenos };
}
