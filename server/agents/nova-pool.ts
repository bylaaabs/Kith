// Pool de personas de Nova Recruiter: perfiles reales que devuelve search_execute, guardados como
// candidatos que entran en el reparto junto a las 200 del dataset (id "NV-…", contestan solas).
//
// - Tras la entrevista del alta se busca en Nova con lo que la persona busca (candidatosNova, en segundo
//   plano, 45-100 s). El pool acumula todo lo que Nova devuelve; precalentar-nova.ts lo llena antes de la demo.
// - Los datos son de Nova (sin anonimizar del todo): viven en estado/ (sin versionar), nunca en cache/.
// - Lo que ve la persona antes del revelado sale solo de perfilDeCandidato(): rol neutro (sin empresa),
//   nivel, ciudad y frases construidas con cargo/años/carrera. Nombre, empresa y URL solo se usan al revelar.
import { leerJSON, escribirJSON, rutaEstado } from "./comun.ts";
import { hayNova } from "./nova.ts";
import { cargoSinEmpresa, problemas } from "./anonimato.ts";

export const esNova = (id: string) => id.startsWith("NV-");

export type CandidatoNova = {
  profileId: string;
  nombre: string;       // anonimizado por Nova ("Yolanda I."): solo para el revelado
  cargo: string;
  empresa: string | null;
  ciudad: string;
  anos: number | null;
  carrera: string | null;
  encaje: number | null; // matchPercentage de Nova
  url?: string;
};

type Pool = { perfiles: Record<string, CandidatoNova>; busquedas: Record<string, string[]> };
const RUTA = () => rutaEstado("nova-pool.json");
const leerPool = (): Pool => leerJSON<Pool>(RUTA(), { perfiles: {}, busquedas: {} });

/** Candidatos de Nova guardados (vacío si no hay sesión de Nova: entonces el pool es solo el dataset). */
export function poolNova(): CandidatoNova[] {
  return hayNova() ? Object.values(leerPool().perfiles) : [];
}

export function guardarEnPool(consulta: string, candidatos: CandidatoNova[]): void {
  const pool = leerPool();
  for (const c of candidatos) pool.perfiles[c.profileId] = c;
  pool.busquedas[clave(consulta)] = candidatos.map((c) => c.profileId);
  escribirJSON(RUTA(), pool);
}

const clave = (s: string) => s.trim().toLowerCase().replace(/\s+/g, " ");

// --- Perfil neutro: lo único que ve la comunidad -------------------------------------------------
// "Chief Product Officer at Wallapop" / "CPO @ X | Product" / "Ex-Google | Senior PM - Wallapop" -> sin empresa.
export function rolNeutro(cargo: string): string {
  return cargoSinEmpresa(cargo);
}
const nivelPorAnos = (a: number | null) => (a == null ? "" : a < 3 ? "Junior" : a < 7 ? "Intermedio" : a < 15 ? "Senior" : "Director/a");
// "Barcelona, Catalonia, Spain" -> "Barcelona"
const ciudadCorta = (s: string) => s.split(",")[0].trim();

export type PerfilCandidato = {
  id: string; nombre: string; puesto: string; empresa: string; ciudad: string; nivel: string; sector: string;
  busca: string[]; ofrece: string[];
};

export function perfilDeCandidato(c: CandidatoNova): PerfilCandidato {
  // Nada de empresa (actual o anterior) ni universidad antes del revelado: lo que delata se cae.
  const prohibidos = [c.empresa ?? "", ...c.nombre.split(/\s+/)].filter((x) => x.replace(/\./g, "").length >= 3);
  const limpio = (t: string) => (t && problemas(t, prohibidos).length === 0 ? t : "");
  const rol = limpio(rolNeutro(c.cargo));
  // "MBA, IESE Business School" -> "MBA": la titulación sí, el centro no.
  const carrera = limpio((c.carrera ?? "").split(/\s*[,|·(]\s*|\s+[-–—]\s+|\s+(?:en|por|at)\s+(?:(?:la|el)\s+)?(?=\p{Lu})/u)[0].trim());
  const ofrece = [
    rol ? `Ha trabajado como ${rol}${c.anos ? ` durante ${c.anos} años` : ""}` : "",
    carrera ? `Estudió ${carrera}` : "",
  ].filter(Boolean);
  return {
    id: `NV-${c.profileId}`, nombre: c.nombre, puesto: rol, empresa: c.empresa ?? "", ciudad: ciudadCorta(c.ciudad),
    nivel: nivelPorAnos(c.anos), sector: "", busca: [], ofrece,
  };
}

// --- Búsqueda en vivo ----------------------------------------------------------------------------
type Buscador = (consulta: string, signal: AbortSignal) => Promise<{ perfiles: { profileId: string; nombre: string; cargo: string; empresa: string | null; ciudad: string; anos: number | null; carrera?: string | null; encaje: number | null; url: string }[] }>;

async function buscarEnNova(consulta: string, signal: AbortSignal) {
  const { conectar } = await import("../nova/cliente.ts");
  const { buscarFuera } = await import("../nova/buscar.ts");
  const cliente = await conectar({ interactivo: false });
  try {
    return await buscarFuera(cliente, consulta, 8, 50, signal);
  } finally {
    await cliente.close().catch(() => {});
  }
}

const LIMITE_MS = () => Number(process.env.KITH_NOVA_BUSQUEDA_MS ?? 240_000);
const enCurso = new Map<string, Promise<CandidatoNova[]>>();

/** Busca en Nova (agent_search_criteria → search_update → search_execute) y mete lo que encuentra en el pool.
 *  Sin sesión de Nova o con DEMO=1: []. Misma consulta: misma búsqueda y, ya hecha, sale del pool. */
export async function candidatosNova(consulta: string, buscar: Buscador = buscarEnNova): Promise<CandidatoNova[]> {
  const k = clave(consulta);
  if (!k || !hayNova()) return [];
  const pool = leerPool();
  const previa = pool.busquedas[k];
  if (previa) return previa.map((id) => pool.perfiles[id]).filter(Boolean);
  const vivo = enCurso.get(k);
  if (vivo) return vivo;

  const ctl = new AbortController();
  const t = setTimeout(() => ctl.abort(new Error(`Nova tarda más de ${LIMITE_MS() / 1000} s`)), LIMITE_MS());
  t.unref();
  const tarea = (async () => {
    try {
      const r = await buscar(consulta, ctl.signal);
      const lista = r.perfiles.map((n): CandidatoNova => ({
        profileId: n.profileId, nombre: n.nombre, cargo: n.cargo, empresa: n.empresa, ciudad: n.ciudad, anos: n.anos,
        carrera: n.carrera ?? null, encaje: n.encaje, url: n.url,
      }));
      if (lista.length) guardarEnPool(consulta, lista);
      return lista;
    } catch (e) {
      console.error(`[nova] sin candidatos para "${k.slice(0, 50)}" (${(e as Error).message.slice(0, 120)})`);
      return [];
    } finally {
      clearTimeout(t);
      enCurso.delete(k);
    }
  })();
  enCurso.set(k, tarea);
  return tarea;
}
