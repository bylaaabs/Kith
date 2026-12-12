// "Así te ha encontrado Nova": la traza de una propuesta, paso a paso, para que se vea (y se pueda comprobar)
// que Nova Recruiter decide a quién se propone. Sale del mismo motor que hace las propuestas:
// - criterios: lo que Nova entiende que busca A (criteriosDe), sin los enumerados del esquema de Nova;
// - embudo: de toda la comunidad a esta persona (monótono desde "comparten comunidad");
// - nova: el encaje de B con esos criterios y su peso en s(A←B);
// - desglose: s(A←B) sin Nova (s_base) y con Nova (sa);
// - contrafactual: dónde estaría B en el orden de A sin Nova (pesoNova = 0) y a quién le habría tocado.
// Sin red: con DEMO=1 todo sale de cache/ (nova-criterios.json, etiquetas).
import { comunidadPara, poolDe, esNova, type PerfilTexto } from "./index.ts";
import { CONFIG, mutuo, orientar } from "./puntuacion.ts";
import { criteriosDe } from "./nova.ts";
import { compartenComunidad } from "./preseleccion.ts";

export type Traza = {
  criterios: { roles: string[]; sectores: string[]; seniority: string[]; ubicaciones: string[] };
  fuente_criterios: "nova" | "reglas";
  embudo: { comunidad: number; de_nova: number; comparten: number; pasan_tau: number; a_claude: number; por_semana: number };
  nova: { e: number; motivos: string[]; peso: number };
  desglose: { sin_nova: number; final: number };
  contrafactual: { rango_con_nova: number; rango_sin_nova: number; top_sin_nova: string[] };
};

// Tokens del esquema de Nova (prioridad, periodo) que no son criterios.
const ENUM = /\b(MUST|NICE_TO_HAVE|CURRENT_AND_PAST|CURRENT|PAST)\b/g;
export function limpiarCriterio(xs: string[] = [], max = 4): string[] {
  const vistos = new Set<string>();
  const out: string[] = [];
  for (const x of xs) {
    const t = String(x ?? "").replace(ENUM, " ").replace(/\s+/g, " ").replace(/^[\s,;:·-]+|[\s,;:·-]+$/g, "").trim();
    const k = t.toLowerCase();
    if (!t || vistos.has(k)) continue;
    vistos.add(k);
    out.push(t);
    if (out.length >= max) break;
  }
  return out;
}

const r3 = (x: number) => Math.round(x * 1000) / 1000;

// Los dos órdenes (con y sin Nova) cuestan ~0,5 s cada uno (todos los pares de la comunidad) y bloquean el servidor:
// se guardan 60 s por persona y tamaño de comunidad, así abrir la traza de otra propuesta de la misma semana es inmediato.
type Pools = { con: ReturnType<typeof poolDe>; sin: ReturnType<typeof poolDe>; hasta: number };
const POOLS = new Map<string, Pools>();
function poolsDe(A: Parameters<typeof poolDe>[0], com: Parameters<typeof poolDe>[1]): Pools {
  const k = `${A.persona.id}|${com.perfiles.size}`;
  const ahora = Date.now();
  const hit = POOLS.get(k);
  if (hit && hit.hasta > ahora) return hit;
  for (const [c, v] of POOLS) if (v.hasta <= ahora) POOLS.delete(c);
  const nuevo = { con: poolDe(A, com), sin: poolDe(A, com, [], { ...CONFIG, pesoNova: 0 }), hasta: ahora + 60_000 };
  POOLS.set(k, nuevo);
  return nuevo;
}

export async function trazar(a: string, b: string, extra: PerfilTexto[] = []): Promise<Traza | null> {
  const com = await comunidadPara(extra);
  const A = com.perfiles.get(a), B = com.perfiles.get(b);
  if (!A || !B || a === b) return null;
  const par = mutuo(A, B, com);
  if (!par) return null;
  const p = orientar(par, a);

  const crit = criteriosDe(A.persona);
  const { con: conNova, sin: sinNova } = poolsDe(A, com);
  const rango = (pool: typeof conNova) => {
    const i = pool.findIndex((x) => x.b === b);
    return i >= 0 ? i + 1 : pool.length + 1;
  };

  // Embudo: cada paso no puede ser mayor que el anterior (desde "comparten").
  const otros = [...com.perfiles.values()].filter((o) => o.persona.id !== a);
  const comparten = otros.filter((o) => compartenComunidad(A.persona, o.persona)).length;
  const pasan = Math.min(comparten, conNova.filter((x) => x.pasa).length);
  const aClaude = Math.min(pasan, CONFIG.topK);
  const porSemana = Math.min(aClaude, CONFIG.capacidad);

  const enc = p.va.nova;
  return {
    criterios: {
      roles: limpiarCriterio(crit.roles),
      sectores: limpiarCriterio(crit.sectores),
      seniority: limpiarCriterio(crit.seniority),
      ubicaciones: limpiarCriterio(crit.ubicaciones),
    },
    fuente_criterios: crit.fuente,
    embudo: {
      comunidad: com.perfiles.size,
      de_nova: [...com.perfiles.keys()].filter(esNova).length,
      comparten, pasan_tau: pasan, a_claude: aClaude, por_semana: porSemana,
    },
    nova: {
      e: r3(enc?.e ?? 0),
      motivos: (enc?.motivos ?? []).filter((m) => !m.startsWith("empresa:")).map((m) => m.replace(ENUM, " ").replace(/\s+/g, " ").trim()),
      peso: CONFIG.pesoNova * (crit.fuente === "nova" ? 1 : 0.5),
    },
    desglose: { sin_nova: p.va.s_base ?? p.sa, final: p.sa },
    contrafactual: {
      rango_con_nova: rango(conNova),
      rango_sin_nova: rango(sinNova),
      top_sin_nova: sinNova.filter((x) => x.b !== b).slice(0, 2).map((x) => x.b),
    },
  };
}
