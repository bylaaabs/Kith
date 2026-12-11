// Fichas de persona a partir del kit de Nova (resources/kit/, no versionado).
import { readFileSync } from "node:fs";
import { fileURLToPath } from "node:url";
import path from "node:path";

const here = path.dirname(fileURLToPath(import.meta.url));
const KIT = process.env.NOVA_KIT_DIR ?? path.join(here, "../../resources/kit/kit_hackathon_networking/json");

// Campos de texto que Claude puede citar. El verificador solo acepta citas de estos.
export const CAMPOS_CITABLES = [
  "rol_actual", "trayectoria", "p09_reto_profesional", "p10_objetivos", "p11_conexiones_que_buscas",
  "p12_mayor_frustracion", "p22_puede_ayudar", "p22_tema_mentoria", "p25_que_te_hace_contestar",
] as const;
export type CampoCitable = (typeof CAMPOS_CITABLES)[number];

export type Etapa = { empresa_id: string; empresa: string; puesto: string; inicio: string; fin: string | null; actual: boolean };

export type Persona = {
  id: string;
  nombre: string;
  ciudad: string;
  area: string;
  seniority: string;
  campos: Record<CampoCitable, string>;
  empresasObjetivo: string[]; // empresa_id de P26
  empresaActual: Etapa | null;
  historial: Etapa[];
  contratando: string;
  mensajesMes: string;
};

export type Relacion = { a: string; b: string; tipo: string; cercania: string; confianza: string };

function leer<T>(fichero: string): T {
  const ruta = path.join(KIT, fichero);
  try {
    return JSON.parse(readFileSync(ruta, "utf8")) as T;
  } catch (e) {
    throw new Error(`No puedo leer ${ruta}. ¿Está el kit en resources/kit/? (${(e as Error).message})`);
  }
}

type FilaRespuesta = Record<string, string | null>;
type FilaHistorial = { persona_id: string; empresa_id: string; empresa: string; puesto: string; inicio: string; fin: string | null; actual: boolean | string };
type FilaRelacion = { persona_a: string; persona_b: string; tipo_relacion: string; cercania: string; confianza_para_pedir_ayuda: string };

export function cargarDataset(): { personas: Persona[]; relaciones: Relacion[] } {
  const respuestas = leer<FilaRespuesta[]>("respuestas.json");
  const historial = leer<FilaHistorial[]>("historial_laboral.json");
  const filasRel = leer<FilaRelacion[]>("relaciones.json");

  const porPersona = new Map<string, Etapa[]>();
  for (const h of historial) {
    const etapa: Etapa = {
      empresa_id: h.empresa_id, empresa: h.empresa, puesto: h.puesto, inicio: h.inicio, fin: h.fin,
      actual: h.actual === true || h.actual === "Sí" || h.actual === "true",
    };
    porPersona.set(h.persona_id, [...(porPersona.get(h.persona_id) ?? []), etapa]);
  }

  const personas = respuestas.map((r): Persona => {
    const etapas = porPersona.get(r.id ?? "") ?? [];
    const campos = Object.fromEntries(CAMPOS_CITABLES.map((c) => [c, (r[c] ?? "").trim()])) as Record<CampoCitable, string>;
    return {
      id: r.id ?? "",
      nombre: r.nombre_ficticio ?? "",
      ciudad: r.ciudad ?? "",
      area: r.area ?? "",
      seniority: r.seniority ?? "",
      campos,
      empresasObjetivo: [...(r.p26_empresas_objetivo ?? "").matchAll(/\((E\d+)\)/g)].map((m) => m[1]),
      empresaActual: etapas.find((e) => e.actual) ?? null,
      historial: etapas,
      contratando: r.p23_contratando ?? "",
      mensajesMes: r.p24_mensajes_mes ?? "",
    };
  });

  const relaciones = filasRel.map((f) => ({
    a: f.persona_a, b: f.persona_b, tipo: f.tipo_relacion, cercania: f.cercania, confianza: f.confianza_para_pedir_ayuda,
  }));
  return { personas, relaciones };
}
