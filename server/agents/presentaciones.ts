// Presentaciones de tu red: 24 h después de un café entre a y b, cruza lo que busca cada uno
// con lo que ofrece la gente que el OTRO tiene en Mi red. Función pura: sin Claude, sin red, sin dependencias.
// El porqué sale de plantilla con una cita literal del presentado, así funciona igual en DEMO=1.
import type { Persona, CampoCitable } from "./personas.ts";
import { palabras, compartenComunidad } from "./preseleccion.ts";
import { identificables, esAnonimo } from "./anonimato.ts";

export type Sugerencia = {
  presenta: string; // id de quien tiene el contacto en su red (Ana)
  a_quien: string; // id de quien recibe la presentación (Bruno)
  presentado: string; // id del contacto presentado (Carla)
  puntos: number;
  porque: string; // visto por quien presenta; cada papel lee el suyo con porquePara()
  cita: { campo: CampoCitable; texto: string }; // texto aparece literal en persona(presentado).campos[campo]
  lo_que_busca: string; // frase de quien recibe que encaja con la cita ("" si no hay una clara)
};

export type Papel = "presentas" | "recibes" | "te_presentan";
const primerNombre = (n?: string | null) => String(n ?? "").trim().split(/\s+/)[0] ?? "";

/**
 * El porqué según quién lo lee, siempre de tú. Ana presenta, Bruno recibe, Carla es la presentada.
 * Bruno no sabe quién es Carla hasta que ella acepta (`aceptada`).
 */
export function porquePara(papel: Papel, x: { cita: string; busca?: string; presenta?: string; recibe?: string; presentado?: string; aceptada?: boolean }): string {
  const ana = primerNombre(x.presenta) || "alguien de tu red";
  const bruno = primerNombre(x.recibe) || "la otra persona";
  const carla = primerNombre(x.presentado) || "Esta persona";
  const busca = x.busca?.trim();
  if (papel === "presentas") return busca ? `${carla} dice «${x.cita}» y ${bruno} busca «${busca}».` : `${carla} dice «${x.cita}» y encaja con lo que busca ${bruno}.`;
  if (papel === "recibes") {
    const quien = x.aceptada && x.presentado ? primerNombre(x.presentado) : `Alguien de la red de ${ana}`;
    return busca ? `${quien} dice «${x.cita}» y encaja con lo que buscas: «${busca}».` : `${quien} dice «${x.cita}» y encaja con lo que buscas.`;
  }
  return busca ? `${bruno} busca «${busca}» y tú dices «${x.cita}».` : `${bruno} busca algo que encaja con lo que tú dices: «${x.cita}».`;
}

export type EntradaPresentaciones = {
  a: Persona;
  b: Persona;
  personas: Persona[];
  redDe: (id: string) => string[]; // ids de Mi red (solo encuentros verificados)
  bloqueados?: Iterable<string>;
  umbral?: number; // puntos mínimos (por defecto UMBRAL)
};

export const MAX_SUGERENCIAS = 2;
export const UMBRAL = 7; // puntos mínimos (pesos tipo ln(N/df)); ajustado a mano con los 200 del kit: por debajo salen coincidencias casuales
const PUNTOS_EMPRESA_OBJETIVO = 3;
const MIN_RAICES_COMUNES = 2; // una sola palabra en común es casualidad

// Dónde puede encajar: lo que ofrece el presentado y lo que busca quien recibe, con su fiabilidad
// (lo declarado pesa entero; el reto profesional, la mitad). El puesto y la trayectoria no entran: el puesto
// no se ve hasta después del café y la cita se enseña antes de que el presentado diga sí.
const CAMPOS_OFRECE: Partial<Record<CampoCitable, number>> = { p22_puede_ayudar: 1, p22_tema_mentoria: 1 };
const CAMPOS_BUSCA: Partial<Record<CampoCitable, number>> = { p11_conexiones_que_buscas: 1, p09_reto_profesional: 0.5 };

// Raíz tosca (quita plural) para que "startup" y "startups" cuenten como la misma palabra.
const raiz = (w: string) => w.replace(/(es|s)$/, "");
const raices = (texto: string) => new Set([...palabras(texto)].map(raiz));
const frases = (texto: string) => texto.split(/[.;\n]+/).map((f) => f.trim()).filter(Boolean);
const recorta = (f: string) => (f.length > 140 ? f.slice(0, 140).trim() : f); // sigue siendo literal

type Pesos = Map<string, number>;

// Peso de cada raíz = ln(N / personas que la ofrecen): "equipo" o "empresa" pesan poco, "logística" mucho.
function pesosDe(personas: Persona[]): Pesos {
  const df = new Map<string, number>();
  for (const p of personas) {
    const propias = new Set(Object.keys(CAMPOS_OFRECE).flatMap((c) => [...raices(p.campos[c as CampoCitable])]));
    for (const r of propias) df.set(r, (df.get(r) ?? 0) + 1);
  }
  return new Map([...df].map(([r, n]) => [r, Math.log(personas.length / n)]));
}

// Raíces de lo que busca quien recibe, con la fiabilidad del campo del que salen (sin las de su ciudad).
function buscaDe(quien: Persona): Map<string, number> {
  const ciudad = raices(quien.ciudad);
  const busca = new Map<string, number>();
  for (const [campo, f] of Object.entries(CAMPOS_BUSCA) as [CampoCitable, number][])
    for (const r of raices(quien.campos[campo])) if (!ciudad.has(r)) busca.set(r, Math.max(busca.get(r) ?? 0, f));
  return busca;
}

function evaluar(quien: Persona, presenta: Persona, candidata: Persona, pesos: Pesos, busca: Map<string, number>, umbral: number): Sugerencia | null {
  // Valor de cada raíz en común: su peso por la fiabilidad de los dos campos.
  const valor = (r: string, fOfrece: number) => (pesos.get(r) ?? 0) * (busca.get(r) ?? 0) * fOfrece;
  const comunes = new Map<string, number>();
  let mejor: { campo: CampoCitable; frase: string; n: number } | null = null;
  for (const [campo, f] of Object.entries(CAMPOS_OFRECE) as [CampoCitable, number][]) {
    for (const r of raices(candidata.campos[campo])) if (busca.has(r)) comunes.set(r, Math.max(comunes.get(r) ?? 0, valor(r, f)));
    for (const frase of frases(candidata.campos[campo])) {
      const n = [...raices(frase)].reduce((t, r) => t + (busca.has(r) ? valor(r, f) : 0), 0);
      if (n > (mejor?.n ?? 0)) mejor = { campo, frase: recorta(frase), n };
    }
  }
  if (!mejor || !esAnonimo(mejor.frase, identificables(candidata))) return null;

  const objetivo = !!candidata.empresaActual && quien.empresasObjetivo.includes(candidata.empresaActual.empresa_id);
  const puntos = Math.round(([...comunes.values()].reduce((t, v) => t + v, 0) + (objetivo ? PUNTOS_EMPRESA_OBJETIVO : 0)) * 10) / 10;
  if (puntos < umbral || (comunes.size < MIN_RAICES_COMUNES && !objetivo)) return null;

  // Lo que busca quien recibe, con la misma frase que encaja: la suya que más raíces comparte con la cita.
  const enCita = raices(mejor.frase);
  let lo_que_busca = "";
  let max = 0;
  for (const campo of Object.keys(CAMPOS_BUSCA) as CampoCitable[])
    for (const frase of frases(quien.campos[campo])) {
      const n = [...raices(frase)].reduce((t, r) => t + (enCita.has(r) ? (pesos.get(r) ?? 0) : 0), 0);
      if (n > max) { max = n; lo_que_busca = recorta(frase); }
    }
  // Texto guardado (sin el nombre de quien se presenta): el servidor enseña a cada papel el suyo con porquePara().
  const otra = quien.nombre || "la otra persona";
  const porque = lo_que_busca
    ? `Dice «${mejor.frase}» y ${otra} busca «${lo_que_busca}».`
    : `Dice «${mejor.frase}» y encaja con lo que busca ${otra}.`;
  return { presenta: presenta.id, a_quien: quien.id, presentado: candidata.id, puntos, porque, cita: { campo: mejor.campo, texto: mejor.frase }, lo_que_busca };
}

export function sugerirPresentaciones({ a, b, personas, redDe, bloqueados = [], umbral = UMBRAL }: EntradaPresentaciones): Sugerencia[] {
  const bloq = new Set(bloqueados);
  const porId = new Map(personas.map((p) => [p.id, p]));
  const redA = new Set(redDe(a.id));
  const redB = new Set(redDe(b.id));
  const pesos = pesosDe(personas);

  const sentido = (presenta: Persona, quien: Persona, redPresenta: Set<string>, redQuien: Set<string>) =>
    [...redPresenta]
      .filter((id) => id !== a.id && id !== b.id && !bloq.has(id) && !redQuien.has(id))
      .map((id) => porId.get(id))
      .filter((c): c is Persona => !!c && compartenComunidad(quien, c))
      .map((c) => evaluar(quien, presenta, c, pesos, buscaDe(quien), umbral))
      .filter((s): s is Sugerencia => !!s);

  return [...sentido(a, b, redA, redB), ...sentido(b, a, redB, redA)]
    .sort((x, y) => y.puntos - x.puntos)
    .slice(0, MAX_SUGERENCIAS);
}
