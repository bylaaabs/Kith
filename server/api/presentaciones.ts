// Presentaciones de tu red (contrato v1.4 de shared/api.md): 24 h después de un café entre Ana y Bruno,
// sugiere presentar a alguien de la red de uno a otro. Ana = presentas, Bruno = recibes, Carla = te_presentan.
// Sin el sí de Carla no se comparte nada de ella con Bruno, y el puesto de nadie se ve antes del café.
import { readFileSync, existsSync } from "node:fs";
import { sugerirPresentaciones, porquePara, type Papel, type Sugerencia } from "../agents/presentaciones.ts";
import type { DB } from "./db.ts";
import type { Persona } from "./kit.ts";

type Fila = Record<string, any>;
type Ctx = { yo: string; body: Fila; params: string[]; query: URLSearchParams };
export type Ruta = [string, RegExp, (c: Ctx) => unknown, boolean?];

// Marca de las propuestas que son un café de presentación: no cuentan en las semanales. Es a ciegas, como cualquier
// otro café: Bruno y Carla no ven el nombre del otro hasta el tap (solo la frase y quién os presenta).
export const EVENTO_PRESENTACION = "presentacion";
export const DIAS_SEMILLA = 7;
const HORAS_ESPERA = 24;
const RUTA_RED_SEMBRADA = new URL("../data/demo/red-sembrada.json", import.meta.url);

type Deps = {
  db: DB;
  ahora: () => number;
  atajosDemo: boolean;
  aceptaCarlaMs: number;
  falla: (codigo: number, mensaje: string) => never;
  nuevoId: (prefijo: string) => string;
  usuario: (id: string) => Fila | undefined;
  revelada: (id: string) => Fila;
  controlado: (id: string) => boolean; // alguien usa ahora su token (por ejemplo "Ver como Carla")
  personas: () => Persona[];
  insertarPropuesta: (pm: any, extra: { evento?: string; resp?: number }) => string;
  crearQuedada: (p: Fila) => string;
  aceptarKith: (quedadaId: string, quien: string) => void;
  programar: (fn: () => void | Promise<void>, ms?: number) => void;
  /** Demo del equipo (atajos): sugerencias para `yo` desde la red de `otro`, o null para el cálculo normal. */
  sugerirDemo?: (yo: string, otro: string) => Sugerencia[] | null;
  /** Demo del equipo: esa conexión no espera las 24 h para dar presentaciones. */
  sinEspera?: (a: string, b: string) => boolean;
};

export function montarPresentaciones(d: Deps) {
  const { db, ahora, falla } = d;
  const q = (sql: string) => db.prepare(sql);

  // Mi red = con quién tengo una conexión (todas vienen de un tap).
  const redDe = (id: string) =>
    (q("SELECT a, b FROM conexiones WHERE a = ? OR b = ?").all(id, id) as Fila[]).map((c) => (c.a === id ? c.b : c.a) as string);

  // Bloqueos (en los dos sentidos): quien bloquea no vuelve a ver a esa persona en ninguna presentación, ni ella a él.
  const bloqueadosDe = (id: string) =>
    (q("SELECT usuario, bloqueado FROM bloqueos WHERE usuario = ? OR bloqueado = ?").all(id, id) as Fila[]).map((b) => (b.usuario === id ? b.bloqueado : b.usuario) as string);
  const hayBloqueo = (p: Fila) => {
    const ids = [p.presenta, p.a_quien, p.presentado];
    const marcas = ids.map(() => "?").join(", ");
    return !!q(`SELECT 1 FROM bloqueos WHERE presentacion_id = ? OR (usuario IN (${marcas}) AND bloqueado IN (${marcas})) LIMIT 1`).get(p.id, ...ids, ...ids);
  };

  // ---------- Generar (perezoso, a las 24 h del café) ----------
  function generarPara(yo: string) {
    const limite = new Date(ahora() - HORAS_ESPERA * 3600000).toISOString();
    const pendientes = (q(`SELECT * FROM conexiones WHERE (a = ? OR b = ?)
                          AND id NOT IN (SELECT conexion_id FROM presentaciones_hechas)`).all(yo, yo) as Fila[])
      .filter((c) => c.cuando <= limite || !!d.sinEspera?.(c.a, c.b));
    if (!pendientes.length) return;
    const personas = d.personas();
    for (const c of pendientes) {
      q("INSERT OR IGNORE INTO presentaciones_hechas VALUES (?)").run(c.id);
      const a = personas.find((p) => p.id === c.a), b = personas.find((p) => p.id === c.b);
      if (!a || !b) continue;
      const bloqueados = [...bloqueadosDe(a.id), ...bloqueadosDe(b.id)];
      const demo = d.sugerirDemo ? [d.sugerirDemo(a.id, b.id), d.sugerirDemo(b.id, a.id)] : [null, null];
      const sugerencias = demo[0] || demo[1]
        ? [...(demo[0] ?? []), ...(demo[1] ?? [])].filter((s) => !bloqueados.includes(s.presentado))
        : sugerirPresentaciones({ a, b, personas, redDe, bloqueados });
      for (const s of sugerencias) {
        q(`INSERT INTO presentaciones (id, conexion_id, presenta, a_quien, presentado, porque, cita, creada) VALUES (?, ?, ?, ?, ?, ?, ?, ?)`)
          .run(d.nuevoId("S"), c.id, s.presenta, s.a_quien, s.presentado, s.porque, JSON.stringify({ ...s.cita, busca: s.lo_que_busca }), ahora());
      }
    }
  }

  // ---------- Vistas por papel ----------
  // El puesto y la empresa van vacíos hasta el café (en Mi red, después del tap, sí).
  const sinPuesto = (id: string) => ({ ...d.revelada(id), puesto: "", empresa: "" });

  // Cada papel lee su porqué, de tú: Ana "Carla dice… y Bruno busca…", Bruno "Alguien de la red de Ana dice…",
  // Carla "Bruno busca… y tú dices…". Filas antiguas sin cita guardada: el porqué de Ana.
  function porqueDe(p: Fila, papel: Papel): string {
    let cita: { texto?: string; busca?: string } = {};
    try { cita = JSON.parse(p.cita ?? "{}") ?? {}; } catch { /* fila antigua */ }
    if (!cita.texto) return p.porque;
    const nombre = (id: string) => d.revelada(id).nombre as string | undefined;
    // Café a ciegas: ni Bruno ni Carla leen el nombre del otro hasta el tap.
    const ciego = aCiegas(p);
    return porquePara(papel, {
      cita: cita.texto, busca: cita.busca, presenta: nombre(p.presenta),
      recibe: ciego ? undefined : nombre(p.a_quien), presentado: ciego ? undefined : nombre(p.presentado),
      aceptada: p.estado === "aceptada" && !ciego,
    });
  }
  // Con café, Bruno y Carla son anónimos el uno para el otro hasta que el tap los conecta.
  const seConocen = (x: string, y: string) => !!q("SELECT 1 FROM conexiones WHERE (a = ? AND b = ?) OR (a = ? AND b = ?)").get(x, y, y, x);
  const aCiegas = (p: Fila) => !!p.con_cafe && !seConocen(p.a_quien, p.presentado);

  function citaDe(p: Fila): string | undefined {
    try { const c = JSON.parse(p.cita ?? "{}"); return typeof c?.texto === "string" && c.texto ? c.texto : undefined; } catch { return undefined; }
  }

  function ver(p: Fila, yo: string) {
    const papel: Papel = yo === p.presenta ? "presentas" : yo === p.a_quien ? "recibes" : "te_presentan";
    // `cita` (v1.5): la frase literal de Carla para Ana, para Carla y para Bruno tras el sí de Carla.
    const texto = citaDe(p);
    const verCita = texto && (papel !== "recibes" || p.estado === "aceptada");
    const base = { id: p.id, conexion_id: p.conexion_id, porque: porqueDe(p, papel), ...(verCita ? { cita: texto } : {}), con_cafe: !!p.con_cafe };
    if (yo === p.presenta) {
      return { ...base, papel: "presentas", estado: p.estado, otra: sinPuesto(p.presentado), ...(p.pedida ? { pedida: true } : {}) };
    }
    if (yo === p.a_quien) {
      // Bruno no ve el rechazo ni a Carla hasta que ella acepta; con café, ni entonces: la ve en el tap.
      const aceptada = p.estado === "aceptada";
      const verla = aceptada && !aCiegas(p);
      return {
        ...base, papel: "recibes", estado: p.estado === "rechazada" ? "propuesta" : p.estado,
        ...(p.pedida ? { pedida: true } : {}),
        ...(verla ? { otra: sinPuesto(p.presentado) } : {}),
        ...(aceptada && p.quedada_id ? { quedada_id: p.quedada_id } : {}),
      };
    }
    // Carla no tiene ese café en su red: necesita saber quién la presenta (Ana, que sí está en su red).
    // Con café, Carla tampoco sabe quién es Bruno hasta el tap: decide por lo que busca y por quién la presenta.
    return { ...base, papel: "te_presentan", estado: p.estado, ...(aCiegas(p) ? {} : { otra: sinPuesto(p.a_quien) }), presenta: sinPuesto(p.presenta), ...(p.quedada_id ? { quedada_id: p.quedada_id } : {}) };
  }

  // Carla no sabe que existe hasta que Ana presenta; quien no está en la presentación tampoco.
  function deLaPersona(id: string, yo: string): Fila {
    const p = q("SELECT * FROM presentaciones WHERE id = ?").get(id) as Fila | undefined;
    const involucrado = p && [p.presenta, p.a_quien, p.presentado].includes(yo);
    if (!p || !involucrado || (yo === p.presentado && p.estado === "sugerida") || hayBloqueo(p)) return falla(404, "No encuentro esa presentación.");
    return p;
  }
  const actual = (id: string) => q("SELECT * FROM presentaciones WHERE id = ?").get(id) as Fila;

  function listar(yo: string) {
    generarPara(yo);
    return (q(`SELECT * FROM presentaciones WHERE (presenta = ? OR a_quien = ? OR presentado = ?) ORDER BY creada, id`).all(yo, yo, yo) as Fila[])
      .filter((p) => (p.presentado !== yo || p.estado !== "sugerida") && !hayBloqueo(p))
      .map((p) => ver(p, yo));
  }

  // ---------- Acciones ----------
  function presentar(yo: string, id: string, body: Fila) {
    const p = deLaPersona(id, yo);
    if (yo !== p.presenta) falla(403, "Solo quien tiene el contacto puede presentarlo.");
    if (typeof body.con_cafe !== "boolean") falla(400, "Falta con_cafe: true o false.");
    if (p.estado !== "sugerida") falla(409, "Esta presentación ya está hecha.");
    q("UPDATE presentaciones SET estado = 'propuesta', con_cafe = ? WHERE id = ?").run(body.con_cafe ? 1 : 0, p.id);
    // Carla es del kit y nadie contesta por ella: acepta sola a los pocos segundos (solo la demo).
    // Si alguien la maneja desde un móvil ("Ver como Carla"), no contesta sola: decide quien la ve.
    const sola = () => d.atajosDemo && !!d.usuario(p.presentado)?.kit && !d.controlado(p.presentado);
    if (sola()) d.programar(() => { if (sola()) contestar(p.id, true); }, d.aceptaCarlaMs);
    return ver(actual(p.id), yo);
  }

  function contestar(id: string, acepta: boolean) {
    const p = actual(id);
    if (!p || p.estado !== "propuesta") return; // alguien contestó antes
    q("UPDATE presentaciones SET estado = ? WHERE id = ?").run(acepta ? "aceptada" : "rechazada", id);
    if (acepta && p.con_cafe) cafeDirecto(p);
  }

  function responder(yo: string, id: string, body: Fila) {
    const p = deLaPersona(id, yo);
    if (yo !== p.presentado) falla(403, "Solo la persona presentada puede contestar.");
    if (typeof body.acepta !== "boolean") falla(400, "Falta acepta: true o false.");
    if (p.estado !== "propuesta") falla(409, "Ya has contestado a esta presentación.");
    contestar(id, body.acepta);
    return ver(actual(id), yo);
  }

  // Bruno se lo pide a Ana: marca pedida y Ana lo ve en su tarjeta. Repetirlo no avisa dos veces.
  function pedir(yo: string, id: string) {
    const p = deLaPersona(id, yo);
    if (yo !== p.a_quien) falla(403, "Solo quien recibe la presentación puede pedirla.");
    if (p.estado !== "sugerida") falla(409, "Esta presentación ya no está pendiente de Ana.");
    q("UPDATE presentaciones SET pedida = 1 WHERE id = ?").run(id);
    return ver(actual(id), yo);
  }

  // Café entre Bruno y Carla, sin algoritmo: no cuenta en las 3 semanales y es a ciegas (se ven en el tap).
  function cafeDirecto(p: Fila) {
    const pid = d.insertarPropuesta({
      a: p.a_quien, b: p.presentado, puntuacion: 0, puntuacion_a: 0, puntuacion_b: 0, verificada: true, citas: [],
      // Bruno (a) y Carla (b) leen cada uno el suyo, sin el nombre del otro (a ciegas hasta el tap).
      porque_para_a: porqueDe({ ...p, estado: "aceptada" }, "recibes"), porque_para_b: porqueDe({ ...p, estado: "aceptada" }, "te_presentan"), pregunta: "¿Qué te gustaría contarle?",
    }, { evento: EVENTO_PRESENTACION, resp: 1 });
    const qid = d.crearQuedada(q("SELECT * FROM propuestas WHERE id = ?").get(pid) as Fila);
    q("UPDATE presentaciones SET quedada_id = ? WHERE id = ?").run(qid, p.id);
    // Si Carla es del kit, aunque alguien la vea desde un móvil, acepta la propuesta de Kith.
    if (d.usuario(p.presentado)?.kit) d.programar(() => d.aceptarKith(qid, p.presentado));
  }

  // Bloquear y denunciar desde una tarjeta: bloquea a la persona de la que trata (Ana y Bruno, a Carla; Carla, a Bruno),
  // la presentación desaparece para los tres y nunca más sale otra entre ellos. Si Carla aún no había contestado, cuenta como un no
  // (sea quien sea quien bloquea: así su "sí" automático de la demo ya no crea el café). Si ya había café directo, se cancela.
  // La denuncia queda en la base para revisarla a mano.
  function bloquear(yo: string, id: string, body: Fila) {
    const p = deLaPersona(id, yo);
    const bloqueado = yo === p.presentado ? p.a_quien : p.presentado;
    q("INSERT OR REPLACE INTO bloqueos (usuario, bloqueado, presentacion_id, denuncia, en) VALUES (?, ?, ?, ?, ?)")
      .run(yo, bloqueado, p.id, body.denuncia === false ? 0 : 1, ahora());
    if (p.estado === "propuesta") contestar(p.id, false);
    if (p.quedada_id) {
      q(`UPDATE quedadas SET estado = 'cancelada', llegado_a = 0, llegado_b = 0, ni_a = NULL, ni_b = NULL, acepta_a = 0, acepta_b = 0
         WHERE id = ? AND estado NOT IN ('cancelada', 'conectados')`).run(p.quedada_id);
    }
    return { ok: true };
  }

  // ---------- Demo ----------
  // Retrasa 24 h una conexión, o sin conexion_id todas las del usuario de las últimas 24 h: en la demo
  // se hace un tap nuevo y luego se adelanta, y la presentación sembrada no puede depender de cuál fue la última.
  function adelantar(yo: string, body: Fila) {
    if (!d.atajosDemo) falla(404, "Ruta no encontrada.");
    const desde = new Date(ahora() - HORAS_ESPERA * 3600000).toISOString();
    const filas = (body.conexion_id
      ? q("SELECT id, cuando FROM conexiones WHERE id = ? AND (a = ? OR b = ?)").all(String(body.conexion_id), yo, yo)
      : q("SELECT id, cuando FROM conexiones WHERE (a = ? OR b = ?) AND cuando > ?").all(yo, yo, desde)) as Fila[];
    if (!filas.length && body.conexion_id) falla(404, "No encuentro esa conexión.");
    for (const c of filas) q("UPDATE conexiones SET cuando = ? WHERE id = ?").run(new Date(Date.parse(c.cuando) - HORAS_ESPERA * 3600000).toISOString(), c.id);
    return { ok: true };
  }

  const rutas: Ruta[] = [
    ["GET", /^\/api\/presentaciones$/, ({ yo }) => listar(yo)],
    ["POST", /^\/api\/presentaciones\/([^/]+)\/presentar$/, ({ yo, body, params }) => presentar(yo, params[0], body)],
    ["POST", /^\/api\/presentaciones\/([^/]+)\/responder$/, ({ yo, body, params }) => responder(yo, params[0], body)],
    ["POST", /^\/api\/presentaciones\/([^/]+)\/pedir$/, ({ yo, params }) => pedir(yo, params[0])],
    ["POST", /^\/api\/presentaciones\/([^/]+)\/bloquear$/, ({ yo, body, params }) => bloquear(yo, params[0], body)],
    ["POST", /^\/api\/demo\/adelantar$/, ({ yo, body }) => adelantar(yo, body)],
  ];
  return { rutas };
}

// Mi red de demo (solo con DEMO=1): los encuentros de server/data/demo/red-sembrada.json y el café de la pareja,
// el único que está pendiente de presentaciones (el resto ya pasó y no genera nada).
export function sembrarRedDemo(db: DB, ahora: () => number) {
  if (!existsSync(RUTA_RED_SEMBRADA)) return;
  if (db.prepare("SELECT 1 FROM conexiones WHERE id LIKE 'Cs%' LIMIT 1").get()) return;
  const red = JSON.parse(readFileSync(RUTA_RED_SEMBRADA, "utf8"));
  const insC = db.prepare("INSERT OR IGNORE INTO conexiones (id, a, b, donde, cuando, origen, comunidad) VALUES (?, ?, ?, ?, ?, 'encuentro', ?)");
  // La comunidad del encuentro sale de dónde fue ("Comunidad Nova" → Nova), no de la primera que compartan.
  const comunidadDe = (c: any): string | null => c.comunidad ?? (/nova/i.test(String(c.donde ?? "")) ? "Nova" : null);
  const hecha = db.prepare("INSERT OR IGNORE INTO presentaciones_hechas VALUES (?)");
  const hace = (ms: number) => new Date(ahora() - ms).toISOString();
  db.exec("BEGIN");
  red.conexiones.forEach((c: any, i: number) => {
    const id = `Cs${String(i + 1).padStart(4, "0")}`;
    insC.run(id, c.a, c.b, c.donde, hace(c.hace_semanas * DIAS_SEMILLA * 86400000), comunidadDe(c));
    hecha.run(id);
  });
  const { pareja } = red;
  insC.run("Cs-pareja", pareja.a, pareja.b, pareja.donde, hace(pareja.hace_horas * 3600000), comunidadDe(pareja));
  db.exec("COMMIT");
}
