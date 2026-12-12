// Género y edad: lo que no puede verse de la otra persona antes del tap. Sin dependencias.
// - rolNeutro(): cargo sin marca de género ("Desarrolladora backend" -> "Desarrollo backend").
// - marcasGenero() / marcasEdad(): detectores para textos libres (porqués, preguntas, citas).

const sinAcentos = (s: string) => s.toLowerCase().normalize("NFD").replace(/[̀-ͯ]/g, "");
const PALABRA = /[\p{L}]+(?:-[\p{L}]+)*/gu;

// ---------------------------------------------------------------- cargo neutro
// Oficio (masculino y femenino) -> [forma neutra, género de esa forma]. Los adjetivos que le siguen concuerdan con ella.
const OFICIOS: Record<string, [string, "m" | "f"]> = {};
const oficio = (formas: string[], neutro: string, g: "m" | "f") => formas.forEach((f) => (OFICIOS[f] = [neutro, g]));
oficio(["abogado", "abogada"], "abogacía", "f");
oficio(["arquitecto", "arquitecta"], "arquitectura", "f");
oficio(["asesor", "asesora"], "asesoría", "f");
oficio(["auditor", "auditora"], "auditoría", "f");
oficio(["administrativo", "administrativa"], "administración", "f");
// Oficios que se añadirán a medida que aparezcan cargos de Nova.
oficio(["anestesiólogo", "anestesióloga"], "anestesiología", "f");
oficio(["banquero", "banquera"], "banca", "f");
oficio(["becario", "becaria"], "beca", "f");
oficio(["cocinero", "cocinera"], "cocina", "f");
oficio(["consultor", "consultora"], "consultoría", "f");
oficio(["coordinador", "coordinadora"], "coordinación", "f");
oficio(["corrector", "correctora"], "corrección", "f");
oficio(["creador", "creadora"], "creación", "f");
oficio(["desarrollador", "desarrolladora"], "desarrollo", "m");
oficio(["diseñador", "diseñadora"], "diseño", "m");
oficio(["director", "directora"], "dirección", "f");
oficio(["editor", "editora"], "edición", "f");
oficio(["enfermero", "enfermera"], "enfermería", "f");
oficio(["entrenador", "entrenadora"], "entrenamiento", "m");
oficio(["formador", "formadora"], "formación", "f");
oficio(["fotógrafo", "fotógrafa"], "fotografía", "f");
oficio(["funcionario", "funcionaria"], "función pública", "f");
oficio(["gestor", "gestora"], "gestión", "f");
oficio(["ilustrador", "ilustradora"], "ilustración", "f");
oficio(["ingeniero", "ingeniera"], "ingeniería", "f");
oficio(["inspector", "inspectora"], "inspección", "f");
oficio(["investigador", "investigadora"], "investigación", "f");
oficio(["jefe", "jefa"], "jefatura", "f");
oficio(["localizador", "localizadora"], "localización", "f");
oficio(["médico", "médica"], "medicina", "f");
oficio(["montador", "montadora"], "montaje", "m");
oficio(["museólogo", "museóloga"], "museología", "f");
oficio(["mediador", "mediadora"], "mediación", "f");
oficio(["músico", "música"], "música", "f");
oficio(["organizador", "organizadora"], "organización", "f");
oficio(["preparador", "preparadora"], "preparación", "f");
oficio(["productor", "productora"], "producción", "f");
oficio(["profesor", "profesora"], "docencia", "f");
oficio(["programador", "programadora"], "programación", "f");
oficio(["propietario", "propietaria"], "propiedad", "f");
oficio(["psicólogo", "psicóloga"], "psicología", "f");
oficio(["redactor", "redactora"], "redacción", "f");
oficio(["traductor", "traductora"], "traducción", "f");
oficio(["vendedor", "vendedora"], "venta", "f");
oficio(["ejecutivo", "ejecutiva"], "ejecución", "f");
oficio(["adjunto", "adjunta"], "adjuntía", "f");
oficio(["socio", "socia"], "partner", "m");
oficio(["fundador", "fundadora"], "founder", "m");
oficio(["cofundador", "cofundadora"], "cofounder", "m");
oficio(["emprendedor", "emprendedora"], "emprendimiento", "m");
oficio(["mentor", "mentora"], "mentoría", "f");
oficio(["secretario", "secretaria"], "secretaría", "f");
oficio(["camarero", "camarera"], "servicio de sala", "m");
oficio(["empresario", "empresaria"], "empresa propia", "f");
oficio(["autor", "autora"], "autoría", "f");
oficio(["maestro", "maestra"], "docencia", "f");
oficio(["catedrático", "catedrática"], "cátedra", "f");
oficio(["científico", "científica"], "ciencia", "f");
oficio(["contador", "contadora"], "contabilidad", "f");
oficio(["escritor", "escritora"], "escritura", "f");
oficio(["veterinario", "veterinaria"], "veterinaria", "f");
oficio(["farmacéutico", "farmacéutica"], "farmacia", "f");
oficio(["cirujano", "cirujana"], "cirugía", "f");
oficio(["supervisor", "supervisora"], "supervisión", "f");
oficio(["encargado", "encargada"], "responsable", "m");
oficio(["presidente", "presidenta"], "presidencia", "f");
oficio(["tesorero", "tesorera"], "tesorería", "f");
oficio(["agricultor", "agricultora"], "agricultura", "f");
oficio(["ganadero", "ganadera"], "ganadería", "f");
oficio(["escultor", "escultora"], "escultura", "f");
oficio(["pintor", "pintora"], "pintura", "f");
oficio(["actor", "actriz"], "interpretación", "f");
oficio(["bailarín", "bailarina"], "danza", "f");

// Adjetivos de dos terminaciones: concuerdan con el oficio que sustituyen. clave (cualquier forma) -> [masculino, femenino]
const ADJETIVOS: Record<string, [string, string]> = {};
const adjetivo = (formas: string[], m: string, f: string) => formas.forEach((x) => (ADJETIVOS[x] = [m, f]));
const par = (m: string, f: string) => adjetivo([m, f], m, f);
par("gráfico", "gráfica"); par("financiero", "financiera"); par("aeronáutico", "aeronáutica"); par("sanitario", "sanitaria");
par("físico", "física"); par("eléctrico", "eléctrica"); par("privado", "privada");
par("rehabilitador", "rehabilitadora"); par("técnico", "técnica"); par("jurídico", "jurídica"); par("clínico", "clínica");
par("deportivo", "deportiva"); par("hotelero", "hotelera"); par("inmobiliario", "inmobiliaria"); par("mecánico", "mecánica");
par("tecnológico", "tecnológica"); par("logístico", "logística"); par("informático", "informática"); par("normativo", "normativa");
par("público", "pública"); par("especializado", "especializada"); par("administrativo", "administrativa");
adjetivo(["agrónomo", "agrónoma"], "agronómico", "agronómica");

// Sin concordancia posible: se sustituyen por una forma sin género.
const FIJOS: Record<string, string> = {
  autónomo: "por cuenta propia", autónoma: "por cuenta propia", asociado: "associate", asociada: "associate", interino: "en interinidad", interina: "en interinidad",
};
const FRASES: [RegExp, string][] = [
  [/\bsocio director\b|\bsocia directora\b/gi, "partner de dirección"],
  [/\bejecutiv[oa] de cuentas\b/gi, "account executive"],
  [/\bagente inmobiliari[oa]\b/gi, "agente del sector inmobiliario"],
  [/\bguía turístic[oa]\b/gi, "guía de turismo"],
  [/\bingenier[oa] naval inspector[a]? de buques\b/gi, "ingeniería naval (inspección de buques)"],
  [/^asociad[oa] de\b/i, "associate de"],
  [/\bauxiliar administrativ[oa]\b/gi, "auxiliar de administración"],
  [/\bdueñ[oa] de\b/gi, "titular de"],
  [/\btécnic[oa] de\b/gi, "personal técnico de"],
  [/\boperari[oa] de\b/gi, "personal operario de"],
  [/\boperador[a]? de cámara\b/gi, "operación de cámara"],
  [/\bgraduad[oa] social\b/gi, "graduación social"],
  [/\s+(femenin[oa]|masculin[oa])\b/gi, ""],
];
const CORTES = new Set(["de", "del", "en", "para", "con", "y", "e", "a", "al", "por", "o", "u"]);
const capitalizar = (s: string) => (s ? s[0].toLocaleUpperCase("es") + s.slice(1) : s);

/** Cargo sin marca de género. Lo desconocido pasa tal cual: marcasRol() dice si queda algo. */
export function rolNeutro(rol: string): string {
  let texto = rol.trim().replace(/\s+/g, " ");
  for (const [re, por] of FRASES) texto = texto.replace(re, por);
  let genero: "m" | "f" = "f";
  let sigueOficio = false;
  const salida = texto.split(/(\s+)/).map((t) => {
    if (!t.trim()) return t;
    const [, antes, nucleo, despues] = t.match(/^([("«¿]*)(.*?)([),.;:)»?]*)$/u)!;
    const clave = nucleo.toLowerCase();
    if (antes.includes("(")) sigueOficio = false;
    let nuevo = nucleo;
    if (OFICIOS[clave] && !(sigueOficio && ADJETIVOS[clave])) {
      [nuevo, genero] = OFICIOS[clave];
      sigueOficio = true;
    } else if (FIJOS[clave]) nuevo = FIJOS[clave];
    else if (sigueOficio && ADJETIVOS[clave]) nuevo = ADJETIVOS[clave][genero === "m" ? 0 : 1];
    else if (CORTES.has(clave)) sigueOficio = false;
    if (despues) sigueOficio = false;
    return `${antes}${nuevo}${despues}`;
  }).join("");
  return capitalizar(salida);
}

const NEUTRAS = new Set(Object.values(OFICIOS).map(([n]) => n));
/** Oficios con género que quedan en un cargo (lista vacía = neutro). */
export function marcasRol(rol: string): string[] {
  return [...rol.matchAll(PALABRA)].map((m) => m[0].toLowerCase()).filter((w) => OFICIOS[w] && !ADJETIVOS[w] && !NEUTRAS.has(w));
}

// ---------------------------------------------------------------- detector en texto libre
const FEM = ["abogada", "arquitecta", "asesora", "asociada", "adjunta", "becaria", "cofundadora", "fundadora", "directora", "diseñadora",
  "desarrolladora", "ingeniera", "investigadora", "médica", "psicóloga", "fotógrafa", "profesora", "programadora", "traductora",
  "vendedora", "socia", "propietaria", "funcionaria", "interina", "compañera", "amiga", "dueña", "monitora", "montadora",
  "preparadora", "coordinadora", "creadora", "enfermera", "anestesióloga", "jefa", "empleada", "cocinera", "camarera",
  "correctora", "redactora", "entrenadora", "organizadora", "operaria", "auditora", "emprendedora", "trabajadora", "mentora",
  "inspectora", "ejecutiva", "secretaria", "chica", "señora", "madre", "esposa", "novia", "viuda", "mujer", "ella", "hija",
  "museóloga", "mediadora", "formadora", "ilustradora", "banquera", "abuela", "hermana", "tía", "empresaria", "autora",
  "experta", "doctora", "apasionada", "implicada"];
// También son nombres de empresa o adjetivos ("consultora", "gestión administrativa"): solo cuentan al empezar frase o tras "soy/como".
const FEM_AMBIGUA = ["consultora", "gestora", "aseguradora", "promotora", "productora", "distribuidora", "importadora", "operadora",
  "editora", "administrativa"];
const MASC = ["abogado", "arquitecto", "asesor", "asociado", "adjunto", "becario", "cofundador", "fundador", "director", "diseñador",
  "desarrollador", "ingeniero", "investigador", "médico", "psicólogo", "fotógrafo", "profesor", "programador", "traductor",
  "vendedor", "socio", "propietario", "funcionario", "interino", "compañero", "amigo", "dueño", "monitor", "montador",
  "preparador", "coordinador", "creador", "enfermero", "anestesiólogo", "jefe", "empleado", "cocinero", "camarero", "corrector",
  "redactor", "entrenador", "organizador", "operario", "auditor", "emprendedor", "trabajador", "mentor", "inspector", "ejecutivo",
  "consultor", "gestor", "editor", "administrativo", "secretario", "chico", "señor", "padre", "esposo", "marido", "novio", "viudo",
  "hombre", "hijo", "abuelo", "hermano", "tío", "empresario", "autor", "productor", "banquero", "museólogo"];
// Participios y adjetivos que hablan de la persona cuando van tras "soy/estoy/es…".
const ADJ = ["encantado", "graduado", "nacido", "especializado", "cansado", "interesado", "motivado", "agradecido", "dispuesto",
  "convencido", "acostumbrado", "harto", "orgulloso", "casado", "soltero", "divorciado", "jubilado", "desempleado", "autónomo",
  "cualificado", "titulado", "licenciado", "extranjero", "emocionado", "ilusionado", "sola", "experto", "apasionado", "implicado"];
const adjFem = (m: string) => (m.endsWith("o") ? `${m.slice(0, -1)}a` : m);
const set = (xs: string[]) => new Set(xs.map(sinAcentos));
const FEM_SOLO = set(FEM), FEM_AMB = set(FEM_AMBIGUA), MASC_SET = set(MASC), ADJ_SET = set([...ADJ, ...ADJ.map(adjFem)]);
// "soy", "es", "como"…: la frase describe a alguien.
const MARCADORES = new Set(["soy", "eres", "es", "esta", "estoy", "fui", "fue", "era", "estaba", "estuve", "ser", "siendo", "estar", "estando",
  "como", "siento", "encuentro", "ando", "sigo", "quedo", "considero", "considera", "sido", "estado", "resulta", "muy",
  "estaria", "estarias", "seria", "serias"]);
const PATRON_FIJO = [/\bagente inmobiliari[oa]\b/iu, /\bguía turístic[oa]\b/iu,
  /\b(mujeres|hombres|chicas|chicos|femenin[oa]s?|masculin[oa]s?|feminista)\b/iu, /\b(sra|sr|doña|don)\.?\s+\p{Lu}/u,
  /(?<![\p{L}])[ÉÉé]l(?![\p{L}])/u];

/** Marcas de género de quien se describe (lista vacía = neutro). */
export function marcasGenero(texto: string): string[] {
  const hallazgos: string[] = [];
  for (const re of PATRON_FIJO) { const m = texto.match(re); if (m && m[0] !== "El") hallazgos.push(m[0].toLowerCase()); }
  const toks = [...texto.matchAll(PALABRA)].map((m) => ({ w: m[0], n: sinAcentos(m[0]), i: m.index ?? 0 }));
  toks.forEach((t, k) => {
    if (/^\/(a|o|as|os|ora|ra|na)(?![\p{L}])/u.test(texto.slice(t.i + t.w.length))) return; // "Cofundador/a": forma inclusiva
    const previo = texto.slice(0, t.i).replace(/\s+$/, "");
    const inicioFrase = previo === "" || /[.;:(«"¿¡\n—]$/.test(previo);
    const marca = toks.slice(Math.max(0, k - 3), k).some((a) => MARCADORES.has(a.n) && !/[.;:]/.test(texto.slice(a.i + a.w.length, t.i)));
    if (FEM_SOLO.has(t.n)) hallazgos.push(t.w.toLowerCase());
    else if ((FEM_AMB.has(t.n) || MASC_SET.has(t.n)) && (inicioFrase || marca)) hallazgos.push(t.w.toLowerCase());
    else if (ADJ_SET.has(t.n) && marca) hallazgos.push(t.w.toLowerCase());
  });
  return [...new Set(hallazgos)];
}

// ---------------------------------------------------------------- edad
const NO_EDAD = String.raw`(?!\s+(de\s+(experiencia|profesi[oó]n|carrera|trayectoria|trabajo|servicio|oficio)|trabajando|dedicad|ejerciendo|llev))`;
const EDAD = [
  new RegExp(String.raw`\b(tengo|tiene|ten[ií]a|tuve|cumplo|cumpl[ií]|cumple|cumpli[oó])\s+\d{1,2}\s+a[ñn]os?\b${NO_EDAD}`, "iu"),
  /\b\d{1,2}\s+años?\s+de\s+edad\b/iu,
  new RegExp(String.raw`\b(de|con|a\s+mis|a\s+los|a\s+sus)\s+\d{2}\s+a[ñn]os?\b${NO_EDAD}`, "iu"),
  /\b(nací|nacido|nacida|nace|nació)\s+(en\s+)?(el\s+)?(\d{1,2}\s+de\s+\p{L}+\s+de\s+)?(19|20)\d{2}\b/iu,
  /\b(19[3-9]\d|200\d)\s*\(\s*\d{2}\s+años\s*\)/iu,
  /\b(veinteañer[oa]|treintañer[oa]|cuarentón|cuarentona|cincuentón|cincuentona|sesentón|sesentona|jubilad[oa]|adolescente|anciano|anciana|abuel[oa])\b/iu,
  /\b(joven|jóvenes|juvenil|juventud|veterano|veterana|edadismo|edad)\b/iu,
  // "pasados los 30", "después de los 50", "a partir de los cuarenta": la edad sin decir "años".
  /\b(pasad[oa]s|despu[eé]s\s+de|a\s+partir\s+de|m[aá]s\s+all[aá]\s+de|cerca\s+de|rozando|superad[oa]s|cumplid[oa]s|antes\s+de)\s+los\s+(\d{2}|veinte|treinta|cuarenta|cincuenta|sesenta)\b(?!\s*(%|€|años\s+de|d[ií]as|minutos|kil|km|metros|empleados|personas))/iu,
  // "con los 40", "en mis 30": la década sola, cerrando frase o seguida de un nexo.
  /\b(los|mis|tus|sus)\s+(20|30|40|50|60|veinte|treinta|cuarenta|cincuenta|sesenta)(\s+(y\s+pocos|largos|y\s+tantos))?(?=\s*([.,;:)!?»]|$)|\s+(y|o|pero|cuando|sin|con|que|me|te|se)\b)/iu,
];
/** Marcas de edad: años de edad, año de nacimiento, "joven"… ("10 años de experiencia" y Junior/Senior no cuentan). */
export function marcasEdad(texto: string): string[] {
  return EDAD.map((re) => texto.match(re)?.[0]).filter((x): x is string => !!x).map((x) => x.toLowerCase());
}

/** Quita del texto las frases que dicen la edad. */
export function quitarEdad(texto: string): string {
  return EDAD.reduce((t, re) => t.replace(new RegExp(re.source, `${re.flags.replace("g", "")}g`), " "), texto);
}
