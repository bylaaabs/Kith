// Grafo de caminos (GET /api/grafo): tú en el centro, tus kith alrededor y, colgando de cada kith, las personas de su red
// que te podría presentar (ocultas: solo su frase y el porqué, nunca nombre ni empresa). De cada oculta, cuántos caminos
// más se abren detrás. Lo calcula el mismo puntuador de las presentaciones (server/agents/presentaciones.ts), sin Claude.
//
// Demo del equipo (angel1, antonio1, alvaro1, solo con atajos): sus cuentas son nuevas y no tienen red, así que cada una
// toma prestada la red de una persona del kit con muchas conexiones sembradas (red-sembrada.json). Así, al conectar dos
// del equipo, a cada uno le sale el árbol de la otra persona. Nada se guarda: el grafo se calcula en cada petición.
import type { DB } from "./db.ts";
import type { Persona } from "./kit.ts";
import { sugerirPresentaciones, porquePara, UMBRAL, type Sugerencia } from "../agents/presentaciones.ts";
import { frases } from "../agents/charla-plantilla.ts";

type Fila = Record<string, any>;

export type DepsGrafo = {
  db: DB;
  personas: () => Persona[];
  usuario: (id: string) => Fila | undefined;
  /** Posición en el equipo de la demo (0, 1, 2…) o undefined si no es del equipo o no hay atajos. */
  indiceEquipo: (id: string) => number | undefined;
};

export const OCULTOS_POR_KITH = 2;
// Personas del trío de la demo de presentaciones (Thomas, Carla, Rubén): no se prestan, ya tienen su papel.
const NO_PRESTAR = new Set(["R031", "R037", "R038"]);

export function montarGrafo(d: DepsGrafo) {
  const q = (sql: string) => d.db.prepare(sql);
  const conexionesDe = (id: string) =>
    (q("SELECT id, a, b FROM conexiones WHERE a = ? OR b = ? ORDER BY cuando DESC").all(id, id) as Fila[]);
  const redReal = (id: string) => conexionesDe(id).map((c) => (c.a === id ? c.b : c.a) as string);

  // Personas del kit con más conexiones sembradas, de más a menos (la primera, para el primero del equipo).
  let prestables: string[] | null = null;
  function dobles() {
    if (prestables) return prestables;
    const grado = new Map<string, number>();
    for (const c of q("SELECT a, b FROM conexiones WHERE id LIKE 'Cs%'").all() as Fila[])
      for (const x of [c.a, c.b] as string[]) grado.set(x, (grado.get(x) ?? 0) + 1);
    prestables = [...grado.entries()].filter(([id]) => !NO_PRESTAR.has(id)).sort((x, y) => y[1] - x[1] || x[0].localeCompare(y[0])).map(([id]) => id);
    return prestables;
  }
  const dobleDe = (id: string) => {
    const i = d.indiceEquipo(id);
    return i == null ? undefined : dobles()[i];
  };
  // Red de alguien para el grafo: la suya y, si es del equipo de la demo, también la de su doble del kit.
  const redDe = (id: string) => {
    const doble = dobleDe(id);
    return doble ? [...new Set([...redReal(id), ...redReal(doble).filter((x) => x !== id)])] : redReal(id);
  };

  // Hasta 2 personas de la red de `otro` que encajan con lo que busca `yo` (las de `vistos` no se repiten).
  function sugerirPara(yo: string, otro: string, vistos = new Set<string>()): Sugerencia[] {
    const equipo = d.indiceEquipo(yo) != null || d.indiceEquipo(otro) != null;
    // En la demo del equipo no se filtra por comunidad: cada uno eligió la suya en el alta y la red prestada es de Nova.
    const personas = d.personas().map((p) => (equipo ? { ...p, comunidades: undefined } : p));
    const porId = new Map(personas.map((p) => [p.id, p]));
    const yoP = porId.get(yo), otroP = porId.get(otro);
    if (!yoP || !otroP) return [];
    const mios = new Set([yo, ...redReal(yo)]);
    // Solo el sentido «otro te presenta a alguien de su red»: tu red no cuenta aquí.
    const red = (id: string) => (id === yo ? [] : redDe(id).filter((x) => !mios.has(x) && !vistos.has(x)));
    let sug: Sugerencia[] = [];
    for (const umbral of equipo ? [UMBRAL, 3, 0] : [UMBRAL]) {
      sug = sugerirPresentaciones({ a: yoP, b: otroP, personas, redDe: red, umbral }).filter((s) => s.a_quien === yo);
      if (sug.length) break;
    }
    // Demo del equipo: si el puntuador no encuentra nada (perfiles de prueba muy cortos), las personas de esa red
    // que más palabras comparten con lo que buscas, con la primera frase de en qué pueden ayudar. Nunca vacío.
    if (equipo && !sug.length) {
      const busca = palabrasDe(Object.values(yoP.campos).join(" "));
      sug = red(otro).map((id) => porId.get(id)).filter((p): p is Persona => !!(p?.campos.p22_tema_mentoria?.trim() || p?.campos.p22_puede_ayudar?.trim()))
        .map((p) => ({ p, n: [...palabrasDe(p.campos.p22_puede_ayudar + " " + p.campos.p22_tema_mentoria)].filter((x) => busca.has(x)).length }))
        .sort((x, y) => y.n - x.n || x.p.id.localeCompare(y.p.id)).slice(0, OCULTOS_POR_KITH)
        .map(({ p }) => {
          // El tema de mentoría es texto libre (más concreto); si no hay, la primera opción de en qué puede ayudar.
          const campo = p.campos.p22_tema_mentoria?.trim() ? "p22_tema_mentoria" as const : "p22_puede_ayudar" as const;
          const texto = (frases(p.campos[campo])[0] ?? p.campos[campo]).slice(0, 140).trim();
          return { presenta: otro, a_quien: yo, presentado: p.id, puntos: 0, porque: "", cita: { campo, texto }, lo_que_busca: "" };
        });
    }
    return sug.slice(0, OCULTOS_POR_KITH);
  }

  function ver(yo: string) {
    const u = d.usuario(yo) ?? {};
    const mios = new Set([yo, ...redReal(yo)]);
    const vistos = new Set<string>();

    const kith = conexionesDe(yo).map((c) => {
      const otro = (c.a === yo ? c.b : c.a) as string;
      const o = d.usuario(otro) ?? {};
      let ocultos: Fila[] = [];
      {
        const sug = sugerirPara(yo, otro, vistos);
        ocultos = sug.slice(0, OCULTOS_POR_KITH).map((s, i) => {
          vistos.add(s.presentado);
          const detras = redDe(s.presentado).filter((x) => !mios.has(x) && x !== otro).length;
          return {
            id: `${c.id}-${i + 1}`,
            cita: s.cita.texto,
            porque: porquePara("recibes", { cita: s.cita.texto, busca: s.lo_que_busca, presenta: o.nombre }),
            caminos: detras,
          };
        });
      }
      return {
        conexion_id: c.id, id: otro, nombre: o.nombre ?? "",
        ...(o.foto_url ? { foto_url: o.foto_url } : {}),
        ocultos,
      };
    });
    return { yo: { id: yo, nombre: u.nombre ?? "" }, kith };
  }

  return { ver, redDe, sugerirPara };
}

// Palabras de más de 3 letras, sin tildes, para la coincidencia de la demo.
const palabrasDe = (t: string) =>
  new Set(String(t ?? "").toLowerCase().normalize("NFD").replace(/[\u0300-\u036f]/g, "").split(/[^a-zñ]+/).filter((w) => w.length > 3));
