// Gracias con rasgo (contrato v1.5 de shared/api.md): después del café, das las gracias nombrando 1 o 2 rasgos
// verdaderos y, si quieres, una frase. Quien la recibe puede contestar con un toque ("Me ha alegrado el día").
// Sin "leído" ni rachas. Para el motor es la señal positiva más fuerte. Solo existe después del tap: la identidad ya es pública.
import { limpiarTextoLibre } from "../agents/anonimato.ts";
import type { DB } from "./db.ts";
import type { Senal } from "./motor-stub.ts";

type Fila = Record<string, any>;
type Ctx = { yo: string; body: Fila; params: string[]; query: URLSearchParams };
export type Ruta = [string, RegExp, (c: Ctx) => unknown, boolean?];

export const RASGOS = ["generosidad", "claridad", "franqueza", "paciencia", "me_hizo_pensar"] as const;
const MAX_TEXTO = 200;
const REACCIONES = new Set(["alegrado"]);

type Deps = {
  db: DB;
  ahora: () => number;
  demo: boolean;
  graciasKitMs: number;
  falla: (codigo: number, mensaje: string) => never;
  nuevoId: (prefijo: string) => string;
  usuario: (id: string) => Fila | undefined;
  revelada: (id: string) => Fila;
  programar: (fn: () => void | Promise<void>, ms?: number) => void;
  registrarSenal: (s: Senal) => void;
};

// Rasgo fijo por persona del kit: la demo devuelve siempre las mismas gracias.
function hash(s: string): number {
  let h = 0;
  for (const c of s) h = (h * 31 + c.codePointAt(0)!) >>> 0;
  return h;
}
export const rasgoDeKit = (personaId: string) => RASGOS[hash(personaId) % RASGOS.length];

export function montarGracias(d: Deps) {
  const { db, ahora, falla } = d;
  const q = (sql: string) => db.prepare(sql);

  function ver(g: Fila) {
    return {
      id: g.id, conexion_id: g.conexion_id, de: d.revelada(g.de), a: d.revelada(g.a),
      rasgos: JSON.parse(g.rasgos) as string[],
      ...(g.texto ? { texto: g.texto } : {}),
      ...(g.reaccion ? { reaccion: g.reaccion } : {}),
      creada: new Date(g.creada).toISOString(),
    };
  }
  const deConexion = (conexion: string, de: string) => q("SELECT * FROM gracias WHERE conexion_id = ? AND de = ?").get(conexion, de) as Fila | undefined;

  function rasgosValidos(v: unknown): string[] {
    if (!Array.isArray(v) || v.length < 1 || v.length > 2) return falla(400, "Elige uno o dos rasgos.");
    if (!v.every((r) => typeof r === "string" && (RASGOS as readonly string[]).includes(r))) return falla(400, `Rasgo desconocido. Valen: ${RASGOS.join(", ")}.`);
    if (new Set(v).size !== v.length) return falla(400, "No repitas rasgos.");
    return v as string[];
  }

  function insertar(conexion: string, de: string, a: string, rasgos: string[], texto: string | null): Fila {
    q("INSERT OR IGNORE INTO gracias (id, conexion_id, de, a, rasgos, texto, creada) VALUES (?, ?, ?, ?, ?, ?, ?)")
      .run(d.nuevoId("G"), conexion, de, a, JSON.stringify(rasgos), texto, ahora());
    return deConexion(conexion, de)!;
  }

  function enviar(yo: string, conexionId: string, body: Fila) {
    const c = q("SELECT * FROM conexiones WHERE id = ?").get(conexionId) as Fila | undefined;
    if (!c || (c.a !== yo && c.b !== yo)) return falla(404, "No encuentro esa conexión.");
    const rasgos = rasgosValidos(body.rasgos);
    if (body.texto != null && typeof body.texto !== "string") falla(400, "texto tiene que ser texto.");
    const otro = (c.a === yo ? c.b : c.a) as string;
    // Ya las diste: la misma fila (repetir no envía dos veces ni cambia lo que dijiste).
    const ya = deConexion(c.id, yo);
    if (ya) return ver(ya);
    const propios = [d.usuario(yo)?.nombre, d.usuario(yo)?.empresa].filter(Boolean) as string[];
    const texto = typeof body.texto === "string" ? limpiarTextoLibre(body.texto, propios, MAX_TEXTO) || null : null;
    const g = insertar(c.id, yo, otro, rasgos, texto);
    d.registrarSenal({ de: yo, a: otro, tipo: "gracias" });
    // Demo: la persona del kit no tiene móvil y devuelve las gracias sola a los pocos segundos.
    if (d.demo && d.usuario(otro)?.kit && !otro.startsWith("U")) {
      d.programar(() => {
        if (deConexion(c.id, otro)) return;
        insertar(c.id, otro, yo, [rasgoDeKit(otro)], null);
        d.registrarSenal({ de: otro, a: yo, tipo: "gracias" });
      }, d.graciasKitMs);
    }
    return ver(g);
  }

  function listar(yo: string) {
    const filas = (sql: string) => (q(sql).all(yo) as Fila[]).map(ver);
    return {
      recibidas: filas("SELECT * FROM gracias WHERE a = ? ORDER BY creada DESC, rowid DESC"),
      enviadas: filas("SELECT * FROM gracias WHERE de = ? ORDER BY creada DESC, rowid DESC"),
    };
  }

  // Solo quien la recibe contesta, una vez; quien la envió lo ve en sus enviadas. No hay estado de leído.
  function reaccionar(yo: string, id: string, body: Fila) {
    const g = q("SELECT * FROM gracias WHERE id = ?").get(id) as Fila | undefined;
    if (!g || (g.de !== yo && g.a !== yo)) return falla(404, "No encuentro esas gracias.");
    if (g.a !== yo) falla(403, "Solo quien recibe las gracias puede contestar.");
    if (!REACCIONES.has(String(body.reaccion))) falla(400, "reaccion tiene que ser \"alegrado\".");
    q("UPDATE gracias SET reaccion = ? WHERE id = ? AND reaccion IS NULL").run(String(body.reaccion), id);
    return ver(q("SELECT * FROM gracias WHERE id = ?").get(id) as Fila);
  }

  const rutas: Ruta[] = [
    ["POST", /^\/api\/conexiones\/([^/]+)\/gracias$/, ({ yo, body, params }) => enviar(yo, params[0], body)],
    ["GET", /^\/api\/gracias$/, ({ yo }) => listar(yo)],
    ["POST", /^\/api\/gracias\/([^/]+)\/reaccion$/, ({ yo, body, params }) => reaccionar(yo, params[0], body)],
  ];
  return { rutas };
}
