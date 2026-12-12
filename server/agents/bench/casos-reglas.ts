// Banco de casos para medir el motor SIN clave de Claude (modo reglas): 14 usuarios ficticios con la entrevista
// que haría el alta (qué busca, qué ofrece) y qué sería un buen match y qué uno absurdo.
// Criterio automatizable: una propuesta es "buena" si el rol actual, un puesto pasado, el sector o el tema de
// mentoría de la persona propuesta casa con `bueno`; "absurda" si casa con `absurdo` y no con `bueno`.
import type { PerfilTexto } from "../personas.ts";

export type Caso = {
  id: string;
  titulo: string;
  perfil: PerfilTexto;
  bueno: RegExp;   // sobre rol + puestos + sector + tema de mentoría (sin tildes, minúsculas)
  absurdo: RegExp; // cosas que no tienen nada que ver con lo que busca
};

const u = (id: string, rol: string, nivel: string, ciudad: string, busca: string[], ofrece: string[], extra: Partial<PerfilTexto> = {}): PerfilTexto =>
  ({ id, rol, nivel, ciudad, busca, ofrece, ...extra });

export const CASOS: Caso[] = [
  {
    id: "U-C01", titulo: "Consultora de estrategia -> producto en fintech",
    perfil: u("U-C01", "Consultora de estrategia", "Intermedio", "Madrid",
      ["Busco pasar de consultoría a producto en una fintech: alguien que haya hecho ese salto y me cuente cómo"],
      ["Puedo ayudar con análisis de mercado y modelos de negocio"]),
    bueno: /product manager|product owner|head of product|\bcpo\b|fintech|pagos/, absurdo: /ingenier[oa] de caminos|arquitect|fisio|cociner|cocinero|sumiller|musico|guia tur|enferm/,
  },
  {
    id: "U-C02", titulo: "CEO no técnica busca cofundador técnico (CTO)",
    perfil: u("U-C02", "Cofundadora de una startup de logística", "Senior", "Barcelona",
      ["Necesito un cofundador técnico, alguien que haya sido CTO o liderado el desarrollo de un producto desde cero"],
      ["Puedo ayudar con ventas B2B y con levantar la primera ronda"]),
    bueno: /\bcto\b|cofundador|cofundadora|desarrollador|full stack|ingenier[oa] de software|programador|\bengineer\b/, absurdo: /cociner|sumiller|enferm|guia tur|abogad|fisio|museol|traduc/,
  },
  {
    id: "U-C03", titulo: "Directora de marca quiere conocer diseñadores UX",
    perfil: u("U-C03", "Directora de marca en una startup", "Manager", "Barcelona",
      ["Quiero contratar diseñadores UX senior y que alguien me cuente cómo montar un equipo de diseño de producto"],
      ["Puedo ayudar con posicionamiento de marca y marketing de producto"]),
    bueno: /dise[nñ]ador|dise[nñ]adora|\bux\b|director de arte|ilustrador|ilustradora|diseno (digital|grafico|de producto)/, absurdo: /ingenier[oa] de caminos|fisio|enferm|cociner|anestesi|medico|abogad|auditor/,
  },
  {
    id: "U-C04", titulo: "Analista de finanzas quiere entrar en venture capital / PE",
    perfil: u("U-C04", "Analista de banca de inversión", "Junior", "Madrid",
      ["Quiero entrar en un fondo de venture capital o private equity. Busco a alguien que haya hecho ese paso desde banca"],
      ["Puedo ayudar con modelos financieros y valoraciones"]),
    bueno: /private equity|venture|asociad[oa] de inversion|banquero|banca privada|inversion inmobiliaria|inversor|capital riesgo/, absurdo: /cociner|fisio|enferm|sumiller|guia tur|museol|fotograf|musico/,
  },
  {
    id: "U-C05", titulo: "Ingeniera quiere emprender en salud digital",
    perfil: u("U-C05", "Ingeniera biomédica", "Intermedio", "Valencia",
      ["Quiero montar una startup de salud digital y busco hablar con alguien que haya fundado o trabajado en healthtech"],
      ["Puedo ayudar con análisis de señales y validación clínica"]),
    bueno: /salud digital|healthtech|medtech|clinical|medical|bioinform|biomedic|investigacion clinica|salud mental/, absurdo: /cociner|arquitect|sumiller|musico|traduc|fotograf|guia tur|logistic/,
  },
  {
    id: "U-C06", titulo: "Nuevo manager de ingeniería busca mentor de liderazgo",
    perfil: u("U-C06", "Ingeniero de software", "Senior", "Madrid",
      ["Acabo de pasar a liderar un equipo de 8 personas y busco un mentor que haya hecho de CTO o director de ingeniería y me enseñe a liderar"],
      ["Puedo ayudar con arquitectura de software y entrevistas técnicas"]),
    bueno: /\bcto\b|director|head of|responsable de equipo|\bceo\b|jefe de|jefa de|lider|\bmanager\b|gerente/, absurdo: /becari|auxiliar|operari|camarer|recepcion|dependient/,
  },
  {
    id: "U-C07", titulo: "Analista de datos junior -> senior en data science",
    perfil: u("U-C07", "Analista de datos junior", "Junior", "Valencia",
      ["Quiero pasar de junior a senior en datos: alguien que lleve años como data scientist y me diga qué estudiar y cómo preparar entrevistas"],
      ["Puedo ayudar con SQL y dashboards"]),
    bueno: /dato|\bdata\b|cientifico|bioinformatic|\bbi\b|machine learning/, absurdo: /cociner|sumiller|abogad|fisio|guia tur|museol|fotograf|traduc|enfermer/,
  },
  {
    id: "U-C08", titulo: "Abogada quiere pasar a compliance en banca",
    perfil: u("U-C08", "Abogada asociada", "Intermedio", "Madrid",
      ["Quiero dejar el despacho y pasar a compliance o cumplimiento normativo en un banco. Busco a alguien que ya esté ahí"],
      ["Puedo ayudar con contratos mercantiles y regulación"]),
    bueno: /cumplimiento|compliance|banca|banco|regulat|auditor|riesgos|finanz/, absurdo: /cociner|fisio|sumiller|musico|fotograf|guia tur|ingenier[oa] de caminos|agronom/,
  },
  {
    id: "U-C09", titulo: "Desarrollador junior quiere entrar en empresa de producto",
    perfil: u("U-C09", "Desarrollador backend junior", "Junior", "Granada",
      ["Quiero pasar de consultora a una empresa de producto y preparar entrevistas de diseño de sistemas con alguien que trabaje de ingeniero en una gran tecnológica"],
      ["Puedo ayudar a quien empiece a programar"]),
    bueno: /desarrollador|desarrolladora|ingenier[oa] de software|\bengineer\b|\bsre\b|qa automation|programador|programadora|\bcto\b|full stack|backend|front-end/, absurdo: /cociner|sumiller|abogad|fisio|guia tur|museol|enfermer|fotograf/,
  },
  {
    id: "U-C10", titulo: "Periodista -> comunicación en una ONG",
    perfil: u("U-C10", "Periodista", "Senior", "Sevilla",
      ["Quiero pasar del periodismo a la comunicación de una ONG o fundación y busco a alguien que dirija comunicación en el tercer sector"],
      ["Puedo ayudar con redacción, notas de prensa y gestión de crisis"]),
    bueno: /comunicaci|fundaci|tercer sector|cooperacion|\bong\b|inclusion digital/, absurdo: /cociner|ingenier[oa]|fisio|sumiller|anestesi|aeronaut|enfermer|programador/,
  },
  {
    id: "U-C11", titulo: "Chef quiere abrir restaurante y busca socio inversor",
    perfil: u("U-C11", "Jefe de cocina", "Manager", "San Sebastián",
      ["Quiero abrir mi propio restaurante y busco un socio inversor o alguien que ya haya montado uno"],
      ["Puedo ayudar con cocina, carta y gestión de equipos de sala"]),
    bueno: /restaur|hosteler|hotel|inversi|propietari|cofundador|ceo|cociner|sumiller|jefe de cocina|vino|eventos/, absurdo: /ingenier[oa] de caminos|auditor|bioinform|investigador|aeronaut|abogad|desarrollador/,
  },
  {
    id: "U-C12", titulo: "Ingeniero industrial -> energías renovables",
    perfil: u("U-C12", "Ingeniero industrial", "Intermedio", "Bilbao",
      ["Quiero cambiar a energías renovables, fotovoltaica o eólica, y busco a alguien que ya trabaje en ese sector"],
      ["Puedo ayudar con procesos industriales y mejora continua"]),
    bueno: /renovab|fotovolt|eolic|energ|electric|offshore|solar/, absurdo: /cociner|sumiller|abogad|periodis|fotograf|guia tur|museol|traduc/,
  },
  {
    id: "U-C13", titulo: "Growth marketer -> ventas B2B en SaaS",
    perfil: u("U-C13", "Responsable de growth", "Intermedio", "Madrid",
      ["Quiero pasar de marketing a ventas B2B en una empresa SaaS: alguien que lleve cuentas o dirija ventas en software"],
      ["Puedo ayudar con captación de leads y SEO"]),
    bueno: /ventas|account executive|ejecutivo de cuentas|customer success|saas|growth|director comercial|directora comercial/, absurdo: /cociner|ingenier[oa] de caminos|fisio|anestesi|aeronaut|museol|agronom/,
  },
  {
    id: "U-C14", titulo: "Investigadora postdoc -> industria farmacéutica / datos clínicos",
    perfil: u("U-C14", "Investigadora postdoctoral en biología", "Intermedio", "Barcelona",
      ["Quiero salir de la academia a la industria farmacéutica o a data science clínico y busco a alguien que haya hecho ese salto"],
      ["Puedo ayudar con análisis estadístico y diseño de experimentos"]),
    bueno: /farmac|pharma|medical|clinical|clinica|data scientist|ciencia de datos|bioinformatic|biotecnolog|oncolog|\bmsl\b/, absurdo: /cociner|sumiller|ingenier[oa] de caminos|fotograf|guia tur|musico|dependient/,
  },
];

// Pool sintético de Nova (como lo guarda nova-pool.ts: solo cargo, años, ciudad, carrera).
export const NOVA_PRUEBA = [
  { profileId: "t1", nombre: "Ana M.", cargo: "Head of Product at Bizum", empresa: "Bizum", ciudad: "Madrid, Spain", anos: 12, carrera: "ADE" },
  { profileId: "t2", nombre: "Pablo R.", cargo: "Senior Product Manager | Payments", empresa: "Stripe", ciudad: "Madrid, Spain", anos: 8, carrera: "Ingeniería informática" },
  { profileId: "t3", nombre: "Lucía F.", cargo: "CTO & Co-founder at Medtech", empresa: "Medtech", ciudad: "Valencia, Spain", anos: 14, carrera: "Ingeniería informática" },
  { profileId: "t4", nombre: "Iván G.", cargo: "Senior UX Designer", empresa: "Glovo", ciudad: "Barcelona, Spain", anos: 9, carrera: "Diseño" },
  { profileId: "t5", nombre: "Marta S.", cargo: "Venture Capital Associate", empresa: "Seaya", ciudad: "Madrid, Spain", anos: 4, carrera: "Finanzas" },
  { profileId: "t6", nombre: "Raúl T.", cargo: "Senior Data Scientist", empresa: "Cabify", ciudad: "Madrid, Spain", anos: 10, carrera: "Matemáticas" },
  { profileId: "t7", nombre: "Elena V.", cargo: "Compliance Officer at Santander", empresa: "Santander", ciudad: "Madrid, Spain", anos: 11, carrera: "Derecho" },
  { profileId: "t8", nombre: "Jorge L.", cargo: "Civil Engineer", empresa: "Ferrovial", ciudad: "Madrid, Spain", anos: 15, carrera: "Ingeniería de caminos" },
  { profileId: "t9", nombre: "Nuria P.", cargo: "Head of Sales at Cabify", empresa: "Cabify", ciudad: "Madrid, Spain", anos: 13, carrera: "ADE" },
  { profileId: "t10", nombre: "Álvaro B.", cargo: "Photovoltaic Project Engineer", empresa: "Iberdrola", ciudad: "Bilbao, Spain", anos: 9, carrera: "Ingeniería industrial" },
  { profileId: "t11", nombre: "Sara D.", cargo: "Pharma Medical Advisor", empresa: "Roche", ciudad: "Barcelona, Spain", anos: 7, carrera: "Farmacia" },
  { profileId: "t12", nombre: "Hugo C.", cargo: "Barista", empresa: "Café X", ciudad: "Madrid, Spain", anos: 2, carrera: null },
];
