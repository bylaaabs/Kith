// Pasos 1-2: valor en cada sentido (lo que busca A frente a lo que ofrece B, y al revés) y valor mutuo.
import type { Persona, Relacion } from "./personas.ts";
import { criteriosDe, encajeNova, type Encaje } from "./nova.ts";
import { esNova } from "./nova-pool.ts";
import { objetivoDe, afinidad } from "./objetivo.ts";
import { esDominio, dominioDeArea, type Etiquetas, type Item, type Etiqueta } from "./etiquetas.ts";

export const CONFIG = {
  tau: Number(process.env.KITH_TAU ?? 0.25), // mínimo por lado: por debajo, la pareja no sale
  penCiudad: 0.8,       // distinta ciudad: el café es en persona, cuenta menos (no se descarta: hay ciudades con 1-2 personas)
  bonusEmpresa: 0.25,   // B trabaja en una empresa objetivo de A (P26)
  bonusAval: 0.1,       // amigo de confianza en común
  sinDominioReal: 0.5,   // lo mismo cuando quien ofrece llega por la entrevista (no por el kit)
  sinDominio: 0.25,      // mentoría, empleo... de alguien de otro área valen menos
  topK: 6,              // candidatos por persona que pasan a Claude y que cuentan para la demanda
  pesoObjetivo: 0.7,  // peso de lo que A BUSCA (rol/área/sector destino) frente a B: la experiencia de B cuenta como "puede ofrecer"
  minAfinidad: 0.25,    // por debajo, B no tiene en serio nada de lo que A busca
  sinObjetivo: 0.35,    // si B no tiene nada de lo que A busca: su valor se queda en esta fracción (casi nunca pasa τ)
  pesoLadoReal: 0.65,   // peso de s(usuario←otro) en la media armónica cuando uno es de la entrevista y el otro del kit o de Nova
  novaAcepta: 0.8,      // valor fijo del lado de una persona de Nova (no conocemos lo que busca; contesta sola en la demo)
  capacidad: 3,         // propuestas por semana
  capEstrella: 2,       // capacidad de los más demandados
  lambda: 0.3,
  pesoNova: Number(process.env.KITH_PESO_NOVA ?? 0.45), // peso del encaje con los criterios de Nova en s(A←B) (la mitad si son de reglas)          // penalización por demanda: w' = w / (1 + λ·log(1 + demanda))
};
export type Config = typeof CONFIG;

export type Perfil = { persona: Persona; et: Etiquetas };
// Pesos aprendidos por persona y etiqueta (registrarSenal): multiplicador de la prioridad, 1 = neutro.
export type Pesos = Record<string, Partial<Record<Etiqueta, number>>>;

export type Comunidad = {
  perfiles: Map<string, Perfil>;
  conocidos: Map<string, Set<string>>; // cualquier relación previa: no se proponen
  confianza: Map<string, Set<string>>; // relaciones con confianza "Sí" para pedir ayuda
  pesos: Pesos;
};

export function crearComunidad(perfiles: Perfil[], relaciones: Relacion[], pesos: Pesos = {}): Comunidad {
  const conocidos = new Map<string, Set<string>>();
  const confianza = new Map<string, Set<string>>();
  const unir = (m: Map<string, Set<string>>, a: string, b: string) => {
    if (!m.has(a)) m.set(a, new Set());
    m.get(a)!.add(b);
  };
  for (const r of relaciones) {
    unir(conocidos, r.a, r.b); unir(conocidos, r.b, r.a);
    if (r.confianza === "Sí") { unir(confianza, r.a, r.b); unir(confianza, r.b, r.a); }
  }
  return { perfiles: new Map(perfiles.map((p) => [p.persona.id, p])), conocidos, confianza, pesos };
}

export type Cobertura = { busca: Item; ofrece: Item; valor: number };
// s_base: s antes de mezclar el encaje de Nova (para enseñar cuánto aporta Nova; no cambia s).
export type Valor = { s: number; s_base?: number; cubiertas: Cobertura[]; extras: string[]; nova?: Encaje };

const PESO_OFRECE = { 1: 0.65, 2: 0.85, 3: 1 } as const;
// Lo que cubre en parte una necesidad cuando nadie la ofrece tal cual.
const SUSTITUTOS: Partial<Record<Etiqueta, Etiqueta[]>> = { inversion: ["asesoria_startup"] };
const PESO_SUSTITUTO = 0.6;
const DEPENDE_DOMINIO = new Set<Etiqueta>(["mentoria", "empleo", "talento", "entrevistas", "revisar_cv", "aprender_sector", "liderazgo"]);

function dominios(items: Item[]): Set<Etiqueta> {
  return new Set(items.filter((i) => esDominio(i.etiqueta)).map((i) => i.etiqueta));
}

const MEZCLA = 0.5;

// Lo que busca A. Si quien llega por la entrevista no dice nada reconocible ("alguien que ya haya hecho lo que quiero hacer"),
// se entiende que busca a alguien de su mismo ámbito que vaya por delante: sus dominios y mentoría, con prioridad baja.
// Sin ningún dominio (texto vacío o galimatías) se queda vacío y nadie encaja.
function buscaDe(A: Perfil): Item[] {
  if (A.et.busca.length || /^R\d+$/.test(A.persona.id)) return A.et.busca;
  const doms = A.et.ofrece.filter((i) => esDominio(i.etiqueta)).map((i): Item => ({ etiqueta: i.etiqueta, prioridad: 1 }));
  return doms.length ? [...doms, { etiqueta: "mentoria", prioridad: 1 }] : [];
}
const nivel = (s: string) => (/junior|intermedio|estudiante/i.test(s) ? "junior" : "senior");

// s(A←B) ∈ [0,1]: "o-ruidoso" sobre lo que busca A. Cubrir bien una necesidad importante ya vale mucho;
// así quien busca una sola cosa (p. ej. un junior) no queda por debajo de τ por tener la lista corta.
export function valor(A: Perfil, B: Perfil, com: Comunidad, cfg: Config = CONFIG): Valor {
  // De una persona de Nova solo sabemos lo que ofrece: su lado vale lo mismo para todos y lo que decide es el de quien busca.
  if (esNova(A.persona.id)) return { s: cfg.novaAcepta, cubiertas: [], extras: [] };
  const buscaA = buscaDe(A);
  // Áreas que le interesan a A: las que nombra al buscar; si no nombra ninguna, la suya.
  const dObjetivo = dominios(buscaA);
  const dA = dominioDeArea(A.persona.area);
  if (!dObjetivo.size && dA) dObjetivo.add(dA);
  const dB = dominios(B.et.ofrece);
  const mismoDominio = [...dObjetivo].some((d) => dB.has(d));
  const pesos = com.pesos[A.persona.id] ?? {};

  const cubiertas: Cobertura[] = [];
  let resto = 1, total = 0, cubierto = 0;
  for (const b of buscaA) {
    const imp = Math.min(1, (b.prioridad / 3) * (pesos[b.etiqueta] ?? 1));
    total += imp;
    // Sin oferta directa, una vecina vale menos pero cuenta: nadie del kit es inversor, pero quien ha fundado sabe levantar una ronda.
    const directa = B.et.ofrece.find((x) => x.etiqueta === b.etiqueta);
    const vecina = directa ? undefined : (SUSTITUTOS[b.etiqueta] ?? []).map((e) => B.et.ofrece.find((x) => x.etiqueta === e)).find(Boolean);
    const o = directa ?? vecina;
    if (!o) continue;
    if (b.etiqueta === "conocer_ciudad" && A.persona.ciudad !== B.persona.ciudad) continue;
    if (b.etiqueta === "pares" && nivel(A.persona.seniority) !== nivel(B.persona.seniority)) continue;
    let cov = PESO_OFRECE[o.prioridad] * (vecina ? PESO_SUSTITUTO : 1);
    // Un mentor tiene que ir por delante: un junior mentorizando a un senior vale poco.
    if (b.etiqueta === "mentoria" && nivel(B.persona.seniority) === "junior" && nivel(A.persona.seniority) === "senior") cov *= 0.3;
    // Quien llega por la entrevista cuenta poco y su área sale de pocas líneas: su consejo cruzado vale la mitad, no un cuarto.
    if (DEPENDE_DOMINIO.has(b.etiqueta) && !mismoDominio) cov *= b.etiqueta === "aprender_sector" ? 0 : /^R\d+$/.test(B.persona.id) ? cfg.sinDominio : cfg.sinDominioReal;
    const v = imp * cov;
    if (v <= 0) continue;
    cubiertas.push({ busca: b, ofrece: o, valor: v });
    resto *= 1 - v;
    cubierto += v;
  }
  // Mezcla: o-ruidoso (una necesidad bien cubierta ya vale) y fracción cubierta (que no gane quien ofrece de todo).
  let s = total > 0 ? MEZCLA * (1 - resto) + (1 - MEZCLA) * (cubierto / total) : 0;
  const extras: string[] = [];
  const empresa = B.persona.empresaActual;
  if (empresa?.empresa_id && A.persona.empresasObjetivo.includes(empresa.empresa_id)) {
    s += cfg.bonusEmpresa * (1 - s);
    extras.push("trabaja en una de tus empresas objetivo");
  }
  const amigosA = com.confianza.get(A.persona.id);
  const amigosB = com.confianza.get(B.persona.id);
  if (amigosA && amigosB && [...amigosA].some((x) => amigosB.has(x))) {
    s += cfg.bonusAval * (1 - s);
    extras.push("tenéis una persona de confianza en común");
  }
  // Pocos datos del otro lado: penalización suave (como el 1/n de OkCupid).
  if (B.et.ofrece.length <= 1) s *= 0.8;
  // Objetivo de A (lo que busca, sin de dónde viene) frente a la experiencia de B (rol actual, puestos pasados, sector).
  // Solo para quien llega por la entrevista: las 200 del kit ya tienen sus etiquetas y su caché.
  if (!/^R\d+$/.test(A.persona.id)) {
    const objetivo = objetivoDe(A.persona);
    if (objetivo.length) {
      let f = afinidad(objetivo, B.persona);
      // Quien busca un mentor no lo busca más júnior que él.
      if (buscaA.some((i) => i.etiqueta === "mentoria") && nivel(B.persona.seniority) === "junior" && nivel(A.persona.seniority) === "senior") f *= 0.5;
      s = f >= cfg.minAfinidad ? (1 - cfg.pesoObjetivo) * s + cfg.pesoObjetivo * f : s * cfg.sinObjetivo;
    }
  }
  // Nova: ¿encaja B con lo que A busca, tal como lo entiende el agente de búsqueda de Nova?
  const crit = criteriosDe(A.persona);
  const nova = encajeNova(crit, B.persona);
  const s_base = Math.round(s * 1000) / 1000;
  if (nova.dimensiones) {
    const w = cfg.pesoNova * (crit.fuente === "nova" ? 1 : 0.5);
    s = (1 - w) * s + w * nova.e;
  }
  return { s: Math.round(s * 1000) / 1000, s_base, cubiertas: cubiertas.sort((x, y) => y.valor - x.valor), extras, nova };
}

export type Par = {
  a: string; b: string;
  sa: number; sb: number;   // s(A←B) y s(B←A)
  h: number;                // media armónica (con penalización por ciudad)
  pasa: boolean;            // min(sa, sb) ≥ τ
  va: Valor; vb: Valor;
};

// Peso del lado de quien busca (usuario de la entrevista) frente a una persona del kit o de Nova: el café es para él,
// así que lo que cubre de lo que busca pesa más en el orden. El mínimo τ por lado se sigue exigiendo igual.
const esReal = (id: string) => !/^R\d+$/.test(id) && !esNova(id);
export const armonicaPonderada = (x: number, y: number, wx: number) => (x > 0 && y > 0 ? 1 / (wx / x + (1 - wx) / y) : 0);

export const armonica = (x: number, y: number) => (x + y > 0 ? (2 * x * y) / (x + y) : 0);

export function mutuo(A: Perfil, B: Perfil, com: Comunidad, cfg: Config = CONFIG): Par | null {
  if (A.persona.id === B.persona.id) return null;
  if (esNova(A.persona.id) && esNova(B.persona.id)) return null; // dos candidatos de Nova no se proponen entre sí
  if (com.conocidos.get(A.persona.id)?.has(B.persona.id)) return null; // ya se conocen
  const va = valor(A, B, com, cfg);
  const vb = valor(B, A, com, cfg);
  const wa = esReal(A.persona.id) === esReal(B.persona.id) ? 0.5 : esReal(A.persona.id) ? cfg.pesoLadoReal : 1 - cfg.pesoLadoReal;
  let h = wa === 0.5 ? armonica(va.s, vb.s) : armonicaPonderada(va.s, vb.s, wa);
  if (A.persona.ciudad !== B.persona.ciudad) h *= cfg.penCiudad;
  return {
    a: A.persona.id, b: B.persona.id, sa: va.s, sb: vb.s, h: Math.round(h * 1000) / 1000,
    pasa: Math.min(va.s, vb.s) >= cfg.tau, va, vb,
  };
}

// Todos los pares válidos (los dos lados por encima de τ), una vez por pareja.
export function todosLosPares(com: Comunidad, ids?: string[], cfg: Config = CONFIG): Par[] {
  const lista = (ids ?? [...com.perfiles.keys()]).map((id) => com.perfiles.get(id)).filter((p): p is Perfil => !!p);
  const pares: Par[] = [];
  for (let i = 0; i < lista.length; i++)
    for (let j = i + 1; j < lista.length; j++) {
      const p = mutuo(lista[i], lista[j], com, cfg);
      if (p?.pasa) pares.push(p);
    }
  return pares;
}

// Gira un par para que `a` sea la persona indicada.
export function orientar(p: Par, id: string): Par {
  return p.a === id ? p : { ...p, a: p.b, b: p.a, sa: p.sb, sb: p.sa, va: p.vb, vb: p.va };
}
