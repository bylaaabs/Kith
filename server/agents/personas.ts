// Fichas de persona a partir del kit de Nova (resources/kit/, no versionado).
import { readFileSync, existsSync } from "node:fs";
import { fileURLToPath } from "node:url";
import path from "node:path";

const here = path.dirname(fileURLToPath(import.meta.url));
// Orden: copia versionada en server/data/kit/, luego NOVA_KIT_DIR, luego resources/ (no versionado).
const CANDIDATAS = [
  path.join(here, "../data/kit"),
  process.env.NOVA_KIT_DIR,
  path.join(here, "../../resources/kit/kit_hackathon_networking/json"),
].filter((d): d is string => !!d);
export const KIT = CANDIDATAS.find((d) => existsSync(path.join(d, "respuestas.json"))) ?? CANDIDATAS.at(-1)!;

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
  sector?: string;
  campos: Record<CampoCitable, string>;
  empresasObjetivo: string[]; // empresa_id de P26
  empresaActual: Etapa | null;
  historial: Etapa[];
  contratando: string;
  mensajesMes: string;
  comunidades?: string[]; // etiquetas de comunidad; si falta, no se filtra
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
      sector: r.sector ?? "",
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

// Perfil que llega del servidor (usuario real U…, alta con Nova o entrevista).
export type PerfilTexto = {
  id: string;
  nombre?: string;
  rol: string;
  nivel: string;
  ciudad: string;
  sector?: string;
  area?: string;
  busca: string[];
  ofrece: string[];
  regla?: string;
  trayectoria?: string;
  empresa?: string;
  empresasObjetivo?: string[];
};

// Lo convierte en Persona: las frases de busca/ofrece pasan a los mismos campos citables que el kit.
export function desdePerfilTexto(p: PerfilTexto): Persona {
  const campos = Object.fromEntries(CAMPOS_CITABLES.map((c) => [c, ""])) as Record<CampoCitable, string>;
  campos.rol_actual = p.rol;
  campos.trayectoria = p.trayectoria ?? "";
  campos.p11_conexiones_que_buscas = p.busca.join("; ");
  campos.p22_puede_ayudar = p.ofrece.join("; ");
  campos.p25_que_te_hace_contestar = p.regla ?? "";
  const empresaActual = p.empresa ? { empresa_id: "", empresa: p.empresa, puesto: p.rol, inicio: "", fin: null, actual: true } : null;
  return {
    id: p.id, nombre: p.nombre ?? "", ciudad: p.ciudad, area: p.area ?? "", seniority: p.nivel, sector: p.sector ?? "",
    campos, empresasObjetivo: p.empresasObjetivo ?? [], empresaActual, historial: empresaActual ? [empresaActual] : [],
    contratando: "", mensajesMes: "",
  };
}

let cache: { personas: Persona[]; relaciones: Relacion[] } | null = null;
export function dataset() {
  return (cache ??= cargarDataset());
}

// Nombres de empresa del kit, para comprobar que nada identificable sale antes del tap.
export function nombresEmpresas(): string[] {
  try {
    return leer<{ nombre: string }[]>("empresas.json").map((e) => e.nombre).filter((n) => n && n.length > 2);
  } catch {
    return [];
  }
}

// Acepta lo que mande el servidor: una Persona, un PerfilTexto con busca/ofrece, o un objeto suelto
// con puesto/empresa/ciudad y respuestas p09…p26 (contrato v1.1).
export function aPersona(x: Record<string, unknown>): Persona {
  if (x && typeof x === "object" && "campos" in x) return x as unknown as Persona;
  if (Array.isArray(x.busca)) return desdePerfilTexto(x as unknown as PerfilTexto);
  const txt = (k: string) => (typeof x[k] === "string" ? (x[k] as string) : "");
  const campos = Object.fromEntries(CAMPOS_CITABLES.map((c) => [c, txt(c)])) as Record<CampoCitable, string>;
  campos.rol_actual ||= txt("puesto") || txt("rol");
  campos.p11_conexiones_que_buscas ||= txt("texto");
  const empresa = txt("empresa");
  const empresaActual = empresa ? { empresa_id: "", empresa, puesto: campos.rol_actual, inicio: "", fin: null, actual: true } : null;
  return {
    id: txt("id") || "U-temporal", nombre: txt("nombre"), ciudad: txt("ciudad"), area: txt("area"), seniority: txt("seniority") || txt("nivel"),
    sector: txt("sector"), campos, empresasObjetivo: [], empresaActual, historial: empresaActual ? [empresaActual] : [], contratando: txt("p23_contratando"), mensajesMes: "",
  };
}
