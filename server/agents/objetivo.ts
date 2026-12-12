// Objetivo de quien busca vs. experiencia de quien se propone, sin IA.
// - destino(): de "pasar de consultoría a producto en una fintech" se queda con lo que quiere (producto, fintech),
//   no con de dónde viene (consultoría).
// - conceptosBusca(): conceptos del destino (sinónimos ES/EN).
// - perfilConceptos(): lo que una persona "puede ofrecer" por su rol actual, sus puestos pasados, su sector...
// - afinidad(): cuánto cubre B el objetivo de A, en [0,1].
import type { Persona } from "./personas.ts";

export const normalizar = (s: string) => s.toLowerCase().normalize("NFD").replace(/[̀-ͯ]/g, "");

export type Concepto =
  | "producto" | "fintech" | "healthtech" | "finanzas" | "inversion" | "datos" | "tecnologia" | "cofundador" | "liderazgo" | "diseno"
  | "marketing" | "ventas" | "rrhh" | "salud" | "legal" | "compliance" | "consultoria" | "educacion" | "energia"
  | "hosteleria" | "construccion" | "logistica" | "ciencia" | "cultura" | "publico" | "retail" | "agro";

// busca: cómo lo nombra quien lo quiere (laxo). tiene: cómo se ve en el rol/puesto de quien lo ofrece (estricto).
const C: Record<Concepto, { busca: RegExp; tiene: RegExp }> = {
  producto: {
    busca: /\bproduct(o|os)?\b|\bpms?\b|\bcpo\b/,
    tiene: /product (manager|owner|management|lead)|head of product|\bpms?\b|\bcpo\b|(responsable|director|directora|gerente|jefe|jefa|gestor|gestora) de producto|chief product|producto digital|product design/,
  },
  fintech: {
    busca: /fintech|pagos|payments?|neobanc|banca digital|open banking|insurtech|criptoactivos|crypto|blockchain/,
    tiene: /fintech|pagos|payments?|neobanc|banca digital|open banking|insurtech|criptoactivos|crypto|blockchain/,
  },
  healthtech: {
    busca: /healthtech|salud digital|medtech|e-health|digital health|telemedicina|salud mental digital/,
    tiene: /healthtech|salud digital|medtech|e-health|digital health|telemedicina|clinical data|bioinform|ciencia de datos.*salud/,
  },
  finanzas: {
    busca: /finanz|financ|banca|banco|\bbank|contab|fiscal|auditor|tesorer|controller|\bcfo\b|seguros|finance|accountant|banker|\baudit/,
    tiene: /finanz|financ|banca|banco|\bbank|contab|fiscal|auditor|tesorer|controller|\bcfo\b|seguros|banquero|finance|accountant|banker|\baudit/,
  },
  inversion: {
    busca: /venture|\bvc\b|private equity|capital riesgo|business angel|inversor|investor|investment|fondo de inversion|invertir/,
    tiene: /venture|\bvc\b|private equity|capital riesgo|business angel|inversor|investor|investment|asociad[oa] de inversion|banquero|banca privada|inversion inmobiliaria|invertir/,
  },
  datos: {
    busca: /\bdatos?\b|\bdata\b|machine learning|\bml\b|\bia\b|inteligencia artificial|analitic|business intelligence|\bbi\b/,
    tiene: /\bdatos?\b|\bdata\b|machine learning|\bml\b|inteligencia artificial|analitic|business intelligence|\bbi\b|bioinform/,
  },
  tecnologia: {
    busca: /desarroll|developer|program|ingenier[oa] de software|software|\bengineering|(software|backend|frontend|platform|devops|data|ml|cloud) engineer|backend|frontend|front-end|full stack|\bcto\b|devops|\bsre\b|\bqa\b|tecnico|tecnolog/,
    tiene: /desarroll|developer|program|ingenier[oa] de software|(software|backend|frontend|front-end|platform|devops|data|ml|cloud|qa) engineer|backend|frontend|front-end|full stack|\bcto\b|devops|\bsre\b|qa automation|platform engineer/,
  },
  cofundador: {
    busca: /cofundador|cofounder|co-founder|socio fundador|socio tecnico/,
    tiene: /cofundador|cofundadora|cofounder|co-founder|fundador|fundadora|\bfounder\b|\bceo\b|propietari/,
  },
  liderazgo: {
    busca: /liderar|liderazgo|gestionar (un )?equipo|primer equipo|leadership/,
    tiene: /director|directora|head of|responsable de equipo|\bceo\b|\bcto\b|jef[ae] de|manager|gerente|\bchief\b|\bvp\b|lider/,
  },
  diseno: {
    busca: /dise[nñ]|\bux\b|\bui\b|\bdesign|ilustr|creativ/,
    tiene: /dise[nñ]ador|dise[nñ]adora|\bux\b|\bui\b|designer|ilustrador|ilustradora|director de arte|dise[nñ]o (grafico|digital|de producto)|patronista/,
  },
  marketing: {
    busca: /marketing|growth|marca\b|comunicacion|contenido|community|\bseo\b|publicidad|branding|\bbrand\b|\bcontent\b|social media/,
    tiene: /marketing|growth|comunicacion|contenido|community|\bseo\b|publicidad|branding|redes sociales|\bbrand\b|\bcontent\b|social media/,
  },
  ventas: {
    busca: /ventas|comercial|\bb2b\b|key account|\bsales\b|account executive|cuentas|customer success|saas|business development|account manager|account director/,
    tiene: /ventas|comercial|\bb2b\b|key account|\bsales\b|account executive|ejecutivo de cuentas|customer success|saas|export manager|asesor comercial|business development|account manager|account director/,
  },
  rrhh: {
    busca: /rrhh|recursos humanos|recruit|reclut|seleccion|talent|headhunt|\bpeople\b|talento|\bhr\b|human resources/,
    tiene: /rrhh|recursos humanos|recruit|reclut|seleccion|talent|headhunt|\bpeople\b|\bhr\b|human resources/,
  },
  salud: {
    busca: /salud|sanitari|sanidad|hospital|medic|farma|clinic|health|medtech|biomed|psicolog|fisioter|enferm|pharma|oncolog|healthcare|physician|nurse|clinician|\bdoctor\b/,
    tiene: /salud|sanitari|sanidad|hospital|medic|farma|clinic|health|medtech|biomed|psicolog|fisioter|enferm|pharma|oncolog|\bmsl\b|healthcare|physician|nurse|clinician|\bdoctor\b/,
  },
  legal: {
    busca: /abogad|legal|juridic|derecho|lawyer|letrad|litigi|despacho|attorney|\bcounsel\b|\blaw\b/,
    tiene: /abogad|legal|juridic|derecho|lawyer|letrad|litigi|despacho|graduado social|attorney|\bcounsel\b|\blaw\b/,
  },
  compliance: {
    busca: /compliance|cumplimiento|regulat|normativ|riesgos/,
    tiene: /compliance|cumplimiento|regulat|normativ|riesgos/,
  },
  consultoria: {
    busca: /consultor|consulting|estrategia/,
    tiene: /consultor|consulting|estrategia/,
  },
  educacion: {
    busca: /educa|docen|profesor|colegio|universidad|formacion|teacher|education|lecturer/,
    tiene: /educa|docen|profesor|colegio|universidad|formador|teacher|education|lecturer/,
  },
  energia: {
    busca: /energ|renovab|fotovolt|eolic|solar|electric|offshore|photovoltaic|renewable|wind farm|\bwind\b/,
    tiene: /energ|renovab|fotovolt|eolic|solar|electric|offshore|photovoltaic|renewable|wind farm|\bwind\b/,
  },
  hosteleria: {
    busca: /hosteler|restaur|hotel|turism|cocin|sumiller|gastronom|eventos|hospitality|\bchef\b|restaurant/,
    tiene: /hosteler|restaur|hotel|turism|cociner|cocina|sumiller|gastronom|eventos|vino|bodega|hospitality|\bchef\b|restaurant/,
  },
  construccion: {
    busca: /construcc|arquitect|inmobiliar|obra\b|ingenier[oa] civil|caminos|civil engineer|construction|architect\b/,
    tiene: /construcc|arquitect|inmobiliar|obra\b|ingenier[oa] (civil|de caminos)|aparejador|civil engineer|construction|architect\b/,
  },
  logistica: {
    busca: /logistic|suministro|transporte|operaciones|supply|logistics|supply chain/,
    tiene: /logistic|suministro|transporte|operaciones|supply|almacen|logistics|supply chain/,
  },
  ciencia: {
    busca: /investigac|cientific|laboratorio|doctorado|\bphd\b|postdoc|biotec|researcher|scientist|research/,
    tiene: /investigad|cientific|laboratorio|doctorado|\bphd\b|postdoc|biotec|researcher|scientist|research/,
  },
  cultura: {
    busca: /periodis|audiovisual|editorial|medios|\bcine\b|fotograf|musica|cultura|journalis\w*|film|music/,
    tiene: /periodis|audiovisual|editor|medios|\bcine\b|fotograf|music|cultur|museo|museol|journalis\w*|film|music/,
  },
  publico: {
    busca: /sector publico|administracion|\bong\b|tercer sector|fundacion|cooperacion|ayuntamiento|public sector|nonprofit|non-profit/,
    tiene: /sector publico|administracion|\bong\b|tercer sector|fundaci|cooperacion|ayuntamiento|ministerio|public sector|nonprofit|non-profit/,
  },
  retail: {
    busca: /retail|moda|tienda|ecommerce|e-commerce/,
    tiene: /retail|moda|tienda|ecommerce|e-commerce|dependient/,
  },
  agro: {
    busca: /agro|agricultur|ganader|alimenta|agri\w*/,
    tiene: /agro|agricultur|ganader|alimenta|agri\w*/,
  },
};
export const reBusca = (c: Concepto) => C[c].busca;
export const CONCEPTOS = Object.keys(C) as Concepto[];

// --- Destino: lo que quiere, sin el origen --------------------------------------------------------
const ORIGEN: RegExp[] = [
  // "pasar de X a Y", "salto de X a Y", "salir de X a Y", "cambiar de X a Y"
  /\b(?:pasar|pasarme|paso|salto|saltar|cambiar|cambiarme|cambio|moverme|reconvertirme|transicion\w*|salir|salida)\s+(?:del?|de la|de los|de las)\s+[^,;.:]{1,50}?\s+(?:a|al|a la|hacia|para|en)\s+/g,
  // "dejar el despacho y ...", "salir de la academia para ..."
  /\b(?:dejar|abandonar|salir de)\s+(?:el|la|los|las)?\s*\w+(?:\s+\w+)?\s+(?:y|para|e)\s+/g,
  // "vengo de X", "soy X", "trabajo en X": describen de dónde viene
  /\b(?:vengo de|soy|trabajo (?:en|de)|llevo \d+ anos? (?:en|de))\s+(?:un |una )?\w+(?:\s+(?:de|en|del|de la)\s+(?:la |el )?\w+){0,2}/g,
  // "desde X" (de dónde sale quien hizo el paso)
  /\bdesde\s+(?:el |la |los |las )?\w+/g,
];

export function destino(texto: string): string {
  let t = normalizar(texto);
  for (const re of ORIGEN) t = t.replace(re, " ");
  return t.replace(/\s+/g, " ").trim();
}

export function conceptosBusca(texto: string): Concepto[] {
  const d = destino(texto);
  return CONCEPTOS.filter((c) => C[c].busca.test(d));
}

// --- Experiencia de una persona -------------------------------------------------------------------
export type PerfilConceptos = Map<Concepto, number>; // concepto -> fuerza [0,1]

// Conceptos que dicen lo que alguien HACE: el sector de su empresa ("Software para hostelería") no los da.
const SOLO_ROL = new Set<Concepto>(["tecnologia", "liderazgo", "producto", "ventas"]);
const cache = new WeakMap<Persona, PerfilConceptos>();

export function perfilConceptos(p: Persona): PerfilConceptos {
  const ya = cache.get(p);
  if (ya) return ya;
  const fuentes: [string, number, boolean?][] = [
    [p.campos.rol_actual, 1],
    [p.empresaActual?.puesto ?? "", 1],
    [p.campos.p22_tema_mentoria, 0.9],
    [p.historial.map((h) => h.puesto).join(" · "), 0.8],
    [p.campos.p22_puede_ayudar, 0.6],
    [p.sector ?? "", 0.75, true],
    [p.area, 0.2, true],
    [p.campos.trayectoria, 0.35],
  ];
  const out: PerfilConceptos = new Map();
  for (const [texto, peso, esSector] of fuentes) {
    if (!texto) continue;
    const t = normalizar(texto);
    for (const c of CONCEPTOS) {
      if (esSector && SOLO_ROL.has(c)) continue;
      if (C[c].tiene.test(t) && (out.get(c) ?? 0) < peso) out.set(c, peso);
    }
  }
  cache.set(p, out);
  return out;
}

// Objetivo de quien busca: conceptos del destino de P11 y P09 (lo que busca), no de su sector actual.
const objetivos = new WeakMap<Persona, Concepto[]>();
export function objetivoDe(p: Persona): Concepto[] {
  const ya = objetivos.get(p);
  if (ya) return ya;
  const o = conceptosBusca(`${p.campos.p11_conexiones_que_buscas}. ${p.campos.p09_reto_profesional}`);
  objetivos.set(p, o);
  return o;
}

// Mezcla de "o-ruidoso" (una coincidencia fuerte ya vale) y fracción cubierta (que no gane quien lo tiene todo suelto).
export function afinidad(objetivo: Concepto[], B: Persona): number {
  if (!objetivo.length) return 0;
  const tiene = perfilConceptos(B);
  let resto = 1, suma = 0;
  for (const c of objetivo) {
    const f = tiene.get(c) ?? 0;
    resto *= 1 - f;
    suma += f;
  }
  return Math.round((0.4 * (1 - resto) + 0.6 * (suma / objetivo.length)) * 1000) / 1000;
}

// Concepto -> etiqueta de dominio de la taxonomía (para que el etiquetado y la puntuación hablen de lo mismo).
export const DOMINIO_DE: Partial<Record<Concepto, string>> = {
  producto: "dom_producto", healthtech: "dom_salud", fintech: "dom_finanzas", finanzas: "dom_finanzas", inversion: "dom_finanzas", datos: "dom_datos_ia",
  tecnologia: "dom_tecnologia", diseno: "dom_diseno", marketing: "dom_marketing", ventas: "dom_ventas", rrhh: "dom_rrhh",
  salud: "dom_salud", legal: "dom_legal", compliance: "dom_legal", consultoria: "dom_legal", educacion: "dom_educacion",
  energia: "dom_industria", hosteleria: "dom_turismo", construccion: "dom_inmobiliaria", logistica: "dom_logistica",
  ciencia: "dom_ciencia", cultura: "dom_cultura", publico: "dom_publico", retail: "dom_retail", agro: "dom_agro",
};

// Concepto -> etiqueta funcional que esa experiencia también ofrece.
export const FUNCION_DE: Partial<Record<Concepto, string>> = { cofundador: "cofundador", inversion: "inversion", liderazgo: "liderazgo" };
