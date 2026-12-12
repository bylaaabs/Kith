// Trío de demo: genera server/data/demo/red-sembrada.json (Mi red de demo + pareja + presentaciones esperadas).
//
//   node server/agents/trio-demo.ts        # reescribe el JSON (determinista: mismo kit, mismo fichero)
//
// Formato de red-sembrada.json (la siembra en la base de datos la hace el servidor, solo con DEMO=1):
//   {
//     "persona_demo": "R007",                  // la persona con la que se entra en la demo
//     "umbral": 7,                             // puntos mínimos usados para elegir el trío
//     "conexiones": [                          // encuentros verificados de demo (origen "encuentro")
//       { "a": "R007", "b": "R018",            // ids del kit; se siembran como pareja de usuarios
//         "tipo": "Amigos/as o conocidos/as de la ciudad", // tipo de relación en relaciones.json (nunca "Contacto online sin trato")
//         "cercania": "Débil",
//         "donde": "Comunidad Nova",           // texto del encuentro
//         "hace_semanas": 5 }                  // 2 a 8; cuando = ahora - hace_semanas
//     ],
//     "pareja": {                              // el café de la demo: se siembra aparte, "cuando" = ahora - hace_horas
//       "a": "R007", "b": "R013", "hace_horas": 2, "donde": "Comunidad Nova",
//       "sentidos": 1                          // 2 si salen buenas presentaciones en los dos sentidos, 1 si solo en uno
//     },
//     "presentaciones": [                      // lo que debe salir 24 h después (sugerirPresentaciones sobre esta red)
//       { "presenta": "R007", "a_quien": "R013", "presentado": "R182", "puntos": 10.5,
//         "porque": "Dice «…» y … busca «…».", "cita": { "campo": "rol_actual", "texto": "…" } }
//     ]
//   }
// Roles en la demo: Ana = presenta, Bruno = a_quien, Carla = presentado. La pareja no entra en "conexiones":
// es el café recién tomado cuyas 24 h se adelantan. Las conexiones de la pareja con otros SÍ están dentro
// (redDe de la pareja sale de ellas), y nadie de la pareja ya está en la red del otro.
import { writeFileSync, mkdirSync } from "node:fs";
import { fileURLToPath } from "node:url";
import path from "node:path";
import { dataset, type Persona, type Relacion } from "./personas.ts";
import { sugerirPresentaciones, UMBRAL, type Sugerencia } from "./presentaciones.ts";

export const PERSONA_DEMO = "R031"; // Thomas L. (abogado): su café con R038 lo propone el motor y su red tiene a Carla V. (private equity)
export const SIN_TRATO = "Contacto online sin trato";
const HACE_HORAS_PAREJA = 2;

export type ConexionDemo = { a: string; b: string; tipo: string; cercania: string; donde: string; hace_semanas: number };
export type RedSembrada = {
  persona_demo: string;
  umbral: number;
  conexiones: ConexionDemo[];
  pareja: { a: string; b: string; hace_horas: number; donde: string; sentidos: 1 | 2 };
  presentaciones: Sugerencia[];
};

export function construirRed(personas: Persona[], relaciones: Relacion[], demo = PERSONA_DEMO, umbral = UMBRAL): RedSembrada {
  const reales = relaciones.filter((r) => r.tipo !== SIN_TRATO);
  const conexiones: ConexionDemo[] = reales.map((r, i) => ({
    a: r.a, b: r.b, tipo: r.tipo, cercania: r.cercania, donde: "Comunidad Nova", hace_semanas: 2 + (i % 7),
  }));

  const red = new Map<string, Set<string>>();
  const vincular = (x: string, y: string) => red.set(x, (red.get(x) ?? new Set()).add(y));
  for (const r of reales) { vincular(r.a, r.b); vincular(r.b, r.a); }
  const redDe = (id: string) => [...(red.get(id) ?? [])];

  const a = personas.find((p) => p.id === demo);
  if (!a) throw new Error(`No existe la persona de demo ${demo}`);

  // La pareja: quien no está en la red de la persona de demo y da las mejores presentaciones.
  // Primero las que salen en los dos sentidos; si ninguna, la de mejor encaje en uno.
  const candidatas = personas
    .filter((x) => x.id !== demo && !redDe(demo).includes(x.id))
    .map((x) => {
      const s = sugerirPresentaciones({ a, b: x, personas, redDe, umbral });
      const ida = s.filter((y) => y.presenta === demo);
      const vuelta = s.filter((y) => y.presenta === x.id);
      return { x, s, sentidos: (ida.length && vuelta.length ? 2 : 1) as 1 | 2, total: s.reduce((t, y) => t + y.puntos, 0) };
    })
    .filter((c) => c.s.length > 0)
    .sort((p, q) => q.sentidos - p.sentidos || q.total - p.total || p.x.id.localeCompare(q.x.id));
  const elegida = candidatas[0];
  if (!elegida) throw new Error(`Con umbral ${umbral} nadie da presentaciones a ${demo}: baja el umbral o cambia de persona`);

  return {
    persona_demo: demo,
    umbral,
    conexiones,
    pareja: { a: demo, b: elegida.x.id, hace_horas: HACE_HORAS_PAREJA, donde: "Comunidad Nova", sentidos: elegida.sentidos },
    presentaciones: elegida.s,
  };
}

export const RUTA_JSON = path.join(path.dirname(fileURLToPath(import.meta.url)), "../data/demo/red-sembrada.json");

if (process.argv[1] && path.resolve(process.argv[1]) === fileURLToPath(import.meta.url)) {
  const { personas, relaciones } = dataset();
  const red = construirRed(personas, relaciones);
  mkdirSync(path.dirname(RUTA_JSON), { recursive: true });
  writeFileSync(RUTA_JSON, JSON.stringify(red, null, 2) + "\n");
  const por = new Map(personas.map((p) => [p.id, p]));
  console.log(`${red.conexiones.length} conexiones; pareja ${red.pareja.a} + ${red.pareja.b} (${red.pareja.sentidos} sentido/s)`);
  for (const s of red.presentaciones)
    console.log(`  ${por.get(s.presenta)!.nombre} presenta a ${por.get(s.presentado)!.nombre} con ${por.get(s.a_quien)!.nombre} (${s.puntos}): ${s.porque}`);
}
