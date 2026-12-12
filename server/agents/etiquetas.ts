// Paso 0: cada perfil -> etiquetas de una taxonomía fija (busca / ofrece, estilo Brella buy/sell).
// Claude etiqueta una vez por perfil (caché en disco por id + hash). Sin clave, un etiquetador por palabras clave.
import { sdk, type Anthropic } from "./sdk.ts";
import { createHash } from "node:crypto";
import { CAMPOS_CITABLES, type CampoCitable, type Persona } from "./personas.ts";
import { perfilConceptos, conceptosBusca, reBusca, DOMINIO_DE, FUNCION_DE, type Concepto } from "./objetivo.ts";
import { leerJSON, escribirJSON, rutaCache, rutaEstado, hayClaude, conPresupuesto, clienteClaude, MODELO_TEXTO } from "./comun.ts";

type Def = {
  nombre: string;
  busca?: RegExp;          // sobre P9-P11 (normalizado, sin tildes)
  ofrece?: RegExp;         // sobre P22, rol y trayectoria
  simetrica?: boolean;     // quien la busca también la ofrece (conocer gente, pares, cofundador)
  blanda?: boolean;        // valor "blando": lo que ofrece quien ofrece poco
  dominio?: boolean;       // experiencia o contactos en un área
};

// ~40 etiquetas: 20 funcionales + 20 de dominio. Revisadas con los perfiles del kit.
export const TAXONOMIA = {
  mentoria: { nombre: "Mentoría", busca: /mentor|orient|consejo|guia|aprender de alguien|que me (diga|cuente|explique)/, ofrece: /mentori|aconsej|consejo|orient|ensen|explic|guiar|ayudo a|acompan/ },
  empleo: { nombre: "Trabajo o encargos", busca: /cambiar de trabajo|volver al mercado|primer (trabajo|empleo)|encontrar (algo|trabajo|empleo)|puesto|empresas? que contraten|oportunidad/, ofrece: /dar trabajo o encargos/ },
  talento: { nombre: "Contratar talento", busca: /contratar|fichar|incorporar|perfiles (de|con)|candidat|que quieran moverse|que se este pensando moverse/ },
  entrevistas: { nombre: "Preparar entrevistas", busca: /entrevista/, ofrece: /preparar entrevistas/ },
  revisar_cv: { nombre: "Revisar CV o portfolio", busca: /revis|\bcv\b|curriculum|portfolio|si estoy listo/, ofrece: /revisar cv/ },
  presentaciones: { nombre: "Presentar a gente", busca: /presentar|contactos|abrir (puertas|la puerta)|intro|que me conecte|red de/, ofrece: /presentar a gente/ },
  inversion: { nombre: "Inversión", busca: /levantar inversion|inversor|business angel|financiacion|ronda|capital/, ofrece: /invertir o asesorar|venture|\bvc\b|investor|private equity|business angel|inversor/ },
  asesoria_startup: { nombre: "Asesorar una startup", busca: /startup|emprend|montar (mi|una|un)|lanzar|mi proyecto|fundador/, ofrece: /invertir o asesorar|fundador|cofundador|co-?founder|founder|\bceo\b|emprendedor/ },
  clientes: { nombre: "Clientes", busca: /conseguir clientes|clientes|vender a|compradores/, ofrece: /director|head of|responsable de compras|gerente|\bceo\b|\bcto\b|\bcoo\b/ },
  partners: { nombre: "Proveedores o partners", busca: /proveedor|partner|alianza|colaborador/ },
  cofundador: { nombre: "Cofundador/a", busca: /cofundador|co-?founder|\bsoci[oa]s?\b/, simetrica: true },
  cambio_sector: { nombre: "Cambiar de sector", busca: /cambiar de sector|reconvert|transicion|dar el salto|pasar de .* a /, ofrece: /paso a|se paso|cambio a|dio el salto|se reconvirtio|pasar de .* a / },
  mudanza: { nombre: "Mudarse de ciudad o país", busca: /mudarme|mudar|irme a|trasladar|vivir en/, ofrece: /se traslado|se mudo|se fue a|vive en .* desde|volvio a|llego a/ },
  internacional: { nombre: "Experiencia internacional", busca: /internacional|extranjero|fuera de espana|europe|idioma|ingles|mercado europeo/, ofrece: /extranjer|londres|berlin|paris|internacional|su pais|ee ?uu|alemania|reino unido|holanda|remoto para/ },
  conocer_ciudad: { nombre: "Conocer gente en la ciudad", busca: /conocer gente en mi ciudad|gente de (aqui|mi ciudad)|en mi ciudad/, simetrica: true },
  aprender_sector: { nombre: "Aprender del sector", busca: /aprender de gente de mi sector|aprender|que esperan|como funciona/ },
  liderazgo: { nombre: "Liderar equipos", busca: /liderar|gestionar (un )?equipo|primer equipo|manager|ser cto|escalar|de \d+ a \d+/, ofrece: /head of|director|lider|jefe|manager|\bcto\b|\bcpo\b|\bceo\b|chief|\bvp\b/ },
  pares: { nombre: "Pares en su misma situación", busca: /pares|gente como yo|en mi (misma )?situacion|mismo punto|igual que yo|con quienes? hablar en confianza/, simetrica: true, blanda: true },
  mirada_fresca: { nombre: "Mirada fresca", busca: /mirada|perspectiva|feedback de usuarios|gente joven|nuevas generaciones|probar (el|mi) producto/, blanda: true },
  visibilidad: { nombre: "Visibilidad", busca: /visibilidad|charla|ponente|marca personal|que me conozcan|darme a conocer/, ofrece: /comunidad|organiza|evento|podcast|periodis|medios/ },
  // Dominio: "busca" = quiere contactos o experiencia en el área; "ofrece" = trabaja o ha trabajado en ella.
  dom_tecnologia: { nombre: "Tecnología", dominio: true, busca: /desarroll|ingenier\w* (de )?(software|informatic|sistemas|telecom)|backend|frontend|\bcto\b|software|program|devops|\bqa\b|\bsre\b|platform engineer/, ofrece: /desarroll|ingenier\w* (de )?(software|informatic|sistemas|telecom)|backend|frontend|\bcto\b|software|program|devops|\bqa\b|\bsre\b|platform engineer|tecnolog/ },
  dom_datos_ia: { nombre: "Datos e IA", dominio: true, busca: /datos|\bdata\b|machine learning|\bml\b|\bia\b|inteligencia artificial|analitic/, ofrece: /datos|\bdata\b|machine learning|\bml\b|\bia\b|inteligencia artificial|analitic/ },
  dom_producto: { nombre: "Producto", dominio: true, busca: /\bproducto\b|\bproduct\b|\bpms?\b|\bcpo\b/, ofrece: /\bproducto\b|\bproduct\b|\bpms?\b|\bcpo\b/ },
  dom_diseno: { nombre: "Diseño y UX", dominio: true, busca: /disen|\bux\b|\bui\b|creativ/, ofrece: /disen|\bux\b|\bui\b|creativ/ },
  dom_marketing: { nombre: "Marketing y comunicación", dominio: true, busca: /marketing|growth|marca|comunicacion|contenido/, ofrece: /marketing|growth|marca|comunicacion|contenido/ },
  dom_ventas: { nombre: "Ventas", dominio: true, busca: /ventas|comercial|\bb2b\b|key account/, ofrece: /ventas|comercial|\bb2b\b|key account/ },
  dom_finanzas: { nombre: "Finanzas y seguros", dominio: true, busca: /finanz|banca|banco|fintech|contab|seguros|pagos/, ofrece: /finanz|banca|banco|fintech|contab|seguros|pagos/ },
  dom_legal: { nombre: "Derecho y consultoría", dominio: true, busca: /abogad|legal|juridic|derecho|despacho/, ofrece: /abogad|legal|juridic|derecho|despacho|consultor\w* de (estrategia|negocio|gestion|management|riesgos)/ },
  dom_rrhh: { nombre: "Personas y RR. HH.", dominio: true, busca: /rrhh|recursos humanos|people|recruit|seleccion/, ofrece: /rrhh|recursos humanos|people|recruit|seleccion|talento/ },
  dom_salud: { nombre: "Salud", dominio: true, busca: /salud|sanitar|hospital|medic|farma|clinic/, ofrece: /salud|sanitar|hospital|medic|farma|clinic|enfermer/ },
  dom_educacion: { nombre: "Educación", dominio: true, busca: /educa|docen|profesor|colegio|universidad/, ofrece: /educa|docen|profesor|colegio|universidad/ },
  dom_industria: { nombre: "Industria y energía", dominio: true, busca: /industri|energ|fabric|renovabl|sostenib/, ofrece: /industri|energ|fabric|renovabl|sostenib/ },
  dom_logistica: { nombre: "Logística y operaciones", dominio: true, busca: /logistic|suministro|transporte|operaciones/, ofrece: /logistic|suministro|transporte|operaciones/ },
  dom_turismo: { nombre: "Hostelería y turismo", dominio: true, busca: /hosteler|turism|restaura|hotel|\bocio\b/, ofrece: /hosteler|turism|restaura|hotel|\bocio\b/ },
  dom_cultura: { nombre: "Cultura y medios", dominio: true, busca: /cultur|medios|periodis|audiovisual|editorial/, ofrece: /cultur|medios|periodis|audiovisual|editorial/ },
  dom_inmobiliaria: { nombre: "Construcción e inmobiliaria", dominio: true, busca: /inmobiliar|construcc|arquitect/, ofrece: /inmobiliar|construcc|arquitect/ },
  dom_agro: { nombre: "Agroalimentación", dominio: true, busca: /agro|alimenta|vino|bodega/, ofrece: /agro|alimenta|vino|bodega/ },
  dom_ciencia: { nombre: "Ciencia e investigación", dominio: true, busca: /investigac|ciencia|laboratorio|doctorado|\bphd\b/, ofrece: /investigac|ciencia|laboratorio|doctorado|\bphd\b/ },
  dom_publico: { nombre: "Sector público y tercer sector", dominio: true, busca: /sector publico|administracion|\bong\b|tercer sector|fundacion/, ofrece: /sector publico|administracion|\bong\b|tercer sector|fundacion/ },
  dom_retail: { nombre: "Retail y moda", dominio: true, busca: /retail|moda|ecommerce|e-commerce|tienda/, ofrece: /retail|moda|ecommerce|e-commerce|tienda/ },
} satisfies Record<string, Def>;

export type Etiqueta = keyof typeof TAXONOMIA;
export const ETIQUETAS = Object.keys(TAXONOMIA) as Etiqueta[];
const def = (e: Etiqueta): Def => TAXONOMIA[e];
export const nombreEtiqueta = (e: Etiqueta) => def(e).nombre;
export const esDominio = (e: Etiqueta) => !!def(e).dominio;

// Área del kit -> etiqueta de dominio.
const AREA: Record<string, Etiqueta> = {
  "Tecnología": "dom_tecnologia", "Finanzas y seguros": "dom_finanzas", "Construcción e inmobiliaria": "dom_inmobiliaria",
  "Retail y moda": "dom_retail", "Salud": "dom_salud", "Cultura, medios y diseño": "dom_cultura", "Marketing y RR. HH.": "dom_marketing",
  "Ciencia e investigación": "dom_ciencia", "Educación": "dom_educacion", "Derecho y consultoría": "dom_legal",
  "Industria y energía": "dom_industria", "Agroalimentación": "dom_agro", "Sector público y tercer sector": "dom_publico",
  "Hostelería, turismo y ocio": "dom_turismo", "Logística": "dom_logistica",
};
export const dominioDeArea = (area: string): Etiqueta | undefined => AREA[area];

export type Cita = { campo: CampoCitable; texto: string };
export type Item = { etiqueta: Etiqueta; prioridad: 1 | 2 | 3; cita?: Cita };
export type Etiquetas = { id: string; hash: string; fuente: "claude" | "reglas"; busca: Item[]; ofrece: Item[] };

export const normalizarTexto = (s: string) => s.toLowerCase().normalize("NFD").replace(/[\u0300-\u036f]/g, "");

export function hashPerfil(p: Persona): string {
  const base = JSON.stringify([p.campos, p.seniority, p.area, p.sector, p.ciudad]);
  return createHash("sha1").update(base).digest("hex").slice(0, 12);
}

// Trozo literal del campo (máx. 20 palabras) alrededor de lo que casa con la expresión.
function citaDe(p: Persona, campo: CampoCitable, re: RegExp): Cita | undefined {
  const texto = p.campos[campo];
  if (!texto) return undefined;
  for (const frase of texto.split(/(?<=[.;?!])\s+/)) {
    const norm = normalizarTexto(frase);
    const m = norm.match(re);
    if (!m || m.index === undefined) continue;
    const palabras = frase.trim().split(/\s+/);
    if (palabras.length <= 20) return { campo, texto: frase.trim().replace(/[;,:]$/, "") };
    const pos = norm.slice(0, m.index).split(/\s+/).length - 1;
    const desde = pos < 12 ? 0 : Math.max(0, Math.min(pos - 5, palabras.length - 20));
    return { campo, texto: palabras.slice(desde, desde + 20).join(" ") };
  }
  return undefined;
}

function poner(lista: Item[], it: Item) {
  const ya = lista.find((x) => x.etiqueta === it.etiqueta);
  if (!ya) lista.push(it);
  else if (it.prioridad > ya.prioridad) Object.assign(ya, { prioridad: it.prioridad, cita: it.cita ?? ya.cita });
  else if (!ya.cita && it.cita) ya.cita = it.cita;
}

const SENIOR = /senior|manager|mánager|director|c-level/i;
const JUNIOR = /junior|intermedio|estudiante/i;
const BUSCA_EMPLEO = /cambiar de trabajo|volver al mercado/i;

// Valores blandos y estructurados: lo que se deduce sin leer texto libre. Se aplica también tras Claude.
export function reglasEstructuradas(p: Persona, et: { busca: Item[]; ofrece: Item[] }) {
  const objetivos = p.campos.p10_objetivos;
  const cita10 = (re: RegExp) => citaDe(p, "p10_objetivos", re);
  const desde10: [RegExp, Etiqueta][] = [
    [/encontrar mentor/, "mentoria"], [/cambiar de trabajo|volver al mercado/, "empleo"], [/contratar talento/, "talento"],
    [/preparar entrevistas/, "entrevistas"], [/levantar inversion/, "inversion"], [/conseguir clientes/, "clientes"],
    [/proveedores o partners/, "partners"], [/cofundador/, "cofundador"], [/cambiar de sector/, "cambio_sector"],
    [/mudarme/, "mudanza"], [/conocer gente en mi ciudad/, "conocer_ciudad"], [/aprender de gente de mi sector/, "aprender_sector"],
    [/ganar visibilidad/, "visibilidad"],
  ];
  for (const [re, e] of desde10) if (re.test(normalizarTexto(objetivos))) poner(et.busca, { etiqueta: e, prioridad: 2, cita: cita10(re) });

  const dom = dominioDeArea(p.area);
  if (dom) poner(et.ofrece, { etiqueta: dom, prioridad: 3, cita: citaDe(p, "rol_actual", /./) });
  if (/^sí/i.test(p.contratando)) poner(et.ofrece, { etiqueta: "empleo", prioridad: 2 });
  if (SENIOR.test(p.seniority)) {
    poner(et.ofrece, { etiqueta: "aprender_sector", prioridad: 2 });
    if (/manager|mánager|director|c-level/i.test(p.seniority)) poner(et.ofrece, { etiqueta: "liderazgo", prioridad: 2 });
  }
  // Quien busca trabajo ofrece talento a quien contrata (empleo <-> talento).
  if (BUSCA_EMPLEO.test(objetivos)) poner(et.ofrece, { etiqueta: "talento", prioridad: 2, cita: cita10(/cambiar de trabajo|volver al mercado/) });
  // Quien vende ofrece proveedor; quien compra puede ser cliente.
  if (et.busca.some((i) => i.etiqueta === "clientes")) poner(et.ofrece, { etiqueta: "partners", prioridad: 2 });
  if (et.busca.some((i) => i.etiqueta === "partners")) poner(et.ofrece, { etiqueta: "clientes", prioridad: 2 });
  // Los que ofrecen poco: juniors e intermedios aportan mirada fresca y son pares entre sí.
  if (JUNIOR.test(p.seniority)) {
    poner(et.ofrece, { etiqueta: "mirada_fresca", prioridad: 2 });
    poner(et.busca, { etiqueta: "pares", prioridad: 1 });
  }
  // Quien contrata o monta algo agradece una mirada fresca.
  if (et.busca.some((i) => i.etiqueta === "talento" || i.etiqueta === "asesoria_startup")) poner(et.busca, { etiqueta: "mirada_fresca", prioridad: 1 });
  // Simétricas: buscarlas es ofrecerlas.
  for (const it of [...et.busca]) if (def(it.etiqueta).simetrica) poner(et.ofrece, { ...it, prioridad: Math.max(1, it.prioridad - 1) as 1 | 2 | 3 });
}

const CAMPOS_BUSCA: [CampoCitable, 1 | 2 | 3][] = [["p11_conexiones_que_buscas", 3], ["p09_reto_profesional", 2]];
const CAMPOS_OFRECE: [CampoCitable, 1 | 2 | 3][] = [["p22_puede_ayudar", 3], ["p22_tema_mentoria", 3], ["rol_actual", 3], ["trayectoria", 2]];

// Dominios que quiere (por lo que busca, no por de dónde viene): "pasar de consultoría a producto en una fintech" -> producto y finanzas.
function dominiosDeDestino(p: Persona, et: { busca: Item[]; ofrece: Item[] }) {
  for (const [campo, prio] of CAMPOS_BUSCA) {
    const texto = p.campos[campo];
    if (!texto) continue;
    for (const c of conceptosBusca(texto)) {
      const e = DOMINIO_DE[c] as Etiqueta | undefined;
      if (e) poner(et.busca, { etiqueta: e, prioridad: Math.min(prio, 2) as 1 | 2, cita: citaDe(p, campo, reBusca(c)) });
    }
  }
}

// Lo que puede ofrecer por su experiencia: rol actual, puestos pasados, sector y tema de mentoría (aunque no lo diga en P22).
export function experienciaOfrece(p: Persona, ofrece: Item[]): Item[] {
  const out = ofrece.map((i) => ({ ...i }));
  for (const [c, fuerza] of perfilConceptos(p) as Map<Concepto, number>) {
    const e = (DOMINIO_DE[c] ?? FUNCION_DE[c]) as Etiqueta | undefined;
    if (e) poner(out, { etiqueta: e, prioridad: fuerza >= 0.9 ? 3 : fuerza >= 0.5 ? 2 : 1 });
  }
  return out;
}

// Etiquetador sin IA (respaldo y modo demo sin clave).
export function etiquetarReglas(p: Persona): Etiquetas {
  const et = { busca: [] as Item[], ofrece: [] as Item[] };
  for (const e of ETIQUETAS) {
    const d = def(e);
    if (d.busca && !d.dominio) for (const [campo, prio] of CAMPOS_BUSCA) {
      const cita = citaDe(p, campo, d.busca);
      if (cita) poner(et.busca, { etiqueta: e, prioridad: d.dominio ? Math.min(prio, 2) as 1 | 2 : prio, cita });
    }
    if (d.ofrece) for (const [campo, prio] of CAMPOS_OFRECE) {
      // En la trayectoria solo cuentan las de dominio y las de cambio de etapa.
      if (campo === "trayectoria" && !d.dominio && !["cambio_sector", "mudanza", "internacional", "asesoria_startup"].includes(e)) continue;
      const cita = citaDe(p, campo, d.ofrece);
      if (cita) poner(et.ofrece, { etiqueta: e, prioridad: prio, cita });
    }
  }
  dominiosDeDestino(p, et);
  // La entrevista pregunta "¿en qué te suele pedir consejo la gente?": lo que cuenta en P22 es consejo que puede dar.
  if (!/^(R\d+|NV-.*)$/.test(p.id) && p.campos.p22_puede_ayudar.trim()) poner(et.ofrece, { etiqueta: "mentoria", prioridad: 3, cita: citaDe(p, "p22_puede_ayudar", /./) });
  reglasEstructuradas(p, et);
  et.ofrece = experienciaOfrece(p, et.ofrece);
  et.busca = et.busca.sort((a, b) => b.prioridad - a.prioridad).slice(0, 8);
  return { id: p.id, hash: hashPerfil(p), fuente: "reglas", ...et };
}

// --- Con Claude ---------------------------------------------------------------------------
type ItemClaude = { etiqueta: Etiqueta; prioridad: number; campo: CampoCitable; texto: string };
// El esquema se crea al primer uso: zod solo se carga si se llama a Claude.
async function salidaZ() {
  const { z } = await sdk();
  const ItemZ = z.object({
    etiqueta: z.enum(ETIQUETAS as [Etiqueta, ...Etiqueta[]]),
    prioridad: z.number().int(),
    campo: z.enum(CAMPOS_CITABLES),
    texto: z.string(),
  });
  return z.object({ busca: z.array(ItemZ), ofrece: z.array(ItemZ) });
}

const SISTEMA = `Normalizas perfiles de una comunidad de networking profesional a una taxonomía fija de etiquetas.
"busca" = lo que la persona necesita ahora de otra persona. "ofrece" = en qué puede ayudar a otra persona (por su experiencia, su rol o lo que dice en P22).
Reglas:
- Solo etiquetas de la lista. Entre 2 y 6 en busca y entre 2 y 8 en ofrece.
- prioridad: 3 = lo más importante para la persona, 1 = secundario.
- Cada etiqueta lleva campo y texto: una cita LITERAL de 4 a 20 palabras copiada carácter a carácter de ese campo que la justifique.
- Las etiquetas dom_* son áreas: en busca = quiere contactos o experiencia en ese área; en ofrece = trabaja o ha trabajado en ella.`;

const LISTA = ETIQUETAS.map((e) => `- ${e}: ${nombreEtiqueta(e)}`).join("\n");

export async function etiquetarClaude(p: Persona, cliente?: Anthropic): Promise<Etiquetas> {
  const c = cliente ?? await clienteClaude();
  const { zodOutputFormat } = await sdk();
  const SalidaZ = await salidaZ();
  const ficha = CAMPOS_CITABLES.filter((c) => p.campos[c]).map((c) => `${c}: ${p.campos[c]}`).join("\n");
  const r = await conPresupuesto("etiquetar", () => c.messages.parse({
    model: MODELO_TEXTO,
    max_tokens: 4000,
    ...(MODELO_TEXTO.includes("haiku") ? { thinking: { type: "disabled" as const } } : {}),
    output_config: { effort: "low", format: zodOutputFormat(SalidaZ) },
    system: `${SISTEMA}\n\nTAXONOMÍA:\n${LISTA}`,
    messages: [{ role: "user", content: `Nivel: ${p.seniority} · Área: ${p.area} · Sector: ${p.sector}\n${ficha}` }],
  }), MODELO_TEXTO);
  if (!r.parsed_output) throw new Error(`Etiquetado sin JSON (stop_reason: ${r.stop_reason})`);
  const convertir = (xs: ItemClaude[]): Item[] => xs.map((x) => {
    const literal = normalizarTexto(p.campos[x.campo] ?? "").includes(normalizarTexto(x.texto.trim()).replace(/[.,;:]+$/, ""));
    const prioridad = Math.min(3, Math.max(1, x.prioridad)) as 1 | 2 | 3;
    return { etiqueta: x.etiqueta, prioridad, ...(literal && x.texto.trim() ? { cita: { campo: x.campo, texto: x.texto.trim() } } : {}) };
  });
  const et = { busca: convertir(r.parsed_output.busca), ofrece: convertir(r.parsed_output.ofrece) };
  reglasEstructuradas(p, et);
  return { id: p.id, hash: hashPerfil(p), fuente: "claude", ...et };
}

// --- Caché ---------------------------------------------------------------------------------
// Las 200 del kit van en cache/etiquetas.json (versionado, base del modo demo); los usuarios reales en estado/.
const rutaDe = (id: string) => (/^R\d+$/.test(id) ? rutaCache("etiquetas.json") : rutaEstado("etiquetas-usuarios.json"));
const memoria = new Map<string, Record<string, Etiquetas>>();
function tabla(ruta: string) {
  if (!memoria.has(ruta)) memoria.set(ruta, leerJSON<Record<string, Etiquetas>>(ruta, {}));
  return memoria.get(ruta)!;
}

export function etiquetasEnCache(p: Persona): Etiquetas | undefined {
  const e = tabla(rutaDe(p.id))[p.id];
  return e && e.hash === hashPerfil(p) ? e : undefined;
}

export async function etiquetar(p: Persona, { usarClaude = hayClaude(), guardar = true, forzar = false, cliente }: { usarClaude?: boolean; guardar?: boolean; forzar?: boolean; cliente?: Anthropic } = {}): Promise<Etiquetas> {
  const ya = forzar ? undefined : etiquetasEnCache(p);
  if (ya && (ya.fuente === "claude" || !usarClaude)) return ya;
  let et: Etiquetas;
  try {
    et = usarClaude ? await etiquetarClaude(p, cliente) : etiquetarReglas(p);
  } catch (e) {
    console.error(`[etiquetas] ${p.id}: Claude falló, uso reglas (${(e as Error).message})`);
    et = etiquetarReglas(p);
  }
  if (guardar) {
    const ruta = rutaDe(p.id);
    tabla(ruta)[p.id] = et;
    rapidas.delete(p.id);
    escribirJSON(ruta, tabla(ruta));
  }
  return et;
}

// Síncrono para el camino rápido: caché o reglas.
// Las de Claude se respetan (más la experiencia, que no depende de la IA); las de reglas se recalculan con las reglas actuales.
const rapidas = new Map<string, Etiquetas>();
export function etiquetasRapidas(p: Persona): Etiquetas {
  const h = hashPerfil(p);
  const ya = rapidas.get(p.id);
  if (ya && ya.hash === h) return ya;
  const c = etiquetasEnCache(p);
  const et = c?.fuente === "claude" ? { ...c, ofrece: experienciaOfrece(p, c.ofrece) } : etiquetarReglas(p);
  rapidas.set(p.id, et);
  return et;
}
