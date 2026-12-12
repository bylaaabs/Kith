// Interfaz del motor que usa el servidor (shared/api.md, sección "Motor").
// Las personas reales (U…) entran en el mismo motor: el servidor las pasa en `extra`.
import { sdk, type Anthropic } from "./sdk.ts";
import { dataset, desdePerfilTexto, aPersona, type Persona, type PerfilTexto, type Relacion } from "./personas.ts";
import { etiquetar as etiquetarPersona, etiquetasRapidas, hashPerfil, type Etiquetas, type Etiqueta } from "./etiquetas.ts";
import { CONFIG, crearComunidad, todosLosPares, mutuo, orientar, type Comunidad, type Config, type Par, type Perfil, type Pesos } from "./puntuacion.ts";
import { repartir, calcularDemanda, pesoAjustado } from "./reparto.ts";
import { propuestaPlantilla, explicarConClaude, verificarPar, arranque, VARIANTES_PLANTILLA, type PropuestaMotor } from "./match.ts";
import { parsearPrevia } from "./previa.ts";
import { candidatosNova, poolNova, perfilDeCandidato, esNova, type CandidatoNova } from "./nova-pool.ts";
import { pedirCriterios, personaQueFalta, criteriosDe, hayNova } from "./nova.ts";
import { leerJSON, escribirJSON, rutaCache, rutaEstado, hayClaude, conPresupuesto, clienteClaude, esDemo, MODELO, MODELO_TEXTO } from "./comun.ts";
import { aplicar, esAfirmacion, repasoGuion, type ResultadoRepaso } from "./repaso.ts";
import { compartenComunidad } from "./preseleccion.ts";

export type { PropuestaMotor, PerfilTexto, Etiquetas };
export { CONFIG, esDemo, personaQueFalta, criteriosDe, candidatosNova, poolNova, perfilDeCandidato, esNova };
export type { CandidatoNova };

// Lo que usa el servidor: perfiles ya neutros (rol sin empresa, nivel, ciudad, frases) de las personas de Nova.
export const novaCandidatos = async (consulta: string) => (await candidatosNova(consulta)).map(perfilDeCandidato);
export const novaPool = () => poolNova().map(perfilDeCandidato);

type Opciones = { extra?: PerfilTexto[]; usarClaude?: boolean; sinCache?: boolean; cliente?: Anthropic };

export function semanaISO(d = new Date()): string {
  const t = new Date(Date.UTC(d.getFullYear(), d.getMonth(), d.getDate()));
  const dia = t.getUTCDay() || 7;
  t.setUTCDate(t.getUTCDate() + 4 - dia);
  const inicio = new Date(Date.UTC(t.getUTCFullYear(), 0, 1));
  const n = Math.ceil(((t.getTime() - inicio.getTime()) / 86400000 + 1) / 7);
  return `${t.getUTCFullYear()}-W${String(n).padStart(2, "0")}`;
}

// --- Comunidad -----------------------------------------------------------------------------
const pesos = (): Pesos => leerJSON<Pesos>(rutaEstado("pesos.json"), {});

// El servidor puede pasar su fuente (kit + usuarios reales de SQLite). Si no, solo el kit.
export type Fuente = { personas: () => Persona[]; relaciones: Relacion[] };
let fuente: Fuente | null = null;
export function configurarFuente(f: Fuente): void {
  fuente = f;
}
const relaciones = () => fuente?.relaciones ?? dataset().relaciones;

function personasDe(extra: PerfilTexto[] = []): Persona[] {
  const personas = fuente ? fuente.personas() : dataset().personas;
  const reales = extra.map(desdePerfilTexto);
  const ids = new Set(reales.map((p) => p.id));
  return [...personas.filter((p) => !ids.has(p.id)), ...reales];
}

async function comunidad(extra: PerfilTexto[] = [], usarClaude = false): Promise<Comunidad> {
  const personas = personasDe(extra);
  const perfiles: Perfil[] = [];
  for (const p of personas) if (!/^R\d+$/.test(p.id)) pedirCriterios(p);
  for (const p of personas) perfiles.push({ persona: p, et: usarClaude ? await etiquetarPersona(p, { usarClaude }) : etiquetasRapidas(p) });
  return crearComunidad(perfiles, relaciones(), pesos());
}

// La comunidad tal como la ve el motor (kit + Nova + usuarios reales), sin Claude. La usa la traza de Nova (traza.ts).
export const comunidadPara = (extra: PerfilTexto[] = []) => comunidad(extra, false);

// Pares dentro de una comunidad común (misma regla que la preselección del stub).
const dentroDeComunidad = (com: Comunidad, p: Par) => compartenComunidad(com.perfiles.get(p.a)!.persona, com.perfiles.get(p.b)!.persona);

// --- Textos (porqués) con caché por pareja --------------------------------------------------
const RUTA_TEXTOS = rutaCache("textos.json");
const clavePar = (a: string, b: string) => (a < b ? `${a}|${b}` : `${b}|${a}`);
let textos: Record<string, PropuestaMotor> | null = null;
const tablaTextos = () => (textos ??= leerJSON<Record<string, PropuestaMotor>>(RUTA_TEXTOS, {}));

function girar(p: PropuestaMotor, id: string): PropuestaMotor {
  if (p.a === id) return p;
  return { ...p, a: p.b, b: p.a, puntuacion_a: p.puntuacion_b, puntuacion_b: p.puntuacion_a, porque_para_a: p.porque_para_b, porque_para_b: p.porque_para_a };
}

async function explicar(par: Par, com: Comunidad, usarClaude: boolean, guardar = true, cliente?: Anthropic): Promise<PropuestaMotor> {
  const A = com.perfiles.get(par.a)!, B = com.perfiles.get(par.b)!;
  const ya = tablaTextos()[clavePar(par.a, par.b)];
  if (ya && (ya.fuente === "claude" || !usarClaude)) {
    // Se revalida contra los perfiles actuales (un usuario puede haber cambiado su ficha).
    const g = girar(ya, par.a);
    if (verificarPar(g, A.persona, B.persona).ok) return g;
  }
  let p: PropuestaMotor;
  if (usarClaude) {
    try {
      p = await explicarConClaude(par, A, B, cliente);
    } catch (e) {
      console.error(`[motor] Claude falló en ${par.a}-${par.b}: ${(e as Error).message}`);
      p = propuestaPlantilla(par, A, B);
    }
  } else p = propuestaPlantilla(par, A, B);
  if (guardar && p.fuente === "claude" && /^R/.test(par.a) && /^R/.test(par.b)) {
    tablaTextos()[clavePar(par.a, par.b)] = p;
    escribirJSON(RUTA_TEXTOS, tablaTextos());
  }
  return p;
}

async function enLotes<T, R>(xs: T[], n: number, f: (x: T) => Promise<R>): Promise<R[]> {
  const out: R[] = [];
  for (let i = 0; i < xs.length; i += n) out.push(...(await Promise.all(xs.slice(i, i + n).map(f))));
  return out;
}

// --- API ------------------------------------------------------------------------------------
export async function etiquetar(p: PerfilTexto | Persona | Record<string, unknown>): Promise<Etiquetas> {
  return etiquetarPersona(aPersona(p as Record<string, unknown>));
}

type Semana = { semana: string; generado: string; fuente: "claude" | "plantilla"; propuestas: Record<string, PropuestaMotor[]> };
const RUTA_SEMANA = rutaCache("semana.json");

// Reparto de toda la comunidad. Cada lista va orientada: `a` es la persona de la clave.
export async function proponerSemana(ids?: string[], opts: Opciones = {}): Promise<Map<string, PropuestaMotor[]>> {
  // Con Claude solo si se pide de forma explícita (generar-cache.ts): en una petición del servidor
  // llamaría a Claude por toda la comunidad. El servidor usa plantillas + textos ya cacheados.
  const usarClaude = opts.usarClaude ?? false;
  // La caché se generó sin comunidades: si la fuente las trae, se recalcula.
  const soloKit = !fuente || fuente.personas().every((p) => /^R\d+$/.test(p.id) && !p.comunidades?.length);
  if (!usarClaude && !opts.extra?.length && !opts.sinCache && soloKit) {
    const cache = leerJSON<Semana | null>(RUTA_SEMANA, null);
    if (cache) {
      const todas = new Map(Object.entries(cache.propuestas));
      return new Map((ids ?? [...todas.keys()]).map((id) => [id, todas.get(id) ?? []]));
    }
  }
  const com = await comunidad(opts.extra, usarClaude);
  const todos = ids ?? [...com.perfiles.keys()];
  let pares = todosLosPares(com, todos).filter((p) => dentroDeComunidad(com, p));
  const hechas = new Map<string, PropuestaMotor>();

  if (usarClaude) {
    // Claude reordena los topK de cada persona; solo pasan los verificados, con su peso combinado.
    const demanda = calcularDemanda(pares);
    const elegidos = new Set<Par>();
    const porPersona = new Map<string, Par[]>();
    for (const p of pares) for (const id of [p.a, p.b]) porPersona.set(id, [...(porPersona.get(id) ?? []), p]);
    for (const lista of porPersona.values()) lista.sort((x, y) => pesoAjustado(y, demanda) - pesoAjustado(x, demanda)).slice(0, CONFIG.topK).forEach((p) => elegidos.add(p));
    const explicadas = await enLotes([...elegidos], 8, async (par) => ({ par, prop: await explicar(par, com, true) }));
    for (const { par, prop } of explicadas) hechas.set(clavePar(par.a, par.b), prop);
    pares = explicadas.filter((x) => x.prop.verificada).map(({ par, prop }) => ({ ...par, h: prop.puntuacion }));
  } else {
    // Sin IA: la plantilla es instantánea, así que se verifica antes del reparto y solo entran las que pasan.
    pares = pares.filter((par) => {
      const A = com.perfiles.get(par.a)!, B = com.perfiles.get(par.b)!;
      const prop = propuestaPlantilla(par, A, B);
      // El texto de Claude en caché solo sirve si estaba verificado y sigue pasando el verificador de hoy (como en explicar()).
      const cache = tablaTextos()[clavePar(par.a, par.b)];
      const g = cache?.fuente === "claude" && cache.verificada ? girar(cache, par.a) : undefined;
      hechas.set(clavePar(par.a, par.b), g && verificarPar(g, A.persona, B.persona).ok ? g : prop);
      return prop.verificada;
    });
  }

  const reparto = repartir(pares, todos);
  const salida = new Map<string, PropuestaMotor[]>();
  for (const [id, lista] of reparto.porPersona) {
    const props: PropuestaMotor[] = [];
    for (const par of lista) {
      const k = clavePar(par.a, par.b);
      if (!hechas.has(k)) hechas.set(k, await explicar(par, com, usarClaude));
      props.push(girar(hechas.get(k)!, id));
    }
    salida.set(id, props);
  }
  return salida;
}

// Usuario nuevo, sin esperar a la semana: reglas para todos, Claude solo para el top.
// Con Claude el resultado se guarda por persona, semana y perfil (y las llamadas iguales comparten
// la misma): repetir GET /api/propuestas no vuelve a gastar. Sin Claude es instantáneo y no se guarda.
const propuestasClaude = new Map<string, Promise<PropuestaMotor[]>>();
export function _reiniciarPropuestas() { propuestasClaude.clear(); }

export async function proponerPara(id: string, opts: Opciones & { cuantas?: number; excluir?: string[] } = {}): Promise<PropuestaMotor[]> {
  const usarClaude = opts.usarClaude ?? hayClaude();
  if (!usarClaude) return calcularPara(id, opts, false);
  const yo = personasDe(opts.extra).find((p) => p.id === id);
  const clave = [id, semanaISO(), yo ? hashPerfil(yo) : "", personasDe(opts.extra).filter((p) => esNova(p.id)).length, opts.cuantas ?? CONFIG.capacidad, [...(opts.excluir ?? [])].sort().join(",")].join("|");
  let hecho = propuestasClaude.get(clave);
  if (!hecho) {
    hecho = calcularPara(id, opts, true);
    propuestasClaude.set(clave, hecho);
    hecho.catch(() => propuestasClaude.delete(clave)); // un fallo no se queda en la caché
  }
  return hecho;
}

// Por debajo de esto, quien recibe la propuesta no gana nada con el café: mejor "nadie encaja" que un 0 %.
const MIN_PARA_TI = 0.1;

// Candidatos de una persona por orden: primero los que pasan el umbral; si no hay bastantes, el resto que al menos
// le aporta algo (nunca un 0 %), desempatando por ciudad y nivel. Si nadie aporta nada, lista vacía: "nadie encaja".
// cfg permite recalcular el orden con otra configuración (p. ej. pesoNova: 0 para la traza "Sin Nova").
export function poolDe(yo: Perfil, com: Comunidad, excluirIds: string[] = [], cfg: Config = CONFIG): Par[] {
  const excluir = new Set(excluirIds);
  const demanda = calcularDemanda(todosLosPares(com, undefined, cfg).filter((p) => dentroDeComunidad(com, p)));
  const todos = [...com.perfiles.values()]
    .filter((o) => !excluir.has(o.persona.id) && compartenComunidad(yo.persona, o.persona))
    .map((o) => mutuo(yo, o, com, cfg))
    .filter((p): p is Par => !!p);
  const porPeso = (x: Par, y: Par) => pesoAjustado(y, demanda) - pesoAjustado(x, demanda);
  const yoId = yo.persona.id;
  const paraMi = (p: Par) => (p.a === yoId ? p.sa : p.sb);
  const otroDe = (p: Par) => com.perfiles.get(p.a === yoId ? p.b : p.a)!.persona;
  const cerca = (p: Par) => (otroDe(p).ciudad === yo.persona.ciudad ? 1 : 0) + (otroDe(p).seniority === yo.persona.seniority ? 0.5 : 0);
  const relleno = todos.filter((p) => !p.pasa && paraMi(p) >= MIN_PARA_TI)
    .sort((x, y) => porPeso(x, y) || paraMi(y) - paraMi(x) || cerca(y) - cerca(x));
  return [...todos.filter((p) => p.pasa).sort(porPeso), ...relleno].map((p) => orientar(p, yoId));
}

async function calcularPara(id: string, opts: Opciones & { cuantas?: number; excluir?: string[] }, usarClaude: boolean): Promise<PropuestaMotor[]> {
  const com = await comunidad(opts.extra, false);
  const yo = com.perfiles.get(id);
  if (!yo) throw new Error(`No conozco a ${id}: pásalo en extra`);
  // Etiquetar con Claude cuesta ~2 s antes de poder proponer, pero las reglas solas eligen peor a quien busca algo de nicho
  // (cofundador técnico para logística salía con restaurante y cuidados a domicilio). KITH_ETIQUETAR_CLAUDE=0 lo salta: ~4 s en vez de ~6,5 s.
  if (usarClaude && process.env.KITH_ETIQUETAR_CLAUDE !== "0" && !/^R/.test(id)) yo.et = await etiquetarPersona(yo.persona, { usarClaude, cliente: opts.cliente });
  const pool = poolDe(yo, com, opts.excluir);
  const cuantas = opts.cuantas ?? CONFIG.capacidad;
  const vistas: PropuestaMotor[] = [];
  const usadas: Par[] = [];
  let desde = 0;
  if (usarClaude) {
    // Tandas de 10 hasta tener `cuantas` textos de Claude buenos (máximo 3 tandas).
    for (let tanda = 0; tanda < 3 && desde < pool.length; tanda++) {
      const lote = pool.slice(desde, desde + TANDA);
      desde += lote.length;
      usadas.push(...lote);
      const faltan = cuantas - vistas.filter((p) => p.verificada && p.fuente === "claude").length;
      vistas.push(...await primerasVerificadas(lote.map((p) => explicar(p, com, true, false, opts.cliente)), faltan));
      if (vistas.filter((p) => p.verificada && p.fuente === "claude").length >= cuantas) break;
    }
  }
  if (!usarClaude) {
    // Sin Claude (modo demo): primero las parejas del top cuyo porqué de Claude ya está en caché y verificado,
    // que son las que habría elegido el camino con Claude. La plantilla queda de relleno.
    for (const par of pool.slice(0, TANDA)) {
      if (vistas.length >= cuantas) break;
      const ya = tablaTextos()[clavePar(par.a, par.b)];
      if (ya?.fuente !== "claude" || !ya.verificada) continue;
      const g = girar(ya, par.a);
      if (!verificarPar(g, com.perfiles.get(par.a)!.persona, com.perfiles.get(par.b)!.persona).ok) continue;
      vistas.push(g);
      usadas.push(par);
    }
  }
  for (const p of vistas) if (!p.verificada) console.warn(`[motor] ${p.a}-${p.b}: ${p.relleno ? "de relleno" : "descartada"} (${(p.fallos ?? []).join("; ")})`);
  // Orden de preferencia: Claude bueno, Claude de encaje justo (relleno), plantilla positiva.
  const rango = (p: PropuestaMotor) => (p.fuente === "claude" ? (p.verificada ? 2 : p.relleno ? 1 : -1) : p.verificada ? 0 : -1);
  const elegidas = vistas.filter((p) => rango(p) >= 0).sort((x, y) => rango(y) - rango(x) || y.puntuacion - x.puntuacion).slice(0, cuantas);
  // Si aún faltan, plantilla positiva con el resto del pool (instantánea y verificada).
  const yaB = new Set(elegidas.map((p) => p.b));
  for (const par of pool) {
    if (elegidas.length >= cuantas) break;
    if (yaB.has(par.b)) continue;
    const pl = await explicar(par, com, false, false);
    if (!pl.verificada) continue;
    elegidas.push(pl);
    usadas.push(par);
    yaB.add(par.b);
  }
  // Primero lo que más te aporta a ti (es el % que ves en la tarjeta); a igualdad, el encaje mutuo.
  const paraTi = (p: PropuestaMotor) => { const x = p.a === id ? p.puntuacion_a : p.puntuacion_b; return p.fuente === "claude" || x > 1 ? (x - 1) / 4 : x; };
  const finales = elegidas.map((p) => (p.relleno ? { ...p, verificada: true } : p)).sort((x, y) => paraTi(y) - paraTi(x) || y.puntuacion - x.puntuacion);
  return variarPlantillas(finales, usadas.length ? usadas : pool, com).map((p) => girar(p, id));
}

// Deja escritos por Claude (cache/textos.json) los porqués de las parejas que el modo demo enseña a cada persona,
// para que la demo vaya al instante con los textos reales del motor. Lo usa precalentar-textos.ts; el servidor no.
// Cubre las mismas TANDA primeras parejas de cada persona que miraría el camino con Claude.
export async function precalentarTextos(ids?: string[]): Promise<{ parejas: number; claude: number }> {
  const com = await comunidad([], false);
  const pares = new Map<string, Par>();
  for (const id of ids ?? [...com.perfiles.keys()]) {
    for (const par of poolDe(com.perfiles.get(id)!, com).slice(0, TANDA)) pares.set(clavePar(par.a, par.b), par);
  }
  const hechas = await enLotes([...pares.values()], 8, (par) => explicar(par, com, true));
  return { parejas: pares.size, claude: hechas.filter((p) => p.fuente === "claude" && p.verificada).length };
}

const TANDA = 10;

// Espera a todas, o (con Claude) solo hasta tener `n` textos de Claude verificados: las demás llamadas siguen en segundo plano
// y se descartan, así que una pareja lenta o rechazada no retrasa la respuesta.
function primerasVerificadas(tareas: Promise<PropuestaMotor>[], n: number): Promise<PropuestaMotor[]> {
  return new Promise((resolver) => {
    const hechas: PropuestaMotor[] = [];
    let pendientes = tareas.length;
    for (const t of tareas) t.then((p) => {
      hechas.push(p);
      pendientes--;
      if (pendientes === 0 || hechas.filter((x) => x.verificada && x.fuente === "claude").length >= n) resolver([...hechas]);
    }, () => { pendientes--; if (pendientes === 0) resolver([...hechas]); });
  });
}

// Tres porqués de plantilla seguidos no deben empezar igual: si dos arrancan igual, el segundo cambia de estructura.
function variarPlantillas(props: PropuestaMotor[], pares: Par[], com: Comunidad): PropuestaMotor[] {
  const usados = new Set<string>();
  return props.map((p) => {
    let actual = p;
    if (p.fuente === "plantilla") {
      const par = pares.find((x) => x.a === p.a && x.b === p.b);
      for (let v = 0; par && usados.has(arranque(actual.porque_para_a)) && v < VARIANTES_PLANTILLA; v++) {
        const otra = propuestaPlantilla(par, com.perfiles.get(par.a)!, com.perfiles.get(par.b)!, v);
        if (otra.verificada) actual = otra;
      }
    }
    usados.add(arranque(actual.porque_para_a));
    return actual;
  });
}

// --- Señales: guarda y ajusta pesos por persona y etiqueta (Beta simple, por sentido) ---------
type Senal = { de: string; a: string; tipo: "acepta" | "pasa" | "tap" | "servido" | "no_servido" | "gracias"; en?: string };
const EFECTO: Record<Senal["tipo"], [number, number]> = { acepta: [0.5, 0], tap: [0.5, 0], servido: [1, 0], pasa: [0, 0.5], no_servido: [0, 1], gracias: [1.5, 0] };

export function registrarSenal(s: Senal, extra: PerfilTexto[] = []): void {
  const rutaS = rutaEstado("senales.json");
  escribirJSON(rutaS, [...leerJSON<Senal[]>(rutaS, []), { ...s, en: s.en ?? new Date().toISOString() }]);
  const porId = new Map(personasDe(extra).map((p) => [p.id, p]));
  const de = porId.get(s.de), a = porId.get(s.a);
  if (!de || !a) return;
  const com = crearComunidad([{ persona: de, et: etiquetasRapidas(de) }, { persona: a, et: etiquetasRapidas(a) }], []);
  const par = mutuo(com.perfiles.get(de.id)!, com.perfiles.get(a.id)!, com);
  if (!par) return;
  // Solo las etiquetas que de buscaba y a cubría: la valoración es de un sentido, no de la pareja.
  const rutaB = rutaEstado("beta.json");
  const beta = leerJSON<Record<string, Record<string, [number, number]>>>(rutaB, {});
  const [da, db] = EFECTO[s.tipo];
  const p = pesos();
  for (const c of par.va.cubiertas) {
    const e = c.busca.etiqueta as Etiqueta;
    const [al, be] = beta[de.id]?.[e] ?? [0, 0];
    (beta[de.id] ??= {})[e] = [al + da, be + db];
    (p[de.id] ??= {})[e] = Math.round((0.5 + (al + da + 1) / (al + da + be + db + 2)) * 100) / 100; // 1 = neutro, entre 0,5 y 1,5
  }
  escribirJSON(rutaB, beta);
  escribirJSON(rutaEstado("pesos.json"), p);
}

// --- Entrevista del alta (agente mínimo) --------------------------------------------------
export type Turno = { quien: "agente" | "yo"; texto: string };
export type ResultadoTurno = { pregunta?: string; terminado: boolean; perfil?: PerfilTexto };

// Guion sin IA (modo demo o sin Claude). Personaliza con el perfil de Nova cuando lo hay.
// Cubre lo que el motor necesita: qué busca (P11), qué ofrece (P22) y su regla para contestar (P25).
// La disponibilidad no se pregunta aquí: va con chips al final del alta.
const PREVIA = "Para empezar: ¿a qué te dedicas y desde qué ciudad?";
function guion(nova?: PerfilTexto | null): string[] {
  const nombre = nova?.nombre?.split(" ")[0];
  const rol = nova?.rol ? nova.rol.charAt(0).toLowerCase() + nova.rol.slice(1) : "";
  return [
    rol
      ? `${nombre ? `${nombre}, veo` : "Veo"} que eres ${rol}. Si mañana pudieras tomarte un café con alguien que te desbloquee algo, ¿quién sería y para qué?`
      : "Si mañana pudieras tomarte un café con alguien que te desbloquee algo, ¿quién sería y para qué?",
    "Y al revés: ¿en qué te suele pedir consejo la gente? Lo que a ti te sale fácil y a otros les cuesta.",
    "Última: cuando te escribe alguien que no conoces, ¿qué hace que le contestes?",
  ];
}

function trocear(texto: string): string[] {
  return texto.split(/(?<=[.;])\s+|\s+y también\s+/).map((s) => s.trim().replace(/[.;]$/, "")).filter((s) => s.length > 3);
}

function entrevistaGuion(historial: Turno[], nova?: PerfilTexto | null): ResultadoTurno {
  // El modo se fija con la primera pregunta ya hecha: si Nova llega a media entrevista no cambia el guion.
  const primera = historial.find((t) => t.quien === "agente")?.texto;
  const conPrevia = primera ? primera === PREVIA : !nova;
  const preguntas = conPrevia ? [PREVIA, ...guion(nova)] : guion(nova);
  const respuestas = historial.filter((t) => t.quien === "yo").map((t) => t.texto.trim());
  if (respuestas.length < preguntas.length) return { pregunta: preguntas[respuestas.length], terminado: false };
  const r = conPrevia ? respuestas : ["", ...respuestas];
  const [previa, busca, ofrece, regla] = r;
  const dicho = conPrevia ? parsearPrevia(previa) : { rol: "", empresa: "", ciudad: "" };
  return {
    terminado: true,
    perfil: {
      id: nova?.id ?? "", nombre: nova?.nombre, rol: nova?.rol || dicho.rol,
      nivel: nova?.nivel ?? "", ciudad: nova?.ciudad || dicho.ciudad, sector: nova?.sector, trayectoria: nova?.trayectoria, empresa: nova?.empresa || dicho.empresa || undefined,
      busca: trocear(busca), ofrece: trocear(ofrece), regla,
    },
  };
}

// zod solo se carga si se llama a Claude: con DEMO=1 el motor arranca sin node_modules.
async function salidaEntrevista() {
  const { z } = await sdk();
  return z.object({
    terminado: z.boolean(),
    pregunta: z.string(),
    busca: z.array(z.string()),
    ofrece: z.array(z.string()),
    regla: z.string(),
    rol: z.string(),
    empresa: z.string(),
    ciudad: z.string(),
  });
}
const SISTEMA_ENTREVISTA = `Eres el agente de alta de Kith, una app que propone cafés a ciegas entre profesionales, solo si ganan los dos.
Haces una entrevista corta en forma de chat (la persona puede escribir o dictar). Necesitas sacar tres cosas, en este orden:
1. Qué busca ahora: una persona o situación concreta que le ayudaría y para qué (no "networking" ni "crecer").
2. Qué puede ofrecer a otros: en qué le suelen pedir consejo, lo que a él o ella le sale fácil y a otros les cuesta.
3. Su regla para contestar a un desconocido: qué hace que responda a un mensaje de alguien que no conoce.
Si no tienes su perfil profesional, pregunta antes a qué se dedica y desde qué ciudad.

Cómo preguntas:
- Una sola pregunta por turno, de 25 palabras como mucho, en español natural, de tú. Nada de listas ni de varias preguntas juntas.
- Personaliza: usa su rol, su sector o su trayectoria del perfil de Nova, y engancha con lo que acaba de decir, con sus palabras ("Dices que te cuesta vender a hospitales: ¿...?"). No repitas lo que ya sabes ni preguntes lo que dice el perfil.
- Si una respuesta es vaga ("conocer gente", "aprender"), haz una sola repregunta que la concrete (quién exactamente, para qué decisión). Si ya es concreta, pasa a lo siguiente.
- Pide ejemplos y situaciones, no adjetivos. Prefiere "¿quién?" y "¿para qué?" a "¿qué te interesa?".
- No preguntes por horarios ni disponibilidad: eso va aparte. No pidas datos personales ni de contacto.
- En busca/ofrece/regla no pongas nombres propios, empresas, enlaces, correos, teléfonos ni la edad de la persona: lo que dice se enseña a otras personas antes de conocerse.
- Tono cálido y directo, sin halagos ni exclamaciones, sin "¡Genial!" ni "Perfecto". Como mucho, cuatro palabras de reacción antes de la pregunta.
- Si es la última pregunta, empieza por "Última:".
- Las respuestas suelen ir dictadas por voz: puede haber muletillas o errores de transcripción. Entiende la intención y, en busca/ofrece/regla, conserva sus expresiones (es lo que la hace reconocible), sin corregir su estilo.

Mientras falte algo: terminado=false y la siguiente pregunta. Cuando tengas las tres cosas, o tras 5 respuestas: terminado=true, pregunta vacía, y busca/ofrece como frases cortas con las palabras de la persona, regla como su frase, rol, empresa (vacía si no la dijo) y ciudad.`;

export async function turnoEntrevista(historial: Turno[], nova?: PerfilTexto | Record<string, unknown> | null): Promise<ResultadoTurno> {
  // El servidor puede mandar el perfil con "puesto" en vez de "rol".
  const n = nova as Record<string, unknown> | null | undefined;
  // Sin rol no hay nada que personalizar: se trata como "sin Nova" y se pregunta a qué se dedica.
  const perfilNova: PerfilTexto | null = n && (n.rol || n.puesto) ? { busca: [], ofrece: [], nivel: "", ...n, rol: String(n.rol ?? n.puesto ?? ""), ciudad: String(n.ciudad ?? ""), id: String(n.id ?? "") } as PerfilTexto : null;
  if (!hayClaude()) return entrevistaGuion(historial, perfilNova);
  try {
    const contexto = perfilNova ? `Perfil importado de Nova: ${JSON.stringify({ rol: perfilNova.rol, nivel: perfilNova.nivel, ciudad: perfilNova.ciudad, sector: perfilNova.sector, trayectoria: perfilNova.trayectoria })}` : "Sin perfil de Nova.";
    const conversacion = historial.map((t) => `${t.quien === "agente" ? "AGENTE" : "PERSONA"}: ${t.texto}`).join("\n") || "(todavía no ha empezado)";
    const [cliente, { zodOutputFormat }, SalidaEntrevista] = await Promise.all([clienteClaude(), sdk(), salidaEntrevista()]);
    const r = await conPresupuesto("entrevista", () => cliente.messages.parse({
      model: MODELO,
      max_tokens: 2000,
      output_config: { effort: "low", format: zodOutputFormat(SalidaEntrevista) },
      system: SISTEMA_ENTREVISTA,
      messages: [{ role: "user", content: `${contexto}\n\n${conversacion}` }],
    }));
    const o = r.parsed_output;
    if (!o) throw new Error(`sin JSON (${r.stop_reason})`);
    const respuestas = historial.filter((t) => t.quien === "yo").length;
    if (!o.terminado && respuestas < 5 && o.pregunta.trim()) return { pregunta: o.pregunta.trim(), terminado: false };
    return {
      terminado: true,
      perfil: {
        id: perfilNova?.id ?? "", nombre: perfilNova?.nombre, rol: o.rol || perfilNova?.rol || "", nivel: perfilNova?.nivel ?? "",
        ciudad: o.ciudad || perfilNova?.ciudad || "", sector: perfilNova?.sector, trayectoria: perfilNova?.trayectoria,
        empresa: perfilNova?.empresa || o.empresa || undefined, busca: o.busca, ofrece: o.ofrece, regla: o.regla,
      },
    };
  } catch (e) {
    console.error(`[entrevista] Claude falló, sigo con el guion: ${(e as Error).message}`);
    return entrevistaGuion(historial, perfilNova);
  }
}

// --- Repaso semanal ---------------------------------------------------------------------------
// "¿Sigue valiendo lo que buscas?": Claude decide si confirma, añade o sustituye. Sin Claude, el guion de repaso.ts.
// zod solo se carga si se llama a Claude (como en la entrevista).
async function salidaRepaso() {
  const { z } = await sdk();
  return z.object({
    accion: z.enum(["sigue", "anade", "sustituye"]),
    nuevos: z.array(z.string()),
  });
}
const SISTEMA_REPASO = `Eres el agente de Kith en el repaso semanal. Has preguntado a la persona "¿Sigue valiendo lo que buscas?" y te contesta (a menudo dictado por voz, con muletillas).
Decide qué hacer con su lista de lo que busca:
- "sigue": confirma lo que ya busca ("sí", "todo igual", "sigue valiendo") o no dice nada concreto. nuevos vacío.
- "anade": cuenta algo nuevo que busca además de lo de antes. nuevos = lo nuevo.
- "sustituye": lo de antes ya no vale ("ya no busco…", "ahora lo que necesito es…" dejando claro que cambia). nuevos = la lista nueva completa.
En nuevos: frases cortas (máximo 12 palabras) con las palabras de la persona, sin muletillas, sin nombres propios, empresas, enlaces, correos, teléfonos ni edad. Nunca metas una afirmación como "sí, sigue valiendo" como algo que busca.`;

export async function interpretarRepaso(texto: string, actual: string[]): Promise<ResultadoRepaso | null> {
  if (esAfirmacion(texto) || !hayClaude()) return repasoGuion(texto, actual);
  try {
    const [cliente, { zodOutputFormat }, SalidaRepaso] = await Promise.all([clienteClaude(), sdk(), salidaRepaso()]);
    const r = await conPresupuesto("repaso", () => cliente.messages.parse({
      model: MODELO_TEXTO,
      max_tokens: 1000,
      ...(MODELO_TEXTO.includes("haiku") ? { thinking: { type: "disabled" as const } } : {}),
      output_config: { effort: "low", format: zodOutputFormat(SalidaRepaso) },
      system: SISTEMA_REPASO,
      messages: [{ role: "user", content: `Lo que busca ahora:\n${actual.map((b) => `- ${b}`).join("\n") || "(nada)"}\n\nSu respuesta: ${texto}` }],
    }), MODELO_TEXTO);
    const o = r.parsed_output;
    if (!o) throw new Error(`sin JSON (${r.stop_reason})`);
    return aplicar(o.accion, o.nuevos, actual);
  } catch (e) {
    console.error(`[repaso] Claude falló, sigo con el guion: ${(e as Error).message}`);
    return repasoGuion(texto, actual);
  }
}

// --- Nova Recruiter: importar perfil en el alta ----------------------------------------------
// Los datos reales de Nova van a estado/ (sin versionar). cache/nova-demo.json son perfiles inventados.
function nivelPorAnos(anos: number | null): string {
  if (anos == null) return "";
  return anos < 3 ? "Junior" : anos < 7 ? "Intermedio" : anos < 15 ? "Senior" : "Director/a";
}

type Buscador = (consulta: string, signal: AbortSignal) => Promise<{ perfiles: { profileId: string; nombre: string; cargo: string; titular: string; empresa: string | null; ciudad: string; anos: number | null; estudios: string | null }[] }>;

async function buscarEnNova(consulta: string, signal: AbortSignal) {
  const { conectar } = await import("../nova/cliente.ts");
  const { buscarFuera } = await import("../nova/buscar.ts");
  const cliente = await conectar({ interactivo: false });
  try {
    // Se queda con el mejor resultado si encaja al menos un 50 %: peor que eso es ruido, no un perfil.
    return await buscarFuera(cliente, consulta, 1, 50, signal);
  } finally {
    await cliente.close().catch(() => {});
  }
}

// Una búsqueda de Nova tarda 45-100 s: no bloquea a nadie (el servidor la lanza en segundo plano),
// tiene tope propio y las peticiones iguales comparten la misma.
const LIMITE_NOVA_MS = () => Number(process.env.KITH_NOVA_IMPORTAR_MS ?? 150_000);
const importando = new Map<string, Promise<PerfilTexto | null>>();

// Usa Nova si hay sesión guardada (con o sin clave de Claude); sin sesión, con DEMO=1 o sin resultado: null.
export async function importarNova(consulta: string, buscar: Buscador = buscarEnNova): Promise<PerfilTexto | null> {
  const clave = consulta.trim().toLowerCase();
  if (!clave || !hayNova()) return null; // sin Nova (o DEMO=1) nada de perfiles inventados
  const rutaN = rutaEstado("nova.json");
  const cache = leerJSON<Record<string, PerfilTexto | null>>(rutaN, {});
  if (clave in cache) return cache[clave];
  const en_curso = importando.get(clave);
  if (en_curso) return en_curso;

  const ctl = new AbortController();
  const t = setTimeout(() => ctl.abort(new Error(`Nova tarda más de ${LIMITE_NOVA_MS() / 1000} s`)), LIMITE_NOVA_MS());
  const tarea = (async () => {
    try {
      const r = await buscar(consulta, ctl.signal);
      const n = r.perfiles[0];
      const perfil: PerfilTexto | null = n ? {
        id: `NOVA-${n.profileId}`, nombre: n.nombre, rol: n.cargo || n.titular, nivel: nivelPorAnos(n.anos), ciudad: n.ciudad,
        trayectoria: [n.titular, n.estudios].filter(Boolean).join(". "), empresa: n.empresa ?? undefined, busca: [], ofrece: [],
      } : null;
      escribirJSON(rutaN, { ...leerJSON<Record<string, PerfilTexto | null>>(rutaN, {}), [clave]: perfil });
      return perfil;
    } catch (e) {
      console.error(`[nova] sin conexión con Nova Recruiter (${(e as Error).message}); el alta sigue sin importar`);
      return null;
    } finally {
      clearTimeout(t);
      importando.delete(clave);
    }
  })();
  importando.set(clave, tarea);
  return tarea;
}
