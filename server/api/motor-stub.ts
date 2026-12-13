// Motor sin IA ni red: propuestas plausibles con la preselección del motor (server/agents/preseleccion.ts).
// Lo usa el servidor en modo demo, si no existe server/agents/index.ts o si el motor real falla.
import { preseleccionar } from "../agents/preseleccion.ts";
import { CAMPOS_PRIVADOS, esAnonimo, identificables, rolNeutro } from "../agents/anonimato.ts";
import type { Persona, Relacion } from "../agents/personas.ts";
import { repasoGuion, type ResultadoRepaso } from "../agents/repaso.ts";

export type Cita = { campo: string; texto: string; persona_id?: string; valida?: boolean };
export type PropuestaMotor = {
  a: string; b: string; puntuacion: number; puntuacion_a: number; puntuacion_b: number;
  porque_para_a: string; porque_para_b: string; pregunta: string; citas: Cita[]; verificada: boolean;
  fuente?: "claude" | "plantilla" | "stub";
};
export type Senal = { de: string; a: string; tipo: "acepta" | "pasa" | "tap" | "servido" | "no_servido" | "gracias" };
export type Turno = { quien: "agente" | "yo"; texto: string };
export type PerfilEntrevista = { busca: string[]; ofrece: string[]; regla?: string; rol?: string; empresa?: string; ciudad?: string };
export type PerfilNova = { id: string; nombre: string; puesto: string; empresa: string; ciudad: string; nivel: string; sector: string; busca: string[]; ofrece: string[] };
export type PerfilTexto = { nombre?: string; puesto?: string; empresa?: string; ciudad?: string; texto?: string; [k: string]: unknown };

export interface Motor {
  etiquetar(p: PerfilTexto): Promise<unknown>;
  proponerSemana(ids?: string[]): Promise<Map<string, PropuestaMotor[]>>;
  proponerPara(id: string, opts?: { excluir?: string[]; cuantas?: number }): Promise<PropuestaMotor[]>;
  turnoEntrevista(historial: Turno[], perfilNova?: PerfilTexto): Promise<{ pregunta?: string; terminado: boolean; perfil?: PerfilEntrevista }>;
  importarNova(consulta: string): Promise<PerfilTexto | null>;
  // Personas de Nova Recruiter como candidatos (id NV-…): sin sesión de Nova o en demo, ninguna.
  novaCandidatos?(consulta: string): Promise<PerfilNova[]>;
  novaPool?(): PerfilNova[];
  // Repaso semanal: confirma, añade o sustituye lo que busca (null si no se entiende nada).
  interpretarRepaso?(texto: string, actual: string[]): Promise<ResultadoRepaso | null>;
  registrarSenal(s: Senal): void;
}

// El servidor rellena `comunidades` en cada persona (Persona.comunidades lo añade el carril del motor).
type ConComunidades = Persona & { comunidades?: string[] };
export type Fuente ={ personas: () => Persona[]; relaciones: Relacion[] };

const POR_SEMANA = 3;

// Trozo literal (máx. 25 palabras) de un campo: así la cita se puede verificar.
function trozo(texto: string): string {
  const frase = texto.split(/(?<=[.!?])\s/)[0] ?? texto;
  return frase.split(/\s+/).slice(0, 25).join(" ").trim();
}

// Primera cita que pasa el filtro (sin biografía: trayectoria y cargo no se citan antes del tap).
function cita(p: Persona, campos: (keyof Persona["campos"])[], prohibidos: string[]): Cita | null {
  for (const campo of campos) {
    if (CAMPOS_PRIVADOS.has(campo) || !p.campos[campo]) continue;
    const texto = trozo(p.campos[campo]);
    // valida: se comprueba de verdad que el trozo está literal en el campo (como hace el verificador del motor).
    if (esAnonimo(texto, prohibidos)) return { campo, texto, persona_id: p.id, valida: p.campos[campo].includes(texto) };
  }
  return null;
}

// Las pistas de la preselección vienen en tercera persona; aquí se le habla a quien recibe la propuesta.
const A_TI: [RegExp, string][] = [
  [/^lo que busca encaja/, "lo que buscas encaja"], [/una de sus empresas objetivo/, "una de tus empresas objetivo"],
  [/^busca mentor/, "buscas mentor"], [/coincidieron en/, "coincidisteis en"],
];

// Nada que identifique antes del tap: se descartan las pistas con empresa ("trabaja en X", "coincidieron en X") y las
// referencias internas "(P26)"; si el texto sigue sin pasar el filtro del motor real (nombre o empresa) se usa uno genérico.
const REFERENCIA = /\s*\(P\d+\)/g;
function porque(pistas: string[], otro: Persona, prohibidos: string[]): string {
  const limpias = pistas.filter((p) => !/^(ya se conocen|trabaja en|coincidieron en)/.test(p)).map((p) => p.replace(REFERENCIA, ""));
  let base = limpias.find((p) => esAnonimo(p, prohibidos)) ?? "os mueve algo parecido";
  for (const [re, por] of A_TI) base = base.replace(re, por);
  const ayuda = otro.campos.p22_puede_ayudar.split(";")[0].trim().toLowerCase();
  const ofrece = ayuda && esAnonimo(ayuda, prohibidos) ? ` Puede ayudarte con: ${ayuda}.` : "";
  const rol = rolNeutro(otro.campos.rol_actual);
  const perfil = rol && esAnonimo(rol, prohibidos) ? ` Su perfil: ${/^\p{Lu}\p{Ll}/u.test(rol) ? rol[0].toLowerCase() + rol.slice(1) : rol}.` : "";
  return `${base[0].toUpperCase()}${base.slice(1)}.${ofrece}${perfil}`;
}

function pregunta(a: Persona, b: Persona, prohibidos: string[]): string {
  const anonimo = (t: string) => (esAnonimo(t, prohibidos) ? t : "");
  const reto = anonimo(trozo(a.campos.p09_reto_profesional || a.campos.p11_conexiones_que_buscas).split(/\s+/).slice(0, 10).join(" ").replace(/[.,;:]$/, ""));
  const tema = anonimo(trozo(b.campos.p22_tema_mentoria || ""));
  if (reto && tema) return `Tú sabes de "${tema}". Yo ando con esto: "${reto}…". ¿Por dónde empezarías?`;
  return tema ? `¿Qué es lo más útil que has aprendido sobre "${tema}"?` : "¿En qué estás ahora mismo que te quite el sueño?";
}

export function crearMotorStub(fuente: Fuente): Motor & { senales: Senal[] } {
  const senales: Senal[] = [];
  const pasados = new Set<string>();

  function propuestas(id: string, sala?: Set<string>, excluir = new Set<string>(), cuantas = POR_SEMANA): PropuestaMotor[] {
    const todas = fuente.personas();
    const quien = todas.find((p) => p.id === id);
    if (!quien) return [];
    const mias = (quien as ConComunidades).comunidades;
    // Sin `comunidades` en alguna de las dos personas, no se filtra (como antes de las comunidades).
    const comunes = (p: Persona) => { const suyas = (p as ConComunidades).comunidades; return !mias || !suyas || suyas.some((c) => mias.includes(c)); };
    const candidatas = todas.filter((p) => (!sala || sala.has(p.id)) && !excluir.has(p.id) && !pasados.has(`${id}>${p.id}`) && comunes(p));
    return preseleccionar(quien, candidatas, fuente.relaciones, 30)
      .map((c) => {
        const vuelta = preseleccionar(c.persona, [quien], fuente.relaciones, 1)[0];
        const pb = vuelta?.puntos ?? 0;
        return { c, vuelta, pa: c.puntos, pb };
      })
      // "Ganan los dos": primero quien suma para ambos.
      .sort((x, y) => Math.min(y.pa, y.pb) - Math.min(x.pa, x.pb) || y.pa + y.pb - (x.pa + x.pb))
      .slice(0, cuantas)
      .map(({ c, vuelta, pa, pb }) => {
        const b = c.persona;
        const prohibidos = identificables(quien, b);
        const citas = [cita(b, ["p22_tema_mentoria", "p11_conexiones_que_buscas"], prohibidos), cita(quien, ["p11_conexiones_que_buscas", "p09_reto_profesional"], prohibidos)]
          .filter((x): x is Cita => x !== null);
        return {
          a: id, b: b.id, puntuacion: Math.min(pa, pb) + (pa + pb) / 10, puntuacion_a: pa, puntuacion_b: pb,
          porque_para_a: porque(c.pistas, b, prohibidos), porque_para_b: porque(vuelta?.pistas ?? [], quien, prohibidos),
          pregunta: pregunta(quien, b, prohibidos), citas, verificada: true, fuente: "stub" as const,
        };
      });
  }

  const PREGUNTAS = [
    "Si mañana pudieras tomarte un café con alguien que te desbloquee algo, ¿quién sería y para qué?",
    "Y al revés: ¿en qué te suele pedir consejo la gente? Lo que a ti te sale fácil y a otros les cuesta.",
    "Última: cuando te escribe alguien que no conoces, ¿qué hace que le contestes?",
  ];

  return {
    senales,
    async etiquetar() { return {}; },
    async proponerPara(id, opts) { return propuestas(id, undefined, new Set(opts?.excluir ?? []), opts?.cuantas ?? POR_SEMANA); },
    async proponerSemana(ids) {
      const sala = ids ? new Set(ids) : undefined;
      const lista = ids ?? fuente.personas().map((p) => p.id);
      return new Map(lista.map((id) => [id, propuestas(id, sala)]));
    },
    async turnoEntrevista(historial) {
      const resp = historial.filter((t) => t.quien === "yo").map((t) => t.texto.trim());
      if (resp.length < PREGUNTAS.length) return { pregunta: PREGUNTAS[resp.length], terminado: false };
      const lista = (s: string) => s.split(/[;,]| y /).map((x) => x.trim()).filter(Boolean);
      return { terminado: true, perfil: { busca: lista(resp[0]), ofrece: lista(resp[1]), regla: resp[2] } };
    },
    async importarNova() { return null; },
    async interpretarRepaso(texto, actual) { return repasoGuion(texto, actual); },
    registrarSenal(s) {
      senales.push(s);
      if (s.tipo === "pasa") pasados.add(`${s.de}>${s.a}`);
    },
  };
}
