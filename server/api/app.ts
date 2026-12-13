// Servidor HTTP de Kith: contrato v1.2 de shared/api.md.
import http from "node:http";
import { randomBytes, randomUUID } from "node:crypto";
import { abrirDB, type DB } from "./db.ts";
import { dataset, type Persona } from "./kit.ts";
import { crearMotor, type Motor, type MotorConEstado, type PropuestaMotor } from "./motor.ts";
import { aportes, aPorcentaje, encajeEstimado, etiquetarTexto, etiquetasEnCache, type Etiquetado } from "./aportes.ts";
import { aLocal, km, LOCAL_CERCA, LOCAL_EVENTO, NOVA_HOUSE, ordenarLocales, ubicacionDe, zona, type LocalFila, type Punto } from "./locales.ts";
import { COMUNIDAD_POR_DEFECTO, comunidadEnComun, comunidadPrincipal, comunidadesDe, compartenComunidad, esComunidad, nombreComunidad } from "./comunidades.ts";
import { montarGrafo } from "./grafo.ts";
import { EVENTO_PRESENTACION, montarPresentaciones, sembrarRedDemo } from "./presentaciones.ts";
import { montarGracias } from "./gracias.ts";
import { CAMPOS_PRIVADOS, depurar, esAnonimo, identificables, limpiarTextoLibre, nivelVisible, problemas, rolVisible } from "../agents/anonimato.ts";
import { charlaSegura, plantillaCharla, type Charla } from "../agents/charla-plantilla.ts";
import { disponibilidadPorDefecto, horaParaQuedada, horaValida, huecosDelPar, normalizarDisponibilidad } from "./huecos.ts";
import { configLimites, crearLimites, ipDe, textoEspera, type ConfigLimites, type Veredicto } from "./limites.ts";
import { crearPresupuesto, lectorGastoAgentes, TOPE_USUARIO_USD } from "./gasto.ts";
import { AUDIENCIAS_POR_DEFECTO, clavesDeApple, ErrorApple, verificarIdentityToken, type ObtenerClaves } from "./apple.ts";

export type Opciones = {
  db?: string;               // ruta del SQLite (":memory:" en los tests)
  demo?: boolean;            // DEMO=1: sin red, todo con el stub
  retrasoKitMs?: number;     // cuánto tardan en contestar las personas del kit
  ventanaTapMs?: number;     // los dos taps deben llegar en menos de esto
  equipoDemo?: string;       // correos del equipo de la demo, separados por comas (si no, DEMO_EQUIPO)
  ventanaAgitarMs?: number;  // dos agitados emparejan si están a ± esto (5 s)
  esperaAgitarMs?: number;   // cuánto espera un agitado a que llegue otro
  kitAgita?: boolean;        // si nadie más agita, empareja con alguien del kit (por defecto solo en demo)
  esperaPropuestaMs?: number; // cuánto espera un agitado emparejado a que exista la propuesta
  motorTimeoutMs?: number;
  aceptaCarlaMs?: number;    // cuánto tarda Carla (persona del kit) en aceptar una presentación (3 s)
  graciasKitMs?: number;     // cuánto tarda una persona del kit en devolver las gracias en la demo (3 s)
  ahora?: () => number;
  limites?: Partial<ConfigLimites>; // límite de ritmo: sin esta opción está apagado (index.ts lo enciende salvo KITH_LIMITES=0)
  presupuestoUsuarioUsd?: number;   // tope de Claude por persona y día (KITH_PRESUPUESTO_USUARIO_USD, 0,10 $ por defecto)
  leerGastoUsd?: () => number;      // gasto total de Claude hasta ahora (por defecto, el que apunta server/agents/comun.ts)
  motorReal?: Motor;                // solo tests: motor "real" inyectado
  appleVerificar?: boolean;         // KITH_APPLE_VERIFICAR=1: el alta exige identity_token válido de Apple
  appleClaves?: ObtenerClaves;      // solo tests: claves públicas de Apple
  appleAudiencias?: string[];       // bundle ids válidos (KITH_APPLE_AUDIENCIAS, separados por comas)
};

type Fila = Record<string, any>;
type Ctx = { yo: string; token: string; body: Fila; params: string[]; query: URLSearchParams };
class ErrorHttp extends Error {
  codigo: number;
  reintentarS?: number;
  constructor(codigo: number, mensaje: string, reintentarS?: number) { super(mensaje); this.codigo = codigo; this.reintentarS = reintentarS; }
}
const falla = (codigo: number, mensaje: string): never => { throw new ErrorHttp(codigo, mensaje); };

// Entradas de texto: tipo y longitud se comprueban en la frontera; un tipo raro es un 400, nunca un 500.
function texto(v: unknown, campo: string, max: number, vacioOk = false): string {
  if (typeof v !== "string") return falla(400, `${campo} tiene que ser texto.`);
  const t = v.trim();
  if (!t && !vacioOk) return falla(400, `Falta ${campo}.`);
  if (t.length > max) return falla(400, `${campo} es demasiado largo (máximo ${max} caracteres).`);
  return t;
}
const textoOpc = (v: unknown, campo: string, max: number) => (v == null ? "" : texto(v, campo, max, true));
// Contacto que la persona decide dar a sus kith (solo se ve después del tap). "" o null lo quita.
const RE_EMAIL = /^[^\s@]+@[^\s@]+\.[^\s@]{2,}$/;
export function normalizarContacto(v: unknown, previo: { linkedin?: string; email?: string }): { linkedin?: string; email?: string } {
  if (v === null) return {};
  if (typeof v !== "object" || Array.isArray(v)) return falla(400, "contacto tiene que ser { linkedin?, email? }.");
  const c = v as Record<string, unknown>, sale = { ...previo };
  if ("linkedin" in c) {
    const t = textoOpc(c.linkedin, "linkedin", 200);
    if (!t) delete sale.linkedin;
    else {
      const usuario = t.replace(/^(https?:\/\/)?([a-z]{2,3}\.)?linkedin\.com\/in\//i, "").replace(/^@/, "").replace(/[/?#].*$/, "");
      if (!/^[\p{L}\p{N}_%-]{3,100}$/u.test(usuario)) falla(400, "Ese LinkedIn no parece válido: pega tu enlace linkedin.com/in/…");
      sale.linkedin = `https://www.linkedin.com/in/${usuario}`;
    }
  }
  if ("email" in c) {
    const t = textoOpc(c.email, "email", 254).toLowerCase();
    if (!t) delete sale.email;
    else if (!RE_EMAIL.test(t)) falla(400, "Ese correo no parece válido.");
    else sale.email = t;
  }
  return sale;
}
function listaTextos(v: unknown, campo: string, max = 400): string[] {
  if (!Array.isArray(v)) return falla(400, `${campo} tiene que ser una lista de frases.`);
  return v.slice(0, 20).map((t) => (typeof t === "string" ? t.slice(0, max) : falla(400, `${campo} tiene que ser una lista de frases.`)));
}

export const VERSION = "1.4";
const POR_SEMANA = 3;
const RADIO_EVENTO_M = 250;
const MAX_CUERPO = 64 * 1024;
const MAX_ITEMS = 6; // frases de busca/ofrece que se guardan
const MAX_BUSCA_REPASO = 3;
const ACTIVO_MS = 3 * 60_000; // un token usado en los últimos 3 min cuenta como "alguien lo maneja"

export function semanaISO(ms: number): string {
  const d = new Date(ms);
  const dia = (d.getUTCDay() + 6) % 7;
  const jueves = new Date(Date.UTC(d.getUTCFullYear(), d.getUTCMonth(), d.getUTCDate() - dia + 3));
  const enero = new Date(Date.UTC(jueves.getUTCFullYear(), 0, 4));
  const n = 1 + Math.round(((jueves.getTime() - enero.getTime()) / 86400000 - 3 + ((enero.getUTCDay() + 6) % 7)) / 7);
  return `${jueves.getUTCFullYear()}-W${String(n).padStart(2, "0")}`;
}

const nuevoId = (prefijo: string) => `${prefijo}${randomUUID().replace(/-/g, "").slice(0, 10)}`;
function historialValido(h: unknown): { quien: "agente" | "yo"; texto: string }[] {
  if (h == null) return [];
  if (!Array.isArray(h) || h.length > 60) return falla(400, "historial tiene que ser una lista de hasta 60 turnos.");
  return h.map((t) => {
    if (!t || typeof t !== "object" || (t.quien !== "agente" && t.quien !== "yo") || typeof t.texto !== "string" || t.texto.length > 3000) {
      return falla(400, "Cada turno del historial necesita quien (agente o yo) y texto.");
    }
    return { quien: t.quien as "agente" | "yo", texto: t.texto };
  });
}
// Día del calendario en Madrid ("2026-12-13"): se compara como texto.
const DIA_MADRID = new Intl.DateTimeFormat("en-CA", { timeZone: "Europe/Madrid", year: "numeric", month: "2-digit", day: "2-digit" });
const diaMadrid = (ms: number) => DIA_MADRID.format(ms);
const json = (s: string | null | undefined, def: any = []) => { try { return s ? JSON.parse(s) : def; } catch { return def; } };

export async function crearApp(o: Opciones = {}) {
  const ahora = o.ahora ?? (() => Date.now());
  const cfg = {
    demo: o.demo ?? process.env.DEMO === "1",
    retrasoKit: o.retrasoKitMs ?? Number(process.env.KIT_RETRASO_MS ?? 1500), // corto: en la demo no hay pantallas muertas
    ventanaTap: o.ventanaTapMs ?? 30000,
    ventanaAgitar: o.ventanaAgitarMs ?? 5000,
    // En la demo, quien agita solo recibe el agitado del kit a los ~2,5 s: creíble y sin esperar de más.
    esperaAgitar: o.esperaAgitarMs ?? ((o.demo ?? process.env.DEMO === "1") || process.env.ATAJOS_DEMO === "1" ? 2500 : 6000),
    esperaPropuesta: o.esperaPropuestaMs ?? 6000,
    aceptaCarla: o.aceptaCarlaMs ?? Number(process.env.CARLA_ACEPTA_MS ?? 3000),
    graciasKit: o.graciasKitMs ?? Number(process.env.GRACIAS_KIT_MS ?? 3000),
    atajosDemo: (o.demo ?? process.env.DEMO === "1") || process.env.ATAJOS_DEMO === "1",
    kitAgita: false,
  };
  // Equipo de la demo (solo con atajos): los correos de DEMO_EQUIPO (separados por comas, en el .env del servidor,
  // nunca en el repo) forman un grupo que se recibe entre sí y puede reiniciar la demo desde Yo. Sin DEMO_EQUIPO,
  // vale cualquier nombre que acabe en 1 («angel1», «Álvaro Carpintero 1»…; sin mayúsculas, tildes ni espacios).
  // La demo es un sandbox cerrado: el equipo solo se ve entre sí, con cartas directas que crecen al darse de alta otro.
  const correosEquipo = new Set(String(o.equipoDemo ?? process.env.DEMO_EQUIPO ?? "").split(",").map((e) => e.trim().toLowerCase()).filter(Boolean));
  const NOMBRES_EQUIPO = new Set(["angel1", "antonio1", "alvaro1"]);
  const normalizarDemo = (t: unknown) => String(t ?? "").normalize("NFD").replace(/[\u0300-\u036f\s]/g, "").toLowerCase();
  const esEquipo = (u: Fila | undefined) => !!u && !u.kit && cfg.atajosDemo && (correosEquipo.size
    ? correosEquipo.has(String(u.email ?? "").trim().toLowerCase())
    : NOMBRES_EQUIPO.has(normalizarDemo(u.nombre)) || /[a-z]1$/.test(normalizarDemo(u.nombre)));
  // Modo ultra demo: los del equipo solo se emparejan entre sí (cartas, sala del evento, agitar y tap), nunca con el kit.
  const soloEquipo = (yo: string) => esEquipo(usuario(yo));
  // Posición en el equipo por orden de alta: decide qué red del kit le presta el grafo (server/api/grafo.ts).
  const indiceEquipo = (id: string) => {
    if (!soloEquipo(id)) return undefined;
    const i = (q("SELECT * FROM usuarios WHERE kit = 0 ORDER BY rowid").all() as Fila[]).filter(esEquipo).findIndex((f) => f.id === id);
    return i < 0 ? undefined : i;
  };
  // Fuera de la demo, agitar solo empareja a quien agita. En la demo (DEMO=1 o ATAJOS_DEMO=1) o con KIT_AGITA=1,
  // si nadie agita contigo, alguien del kit te devuelve el agitado: agitar siempre acaba en un match.
  cfg.kitAgita = o.kitAgita ?? (process.env.KIT_AGITA === "1" || (cfg.atajosDemo && process.env.KIT_AGITA !== "0"));
  const db: DB = abrirDB(o.db ?? ":memory:");
  const q = (sql: string) => db.prepare(sql);
  // Con ATAJOS_DEMO=1 (servidor real con los atajos para ensayar) también: así Ana y Bruno traen su café de ayer.
  if (cfg.atajosDemo) sembrarRedDemo(db, ahora);
  // db.ts siembra 40 personas del kit en el evento E001 para que la sala no salga vacía: eso es solo de la demo.
  // En modo real la sala y los asistentes son solo quienes han hecho check-in de verdad.
  else db.prepare("DELETE FROM checkins WHERE usuario IN (SELECT id FROM usuarios WHERE kit = 1)").run();

  // ---------- Límites de ritmo, presupuesto por persona y Apple ----------
  const limites = o.limites ? crearLimites(configLimites(o.limites), ahora) : undefined;
  const presupuesto = crearPresupuesto(db, o.leerGastoUsd ?? (await lectorGastoAgentes()),
    o.presupuestoUsuarioUsd ?? (Number(process.env.KITH_PRESUPUESTO_USUARIO_USD) || TOPE_USUARIO_USD), ahora);
  const appleVerificar = o.appleVerificar ?? process.env.KITH_APPLE_VERIFICAR === "1";
  const appleClaves = o.appleClaves ?? clavesDeApple(ahora);
  const appleAudiencias = o.appleAudiencias ?? (process.env.KITH_APPLE_AUDIENCIAS?.split(",").map((x) => x.trim()).filter(Boolean) ?? AUDIENCIAS_POR_DEFECTO);

  // ---------- Personas para el motor (kit + usuarios reales) ----------
  function personaDeUsuario(u: Fila): Persona {
    const busca = json(u.busca).join(". "), ofrece = json(u.ofrece).join("; ");
    return {
      id: u.id, nombre: u.nombre, ciudad: u.ciudad, area: u.sector, seniority: u.nivel,
      campos: {
        rol_actual: u.puesto, trayectoria: ofrece, p09_reto_profesional: busca, p10_objetivos: busca, p11_conexiones_que_buscas: busca,
        p12_mayor_frustracion: "", p22_puede_ayudar: ofrece, p22_tema_mentoria: ofrece, p25_que_te_hace_contestar: u.regla ?? "",
      },
      empresasObjetivo: [], historial: [], contratando: "", mensajesMes: "",
      // La empresa del usuario también es identificable: sin esto el filtro anti-identificación no la protege.
      empresaActual: u.empresa ? { empresa_id: `E-${u.id}`, empresa: u.empresa, puesto: u.puesto, inicio: "", fin: null, actual: true } : null,
    };
  }
  // El motor filtra por `comunidades`; aquí se rellenan en cada persona (kit y usuarios reales).
  const comunidadesPorId = () => new Map((q("SELECT id, comunidades FROM usuarios").all() as Fila[]).map((u) => [u.id as string, json(u.comunidades)]));
  const fuente = {
    personas: () => {
      const com = comunidadesPorId();
      return [...dataset.personas, ...(q("SELECT * FROM usuarios WHERE kit != 1").all() as Fila[]).map(personaDeUsuario)]
        .map((p) => ({ ...p, comunidades: com.get(p.id) ?? [] }));
    },
    relaciones: dataset.relaciones,
  };
  const motor: MotorConEstado = await crearMotor({ demo: cfg.demo, fuente, timeoutMs: o.motorTimeoutMs, real: o.motorReal });
  // Pasado su tope diario de Claude, esa persona se atiende con la plantilla (el motor sin IA); las demás siguen igual.
  const motorDe = (yo: string): Motor => (presupuesto.agotado(yo) ? motor.stub : motor);
  const gastando = <T>(yo: string, f: (m: Motor) => Promise<T>): Promise<T> => presupuesto.medir(yo, () => f(motorDe(yo)));

  // ---------- Personas de Nova Recruiter (kit = 2): candidatos reales que contestan solos ----------
  // Pool precalentado (estado/nova-pool.json) y lo que va devolviendo Nova tras cada entrevista.
  const esNovaId = (id: string) => id.startsWith("NV-");
  function sembrarNova(perfiles: { id: string; nombre: string; puesto: string; empresa: string; ciudad: string; nivel: string; sector: string; busca: string[]; ofrece: string[] }[]) {
    const ins = q(`INSERT OR IGNORE INTO usuarios (id, kit, nombre, puesto, empresa, ciudad, sector, nivel, busca, ofrece, nova_importado)
      VALUES (?, 2, ?, ?, ?, ?, ?, ?, ?, ?, 1)`);
    // Lo de Nova se cita a otras personas antes del revelado: mismo filtro que el texto libre de un usuario (nombre y empresa incluidos).
    const limpia = (xs: string[], p: { nombre: string; empresa: string }) => xs.map((t) => limpiarTextoLibre(t, [p.nombre, p.empresa].filter(Boolean))).filter((t) => t.length > 3);
    for (const p of perfiles) ins.run(p.id, p.nombre, p.puesto, p.empresa, p.ciudad, p.sector, p.nivel, JSON.stringify(limpia(p.busca, p)), JSON.stringify(limpia(p.ofrece, p)));
  }
  sembrarNova(motor.novaPool());

  // ---------- Temporizadores de las personas del kit ----------
  const timers = new Set<NodeJS.Timeout>();
  function programar(fn: () => void | Promise<void>, ms = cfg.retrasoKit) {
    const t = setTimeout(async () => {
      timers.delete(t);
      try { await fn(); } catch (e) { console.warn(`[kit] ${(e as Error).message}`); }
    }, ms);
    timers.add(t);
  }

  // ---------- Vistas ----------
  const usuario = (id: string): Fila | undefined => q("SELECT * FROM usuarios WHERE id = ?").get(id) as Fila | undefined;
  // Id tecleado: exacto, o con las mayúsculas de verdad (U + hex en minúsculas; R…/NV-… en mayúsculas).
  const idDe = (t: string): string | undefined =>
    [t, t.charAt(0).toUpperCase() + t.slice(1).toLowerCase(), t.toUpperCase()].find((x) => !!usuario(x));
  // Controlada = alguien usó su token hace poco (un login de hace una hora no la deja muda).
  // Último uso por usuario, en memoria: al reiniciar vale la fecha de creación del token.
  const ultimoUso = new Map<string, number>();
  const controlado = (id: string) =>
    (ultimoUso.get(id) ?? 0) > ahora() - ACTIVO_MS || !!q("SELECT 1 FROM tokens WHERE usuario = ? AND creado > ? LIMIT 1").get(id, ahora() - ACTIVO_MS);
  // Persona del kit que nadie maneja desde un móvil: contesta sola. Solo con DEMO=1 o ATAJOS_DEMO=1: en modo real
  // nadie del dataset ni de Nova acepta, confirma, llega ni hace tap por su cuenta (mandaría a alguien a un café con quien no existe).
  const esAuto = (id: string) => cfg.atajosDemo && !!usuario(id)?.kit && !controlado(id);
  // Persona del kit sin nadie detrás de un iPhone (en cualquier modo): no se la busca con el móvil.
  const kitSinNadie = (id: string) => !!usuario(id)?.kit && !controlado(id);
  // La persona del kit llega y hace tap sola solo en demo o con los atajos de ensayo. En el servidor real
  // no se finge que su iPhone está ahí: la quedada dice `otro_sin_movil` y el tap lo confirma quien sí ha llegado.
  const kitSeMueveSolo = () => cfg.atajosDemo;

  // Guardada si la hay; las personas del kit tienen una fija por su id.
  function disponibilidadDe(id: string): string[] {
    const u = usuario(id);
    const guardada = normalizarDisponibilidad(json(u?.disponibilidad, null));
    return guardada.length || !u?.kit ? guardada : disponibilidadPorDefecto(id);
  }

  // Rellena puesto/empresa/ciudad con lo que devuelva Nova sin pisar lo que la persona ya haya contado.
  function importarNovaEnSegundoPlano(id: string, consulta: string) {
    motor.importarNova(consulta).then((nova) => {
      if (!nova) return;
      const rol = String(nova.rol ?? nova.puesto ?? ""), empresa = String(nova.empresa ?? ""), ciudad = String(nova.ciudad ?? "");
      q(`UPDATE usuarios SET
           puesto = CASE WHEN puesto = '' THEN ?1 ELSE puesto END,
           empresa = CASE WHEN empresa = '' THEN ?2 ELSE empresa END,
           ciudad = CASE WHEN ?3 <> '' AND busca = '[]' THEN ?3 ELSE ciudad END,
           nova_importado = 1
         WHERE id = ?4`).run(rol, empresa, ciudad, id);
    }).catch((e) => console.warn(`[nova] no se pudo guardar el perfil de ${id}: ${(e as Error).message}`));
  }

  // Tras la entrevista: busca en Nova lo que la persona dijo que busca, mete los perfiles en la comunidad
  // y deja entrar a los mejores en sus propuestas de la semana (sustituyen a las que aún no ha tocado nadie).
  function buscarEnNovaTrasEntrevista(yo: string) {
    const u = usuario(yo);
    if (!u) return;
    const busca = json(u.busca).join(". ").trim();
    if (!busca) return;
    const consulta = `${busca}${u.ciudad ? ` (en ${u.ciudad} o cerca)` : ""}`;
    motor.novaCandidatos(consulta).then(async (perfiles) => { // Nova no gasta Claude: no cuenta para el tope
      if (!perfiles.length) return;
      sembrarNova(perfiles);
      await refrescarConNova(yo);
    }).catch((e) => console.warn(`[nova] búsqueda de ${yo}: ${(e as Error).message}`));
  }
  async function refrescarConNova(yo: string) {
    const semana = semanaISO(ahora());
    if (tieneEleccion(yo)) return; // con elección, Nova no cambia los sobres que la persona ya eligió
    const actuales = () => q("SELECT * FROM propuestas WHERE (a = ? OR b = ?) AND semana = ? AND evento IS NULL").all(yo, yo, semana) as Fila[];
    if (actuales().some((p) => esNovaId(otroDe(p, yo)))) return;
    const lista = (await gastando(yo, (m) => m.proponerPara(yo))).map((pm) => desde(pm, yo)).filter((pm) => pm.a === yo && esNovaId(pm.b));
    const conocidos = yaConocidosOPasados(yo);
    const pm = lista.find((x) => !conocidos.has(x.b));
    if (!pm || !usuario(pm.b)) return;
    const hoy = actuales();
    if (hoy.length >= POR_SEMANA) {
      // Se sustituye la propuesta sin tocar de menor puntuación; si todas tienen respuesta, no se toca nada.
      const libres = hoy.filter((p) => p.resp_a === null && p.resp_b === null && !p.quedada_id).sort((x, y) => (x.puntuacion as number) - (y.puntuacion as number));
      if (!libres.length) return;
      q("DELETE FROM propuestas WHERE id = ?").run(libres[0].id);
    }
    insertarPropuesta(pm);
  }

  function verUsuario(u: Fila) {
    return {
      id: u.id, nombre: u.nombre, puesto: u.puesto, empresa: u.empresa, ciudad: u.ciudad,
      ...(u.foto_url ? { foto_url: u.foto_url } : {}),
      busca: json(u.busca), ofrece: json(u.ofrece), ...(u.regla ? { regla: u.regla } : {}), nova_importado: !!u.nova_importado,
      disponibilidad: disponibilidadDe(u.id),
      comunidades: comunidadesDe(db, u.id).map(nombreComunidad),
      ...(Object.keys(contactoDe(u)).length ? { contacto: contactoDe(u) } : {}),
      // Cuenta entrada con "Entrar con la demo" (persona del kit): la app solo enseña los sellos de verificación en ese modo.
      // Demo: persona del kit o cuenta creada con "Entrar con la demo" (apple_user "demo-…").
      ...(u.kit || String(u.apple_user ?? "").startsWith("demo-") ? { demo: true } : {}),
      // Equipo de la demo: la app enseña «Empezar la demo otra vez» en Yo.
      ...(esEquipo(u) ? { demo_equipo: true } : {}),
    };
  }
  // Qué no puede verse de una persona antes del tap: su nombre, su empresa y las del historial (kit) o las del perfil (real).
  const kitPorId = new Map(dataset.personas.map((p) => [p.id, p]));
  const prohibidosDe = (...ids: string[]) =>
    identificables(...ids.flatMap((id) => { const k = kitPorId.get(id); const u = usuario(id); return k ? [k] : u ? [personaDeUsuario(u)] : []; }));
  // Solo sale lo que pasa el filtro; si no, vacío (la ciudad o el sector de un usuario real son texto libre de Nova).
  const seguro = (t: string, prohibidos: string[]) => (t && esAnonimo(t, prohibidos) ? t : "");
  // "Madrid, España" y "madrid (centro)" son la misma ciudad.
  const ciudadNorm = (t: unknown) => String(t ?? "").normalize("NFD").replace(/\p{M}/gu, "").toLowerCase().split(/[,(]/)[0].trim();
  const mismaCiudad = (x: string, y: string) => {
    const cx = ciudadNorm(usuario(x)?.ciudad), cy = ciudadNorm(usuario(y)?.ciudad);
    return !!cx && cx === cy;
  };
  // Por dónde anda alguien: la zona (~200 m) que mandó su app. Solo en DEMO=1 se inventa una fija por id; si no, null y sin minutos.
  function puntoDe(id: string): Punto | null {
    const u = usuario(id);
    if (u && u.zona_lat != null && u.zona_lon != null) return { lat: u.zona_lat, lon: u.zona_lon };
    return cfg.demo ? ubicacionDe(id) : null;
  }
  function distanciaKm(a: string, b: string): number | undefined {
    const pa = puntoDe(a), pb = puntoDe(b);
    return pa && pb ? Math.round(km(pa, pb) * 10) / 10 : undefined;
  }
  function ficha(otroId: string, yo: string) {
    const u = usuario(otroId) ?? {};
    const prohibidos = prohibidosDe(otroId, yo);
    const sector = seguro(u.sector || "", prohibidos);
    return {
      rol: rolVisible(u.puesto || "", prohibidos, sector), nivel: nivelVisible(u.nivel || ""), ciudad: seguro(u.ciudad || "", prohibidos), sector,
      // Solo si los dos sois de la misma ciudad y hay zona de los dos (la que manda la app; en DEMO=1, una fija por id).
      ...(mismaCiudad(yo, otroId) && distanciaKm(yo, otroId) !== undefined ? { distancia_km: distanciaKm(yo, otroId) } : {}),
      ...(comunidadEnComun(db, yo, otroId) ? { comunidad: comunidadEnComun(db, yo, otroId) } : {}),
    };
  }
  function revelada(id: string) {
    const u = usuario(id) ?? {};
    return { id, nombre: u.nombre, ...(u.foto_url ? { foto_url: u.foto_url } : {}), puesto: u.puesto, empresa: u.empresa, ciudad: u.ciudad };
  }
  const otroDe = (fila: Fila, yo: string) => (fila.a === yo ? fila.b : fila.a);
  function contactoDe(u: Fila | undefined): { linkedin?: string; email?: string } {
    try {
      const c = JSON.parse(u?.contacto ?? "{}");
      return { ...(typeof c?.linkedin === "string" ? { linkedin: c.linkedin } : {}), ...(typeof c?.email === "string" ? { email: c.email } : {}) };
    } catch { return {}; }
  }

  function etiquetasDe(id: string): Etiquetado {
    const ya = etiquetasEnCache(id);
    if (ya) return ya;
    const u = usuario(id);
    return etiquetarTexto(json(u?.busca), json(u?.ofrece));
  }

  // Porqués, preguntas y citas salen siempre por aquí, vengan del kit, de Nova, de Claude o de un usuario real.
  const perfilLc = (rol: string) => (/^\p{Lu}\p{Ll}/u.test(rol) ? rol[0].toLowerCase() + rol.slice(1) : rol);
  const textoVisible = (t: string, prohibidos: string[], respaldo: string) => depurar(String(t ?? ""), prohibidos) || respaldo;
  const PREGUNTA_NEUTRA = "¿En qué estás ahora que te esté costando más de lo que esperabas?";
  const preguntaVisible = (t: string, prohibidos: string[]) => (t && esAnonimo(t, prohibidos) ? t : PREGUNTA_NEUTRA);
  // Cita = { campo, texto, verificada, del_otro } (nunca el id de quien la dijo); sin biografía y solo si pasa el filtro.
  // verificada = el verificador comprobó que el texto está literal en ese campo del perfil (valida) y la propuesta pasó entera.
  const citasVisibles = (crudas: string | null | undefined, prohibidos: string[], otro: string, propuestaVerificada: boolean) =>
    (json(crudas) as Fila[]).filter((c) => typeof c?.texto === "string" && typeof c?.campo === "string" && !CAMPOS_PRIVADOS.has(c.campo) && esAnonimo(c.texto, prohibidos))
      .map((c) => ({ campo: c.campo as string, texto: c.texto as string, verificada: propuestaVerificada && c.valida === true, del_otro: c.persona_id === otro }));
  // De dónde sale la otra persona: red de Nova Recruiter (NV-…), dataset del hackathon (kit = 1) o usuario de Kith.
  const origenDe = (id: string): "nova" | "dataset" | "kith" => (esNovaId(id) || usuario(id)?.kit === 2 ? "nova" : usuario(id)?.kit === 1 ? "dataset" : "kith");

  // Nombre, empresa y correo propios se suman a lo que ya quita limpiarTextoLibre (URL, email, teléfono, edad…).
  const limpiar = (t: string, u: Fila) => limpiarTextoLibre(t, [u.nombre, u.empresa, String(u.email ?? "").split("@")[0]].filter(Boolean));

  // Una propuesta de un evento con hora (no los valores especiales) vive hasta que el evento termina, no hasta fin de semana.
  const eventoReal = (id: string | null | undefined) => (id ? (q("SELECT * FROM eventos WHERE id = ?").get(id) as Fila | undefined) : undefined);
  const semanaVigente = (p: Fila) => p.semana === semanaISO(ahora()) || (p.evento ? (eventoReal(p.evento)?.termina ?? 0) >= ahora() : false);

  function verPropuesta(p: Fila, yo: string) {
    const soyA = p.a === yo;
    const otro = otroDe(p, yo);
    const misEtiquetas = etiquetasDe(yo), suyas = etiquetasDe(otro);
    const par = p.puntuacion > 0 && p.puntuacion <= 1 ? aPorcentaje(p.puntuacion) : undefined; // solo la escala [0,1] es comparable
    const paraTi = (soyA ? p.encaje_a : p.encaje_b) ?? encajeEstimado(misEtiquetas, suyas, par);
    const paraOtro = (soyA ? p.encaje_b : p.encaje_a) ?? encajeEstimado(suyas, misEtiquetas, par);
    const mia = soyA ? p.resp_a : p.resp_b;
    const fichaOtro = ficha(otro, yo);
    const prohibidos = prohibidosDe(otro, yo);
    const tags = aportes(misEtiquetas, suyas);
    const estado = p.quedada_id ? "match" : mia === 0 ? "pasada" : !semanaVigente(p) ? "caducada" : mia === 1 ? "aceptada" : "pendiente";
    return {
      id: p.id, otro: fichaOtro,
      porque_para_ti: textoVisible(soyA ? p.porque_a : p.porque_b, prohibidos, `Esta persona puede aportarte: ${tags.te_aporta.join(", ")}. Su perfil: ${perfilLc(fichaOtro.rol)}.`),
      porque_para_el_otro: textoVisible(soyA ? p.porque_b : p.porque_a, prohibidos, `Puedes aportarle: ${tags.le_aportas.join(", ")}.`),
      pregunta: preguntaVisible(p.pregunta, prohibidos), citas: citasVisibles(p.citas, prohibidos, otro, !!p.verificada), origen: origenDe(otro), estado, ...(p.quedada_id ? { quedada_id: p.quedada_id } : {}), semana: p.semana,
      comunidad: comunidadEnComun(db, yo, otro) ?? "",
      // Solicitud: la otra persona ya ha dicho que sí y tú aún no has contestado (la app abre ese sobre y lo dice).
      // Si ya sois kith (por el tap o el evento), no es una solicitud: no se vuelve a abrir el sobre.
      ...(estado === "pendiente" && (soyA ? p.resp_b : p.resp_a) === 1
        && !q("SELECT 1 FROM conexiones WHERE (a = ? AND b = ?) OR (a = ? AND b = ?)").get(yo, otro, otro, yo) ? { te_lo_pide: true } : {}),
      encaje_para_ti: paraTi, encaje_para_el_otro: paraOtro,
      ...tags,
    };
  }

  const filasLocales = () => (q("SELECT * FROM locales").all() as Fila[]).map((l): LocalFila => ({ ...l, patrocinado: !!l.patrocinado } as LocalFila));
  const localPorId = (id: string | null) => (id === LOCAL_EVENTO.id ? LOCAL_EVENTO : id === LOCAL_CERCA.id ? LOCAL_CERCA : filasLocales().find((l) => l.id === id));
  const sugeridos = (yo: string, otro: string) => ordenarLocales(puntoDe(yo), puntoDe(otro), filasLocales());

  // Café de una presentación: no cuenta en las 3 semanales. Es a ciegas como los demás (la otra persona se ve en el tap).
  const esDirecta = (x: Fila) => (q("SELECT evento FROM propuestas WHERE id = ?").get(x.propuesta_id) as Fila | undefined)?.evento === EVENTO_PRESENTACION;

  // El otro ya pulsó "Estamos juntos" (o su iPhone notó el tap) y espera el tuyo dentro de la ventana.
  const otroTapReciente = (otro: string, yo: string) => {
    const f = q("SELECT en FROM taps WHERE de = ? AND a = ?").get(otro, yo) as Fila | undefined;
    return !!f && ahora() - f.en < cfg.ventanaTap;
  };
  // La otra persona no lleva Kith en un iPhone: persona del kit que nadie maneja (o del kit en un café directo).
  const sinMovil = (x: Fila, otro: string) => kitSinNadie(otro) || (!!usuario(otro)?.kit && esDirecta(x));

  function verQuedada(x: Fila, yo: string) {
    const soyA = x.a === yo, otro = otroDe(x, yo);
    const yoLlego = !!(soyA ? x.llegado_a : x.llegado_b), otroLlego = !!(soyA ? x.llegado_b : x.llegado_a);
    const niOtro = soyA ? x.ni_b : x.ni_a;
    const l = localPorId(x.local);
    const prop = q("SELECT pregunta FROM propuestas WHERE id = ?").get(x.propuesta_id) as Fila | undefined;
    return {
      id: x.id, propuesta_id: x.propuesta_id, otro: ficha(otro, yo), // a ciegas: nada que la identifique antes del tap
      locales: sugeridos(yo, otro),
      ...(l ? { local: aLocal(l, puntoDe(yo), puntoDe(otro)) } : {}),
      ...(x.hora ? { hora: x.hora } : {}),
      ...(x.propuesta_por ? { propuesta_por_mi: x.propuesta_por === yo, propuesta_por: x.propuesta_por === "kith" ? "kith" : x.propuesta_por === yo ? "yo" : "otro" } : {}),
      ...(x.propuesta_por === "kith" ? { yo_acepto: !!(soyA ? x.acepta_a : x.acepta_b), otro_acepto: !!(soyA ? x.acepta_b : x.acepta_a) } : {}),
      estado: x.estado, yo_llegado: yoLlego, otro_llegado: otroLlego,
      ...(yoLlego && otroLlego && niOtro ? { otro_ni_token: niOtro } : {}),
      ...(otroTapReciente(otro, yo) ? { otro_tap: true } : {}),
      a_ciegas: true,
      otro_sin_movil: sinMovil(x, otro),
      pregunta: prop?.pregunta ? preguntaVisible(prop.pregunta, prohibidosDe(otro, yo)) : "",
      ...(pasada(x) ? { pasada: true } : {}),
      ...(["eligiendo", "propuesta", "confirmada"].includes(x.estado) || pasada(x)
        ? { huecos: huecosDelPar(disponibilidadDe(yo), disponibilidadDe(otro), ahora()) } : {}),
    };
  }
  // Confirmada (o con solo uno llegado) y la hora pasó hace más de 3 h: no llegasteis a veros.
  const PASADA_MS = 3 * 3600_000;
  const pasada = (x: Fila) => ["confirmada", "llegado"].includes(x.estado) && !(x.llegado_a && x.llegado_b)
    && typeof x.hora === "string" && Date.parse(x.hora) + PASADA_MS < ahora();
  function verConexion(c: Fila, yo: string) {
    const mio = c.a === yo ? c.servido_a : c.servido_b;
    const otro = otroDe(c, yo);
    // La guardada al conectar (la del encuentro); las de antes de guardarla, la primera en común.
    const comunidad = c.comunidad || comunidadEnComun(db, yo, otro);
    const contacto = contactoDe(usuario(otro)); // solo lo que la otra persona decidió dar, y solo tras el tap
    const presenta = c.origen === "presentacion" && c.quedada_id
      ? (q("SELECT presenta FROM presentaciones WHERE quedada_id = ? LIMIT 1").get(c.quedada_id) as Fila | undefined)?.presenta : undefined;
    return {
      ...(comunidad ? { comunidad } : {}),
      id: c.id, otra: { ...revelada(otro), ...(Object.keys(contacto).length ? { contacto } : {}) }, donde: c.donde, cuando: c.cuando,
      ...(c.pregunta ? { pregunta: c.pregunta } : {}), ...(mio === null || mio === undefined ? {} : { servido: !!mio }), origen: c.origen,
      ...(presenta && presenta !== yo && usuario(presenta) ? { presentada_por: { id: presenta, nombre: usuario(presenta)!.nombre } } : {}),
    };
  }

  const propuestaDe = (id: string, yo: string) => {
    const p = q("SELECT * FROM propuestas WHERE id = ?").get(id) as Fila | undefined;
    if (!p || (p.a !== yo && p.b !== yo)) falla(404, "No encuentro esa propuesta.");
    return p!;
  };
  const sinEleccionPendiente = (p: Fila) => { if (p.evento === "candidata" || p.evento === "descartada") falla(409, "Primero elige tus sobres."); };
  const quedadaDe = (id: string, yo: string) => {
    const x = q("SELECT * FROM quedadas WHERE id = ?").get(id) as Fila | undefined;
    if (!x || (x.a !== yo && x.b !== yo)) falla(404, "No encuentro esa quedada.");
    return x!;
  };

  // ---------- Antes del café (v1.5): tres temas y tu aporte ----------
  // charla.ts trae el SDK de Claude: se carga al primer uso y, si no está (sin dependencias del motor), va la plantilla.
  type Preparar = (yo: Persona, otro: Persona, o?: { usarClaude?: boolean }) => Promise<Charla>;
  let preparar: Promise<Preparar> | null = null;
  const cargarCharla = () => (preparar ??= import("../agents/charla.ts")
    .then((m) => m.prepararCharla as Preparar)
    .catch((e) => { console.warn(`[charla] sin motor (${(e as Error).message.split("\n")[0]}): plantilla`); return async (a: Persona, b: Persona) => plantillaCharla(a, b); }));
  // Usuarios reales: no van a la caché versionada. Se guarda la promesa (dos aperturas a la vez = una llamada) y,
  // si Claude no dio una charla válida, la plantilla vale 10 min: abrir la hoja otra vez no vuelve a gastar.
  const charlasEnMemoria = new Map<string, { c: Promise<Charla>; hasta: number }>();
  const REINTENTO_CHARLA_MS = 10 * 60_000;
  const personaDe = (id: string): Persona | undefined => kitPorId.get(id) ?? (usuario(id) ? personaDeUsuario(usuario(id)!) : undefined);
  async function charlaDe(x: Fila, yo: string): Promise<Charla> {
    const otro = otroDe(x, yo);
    const yoP = personaDe(yo), otroP = personaDe(otro);
    if (!yoP || !otroP) falla(404, "No encuentro a las personas de esta quedada.");
    const plantilla = plantillaCharla(yoP!, otroP!);
    const clave = `${x.id}|${yo}`;
    let e = charlasEnMemoria.get(clave);
    if (!e || e.hasta < Date.now()) {
      // Demo o tope diario de Claude agotado: caché precalentada o plantilla, sin llamar a Claude.
      const usarClaude = !cfg.demo && process.env.KITH_MOTOR !== "stub" && !presupuesto.agotado(yo);
      const c = presupuesto.medir(yo, async () => (await cargarCharla())(yoP!, otroP!, usarClaude ? {} : { usarClaude: false }))
        .catch(() => plantilla);
      const nueva = { c, hasta: usarClaude ? Date.now() + REINTENTO_CHARLA_MS : 0 };
      charlasEnMemoria.set(clave, nueva);
      e = nueva;
      void c.then((r) => { if (r.origen === "claude") nueva.hasta = Infinity; });
    }
    const c = await e.c;
    // Siempre a ciegas: cada texto pasa el filtro con los nombres y empresas de los dos; si no, el de la plantilla.
    return charlaSegura(c, plantilla, prohibidosDe(otro, yo));
  }

  // ---------- Propuestas ----------
  function insertarPropuesta(pm: PropuestaMotor, extra: { evento?: string; resp?: number } = {}) {
    const id = nuevoId("P");
    // Sin puntuaciones (par improvisado en un evento): verPropuesta lo estima con las etiquetas.
    const enc = (x: number) => (pm.puntuacion_a || pm.puntuacion_b ? aPorcentaje(x, pm.fuente) ?? null : null);
    q(`INSERT INTO propuestas (id, a, b, semana, evento, puntuacion, porque_a, porque_b, pregunta, citas, verificada, resp_a, resp_b, creada, encaje_a, encaje_b)
       VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)`)
      .run(id, pm.a, pm.b, semanaISO(ahora()), extra.evento ?? null, pm.puntuacion ?? 0, pm.porque_para_a, pm.porque_para_b,
        pm.pregunta, JSON.stringify(pm.citas ?? []), pm.verificada === false ? 0 : 1, extra.resp ?? null, extra.resp ?? null, ahora(),
        enc(pm.puntuacion_a), enc(pm.puntuacion_b));
    return id;
  }
  // Normaliza: la propuesta siempre desde "yo" (a = yo).
  const desde = (pm: PropuestaMotor, yo: string): PropuestaMotor => pm.a === yo ? pm : {
    ...pm, a: pm.b, b: pm.a, puntuacion_a: pm.puntuacion_b, puntuacion_b: pm.puntuacion_a, porque_para_a: pm.porque_para_b, porque_para_b: pm.porque_para_a,
  };
  async function contenidoPar(a: string, b: string): Promise<PropuestaMotor> {
    const m = await gastando(a, (mo) => mo.proponerSemana([a, b]));
    const pm = [...(m.get(a) ?? []), ...(m.get(b) ?? [])].find((x) => (x.a === a && x.b === b) || (x.a === b && x.b === a));
    if (pm) return desde(pm, a);
    // Sin par del motor: si ya hubo una propuesta entre los dos (la sala, otra semana), sus porqués valen más que el genérico.
    const previa = q(`SELECT * FROM propuestas WHERE ((a = ? AND b = ?) OR (a = ? AND b = ?)) AND porque_a NOT LIKE 'Habéis coincidido aquí%'
                      ORDER BY puntuacion DESC, creada DESC LIMIT 1`).get(a, b, b, a) as Fila | undefined;
    if (previa) {
      const soyA = previa.a === a;
      return {
        a, b, puntuacion: previa.puntuacion ?? 0, puntuacion_a: 0, puntuacion_b: 0, verificada: !!previa.verificada, citas: json(previa.citas),
        porque_para_a: soyA ? previa.porque_a : previa.porque_b, porque_para_b: soyA ? previa.porque_b : previa.porque_a, pregunta: previa.pregunta,
      };
    }
    return {
      a, b, puntuacion: 0, puntuacion_a: 0, puntuacion_b: 0, verificada: true, citas: [],
      porque_para_a: "Habéis coincidido aquí y vuestros perfiles se complementan.", porque_para_b: "Habéis coincidido aquí y vuestros perfiles se complementan.",
      pregunta: "¿Qué te ha traído hoy aquí?",
    };
  }

  const propuestasDeLaSemana = (id: string) =>
    (q("SELECT COUNT(*) AS n FROM propuestas WHERE (a = ? OR b = ?) AND semana = ? AND evento IS NULL").get(id, id, semanaISO(ahora())) as Fila).n as number;

  // Gente con la que ya tienes conexión o cuya propuesta pasaste (cualquier semana): no se te vuelve a proponer.
  const conectadosCon = (yo: string) => (q("SELECT a, b FROM conexiones WHERE a = ? OR b = ?").all(yo, yo) as Fila[]).map((c) => otroDe(c, yo) as string);
  const yaConocidosOPasados = (yo: string) => new Set([
    ...conectadosCon(yo),
    ...(q("SELECT a, b FROM propuestas WHERE (a = ? AND resp_a = 0) OR (b = ? AND resp_b = 0)").all(yo, yo) as Fila[]).map((p) => otroDe(p, yo) as string),
  ]);

  const ELECCION = process.env.KITH_ELECCION !== "0"; // 0 apaga la elección de 3 entre 6 aunque la app la pida
  const generando = new Map<string, Promise<void>>();
  const generandoEleccion = new Map<string, Promise<void>>();
  // Empieza a calcular las propuestas sin esperar a que se pidan. GET /api/propuestas se engancha a este mismo cálculo.
  function precalcularPropuestas(yo: string, eleccion = false) {
    const mapa = eleccion ? generandoEleccion : generando;
    if (mapa.has(yo)) return;
    const tarea = (eleccion ? asegurarEleccion(yo) : asegurarSemana(yo)).finally(() => mapa.delete(yo));
    mapa.set(yo, tarea);
    tarea.catch((e) => console.warn(`[propuestas] no se pudieron precalcular para ${yo}: ${(e as Error).message}`)); // si falla, GET lo reintenta
  }
  // Demo con dos iPhone (solo con atajos): los del equipo («angel1», «antonio1», «alvaro1») y, para otras pruebas,
  // quien se da de alta con el mismo número al final del nombre («Ana Prueba 2», «Bea Prueba 2») reciben a los
  // otros como primeras cartas de la tirada, con el porqué del motor.
  // Desde ahí todo es el flujo real: aceptar los dos, quedada, juntar los iPhone o agitar.
  const parejasEnCurso = new Set<string>();
  const grupoDemo = (u: Fila | undefined) =>
    !u || u.kit ? undefined : esEquipo(u) ? "equipo" : String(u.nombre ?? "").trim().match(/\s(\d{1,3})$/)?.[1];
  async function parejaDemo(yo: string) {
    if (!cfg.atajosDemo) return;
    const u = usuario(yo);
    const n = grupoDemo(u);
    if (!n) return;
    const semana = semanaISO(ahora());
    const otros = (q("SELECT * FROM usuarios WHERE kit = 0 AND id != ?").all(yo) as Fila[]).filter((f) => grupoDemo(f) === n);
    for (const { id: otro } of otros as { id: string }[]) {
      const clave = clavePar(yo, otro);
      if (parejasEnCurso.has(clave)) continue;
      const ya = q("SELECT 1 FROM propuestas WHERE ((a = ? AND b = ?) OR (a = ? AND b = ?)) AND semana = ? AND evento IS NULL").get(yo, otro, otro, yo, semana);
      if (ya) continue;
      parejasEnCurso.add(clave);
      try {
        const id = insertarPropuesta(await contenidoPar(yo, otro));
        // Primera de la tirada para los dos: antes que cualquier otra propuesta de la semana.
        const primera = (q("SELECT MIN(creada) AS m FROM propuestas WHERE (a IN (?, ?) OR b IN (?, ?)) AND semana = ? AND evento IS NULL").get(yo, otro, yo, otro, semana) as Fila).m as number;
        q("UPDATE propuestas SET creada = ? WHERE id = ?").run(Math.min(primera, ahora()) - 1, id);
      } finally {
        parejasEnCurso.delete(clave);
      }
    }
  }

  // «Empezar la demo otra vez»: borra todo lo que hay entre tú y el resto del equipo (cartas, quedadas, conexión,
  // gracias, taps y agitados, también los del evento) y os vuelve a poner como primera carta. Sin límite de veces.
  async function reiniciarDemoEquipo(yo: string) {
    if (!cfg.atajosDemo) falla(404, "Ruta no encontrada.");
    if (!esEquipo(usuario(yo))) falla(403, "Solo para el equipo de la demo.");
    const otros = (q("SELECT * FROM usuarios WHERE kit = 0 AND id != ?").all(yo) as Fila[]).filter(esEquipo).map((f) => f.id as string);
    for (const otro of otros) {
      const par = [yo, otro, otro, yo];
      const props = (q("SELECT id FROM propuestas WHERE (a = ? AND b = ?) OR (a = ? AND b = ?)").all(...par) as Fila[]).map((f) => f.id as string);
      const cons = (q("SELECT id FROM conexiones WHERE (a = ? AND b = ?) OR (a = ? AND b = ?)").all(...par) as Fila[]).map((f) => f.id as string);
      for (const c of cons) q("DELETE FROM gracias WHERE conexion_id = ?").run(c);
      q("DELETE FROM conexiones WHERE (a = ? AND b = ?) OR (a = ? AND b = ?)").run(...par);
      q("DELETE FROM quedadas WHERE (a = ? AND b = ?) OR (a = ? AND b = ?)").run(...par);
      for (const pid of props) q("DELETE FROM agitados WHERE propuesta_id = ?").run(pid);
      q("DELETE FROM propuestas WHERE (a = ? AND b = ?) OR (a = ? AND b = ?)").run(...par);
      q("DELETE FROM taps WHERE (de = ? AND a = ?) OR (de = ? AND a = ?)").run(...par);
    }
    // Los seis sobres vuelven a salir: fuera los del kit que acompañaban a los compañeros en tu elección.
    q("DELETE FROM propuestas WHERE a = ? AND evento IN ('candidata', 'descartada')").run(yo);
    // Los agitados sueltos de los dos (sin par) tampoco deben emparejar con nadie al repetir.
    for (const id of [yo, ...otros]) q("DELETE FROM agitados WHERE usuario = ? AND propuesta_id IS NULL").run(id);
    salaCalculada.clear();
    await parejaDemo(yo);
    return { ok: true, companeros: otros.length };
  }

  async function asegurarSemana(yo: string) {
    await parejaDemo(yo);
    if (soloEquipo(yo)) return; // ultra demo: solo las cartas del equipo, sin relleno del motor
    const semana = semanaISO(ahora());
    const actuales = q("SELECT * FROM propuestas WHERE (a = ? OR b = ?) AND semana = ? AND evento IS NULL").all(yo, yo, semana) as Fila[];
    if (actuales.length >= POR_SEMANA) return;
    const ya = new Set(actuales.map((p) => otroDe(p, yo)));
    // Nunca vuelve a salir a ciegas quien ya está en Tus kith ni quien pasaste.
    for (const id of yaConocidosOPasados(yo)) ya.add(id);
    // Los que ya tienen el tope esta semana no cuentan: el motor propone entre el resto y nunca se queda corto por ellos.
    const llenos = (q("SELECT x AS id FROM (SELECT a AS x FROM propuestas WHERE semana = ? AND evento IS NULL UNION ALL SELECT b FROM propuestas WHERE semana = ? AND evento IS NULL) GROUP BY x HAVING COUNT(*) >= ?").all(semana, semana, POR_SEMANA) as Fila[]).map((f) => f.id as string);
    // Última barrera: solo gente de tu comunidad, con el motor que sea.
    const lista = (await gastando(yo, (m) => m.proponerPara(yo, { excluir: [...ya, ...llenos], cuantas: POR_SEMANA - actuales.length }))).map((pm) => desde(pm, yo))
      .filter((pm) => pm.a === yo && pm.b !== yo && compartenComunidad(db, yo, pm.b));
    let hueco = POR_SEMANA - actuales.length;
    for (const pm of lista) {
      if (hueco <= 0) break;
      if (ya.has(pm.b) || !usuario(pm.b) || propuestasDeLaSemana(pm.b) >= POR_SEMANA) continue; // tope también para el otro lado
      insertarPropuesta(pm);
      ya.add(pm.b);
      hueco--;
    }
  }

  // ---------- Elección de 3 entre 6 sobres (#150), solo si el cliente la pide ----------
  const MAX_CANDIDATAS = 6;
  const filasEleccion = (yo: string, evento: string) =>
    q("SELECT * FROM propuestas WHERE a = ? AND semana = ? AND evento = ? ORDER BY creada").all(yo, semanaISO(ahora()), evento) as Fila[];
  const tieneEleccion = (yo: string) =>
    !!q("SELECT 1 FROM propuestas WHERE a = ? AND semana = ? AND evento IN ('candidata', 'descartada') LIMIT 1").get(yo, semanaISO(ahora()));
  const descartar = (id: unknown) => q("UPDATE propuestas SET evento = 'descartada' WHERE id = ? AND evento = 'candidata'").run(id);

  // Equipo de la demo (#150): seis sobres cerrados, eliges tantos como compañeros tengas (2 con el equipo completo)
  // y, elijas los que elijas, salen ellos. Los otros sobres son gente del kit que nunca se abre: se descartan al elegir.
  function asegurarEleccionEquipo(yo: string) {
    if (tieneEleccion(yo)) return;
    const semana = semanaISO(ahora());
    const companeros = q("SELECT * FROM propuestas WHERE (a = ? OR b = ?) AND semana = ? AND evento IS NULL").all(yo, yo, semana) as Fila[];
    const hueco = MAX_CANDIDATAS - companeros.length;
    if (!companeros.length || hueco <= 0) return;
    const ya = new Set(companeros.map((p) => otroDe(p, yo)));
    const kit = (q("SELECT id FROM usuarios WHERE kit > 0 ORDER BY rowid").all() as Fila[]).map((f) => f.id as string).filter((id) => !ya.has(id)).slice(0, hueco);
    const base = ahora();
    kit.forEach((otro, i) => {
      const id = insertarPropuesta({ a: yo, b: otro, puntuacion: 0, puntuacion_a: 0, puntuacion_b: 0, verificada: true, citas: [],
        porque_para_a: "Sobre cerrado.", porque_para_b: "Sobre cerrado.", pregunta: "¿Qué te ha traído hoy aquí?" } as PropuestaMotor, { evento: "candidata" });
      q("UPDATE propuestas SET creada = ? WHERE id = ?").run(base + i, id);
    });
  }
  // Los compañeros repartidos entre los sobres del kit, siempre en el mismo sitio (no salen los dos primeros).
  function mezclarEquipo(companeros: Fila[], senuelos: Fila[]) {
    const todas = [...senuelos];
    const huecos = [1, 4, 2, 5, 0, 3];
    companeros.forEach((c, i) => todas.splice(Math.min(huecos[i] ?? todas.length, todas.length), 0, c));
    return todas;
  }

  async function asegurarEleccion(yo: string) {
    await parejaDemo(yo);
    // Equipo: sus cartas son el resto del equipo (parejaDemo), sin elección de 6: determinista para la demo.
    if (soloEquipo(yo)) return;
    if (!ELECCION || soloEquipo(yo)) return asegurarSemana(yo);
    if (tieneEleccion(yo)) return; // ya se generó esta semana
    const semana = semanaISO(ahora());
    const actuales = q("SELECT * FROM propuestas WHERE (a = ? OR b = ?) AND semana = ? AND evento IS NULL").all(yo, yo, semana) as Fila[];
    if (actuales.length) return asegurarSemana(yo); // ya tenía sobres: se completa hasta 3 como siempre
    const ya = yaConocidosOPasados(yo);
    const llenos = (q("SELECT x AS id FROM (SELECT a AS x FROM propuestas WHERE semana = ? AND evento IS NULL UNION ALL SELECT b FROM propuestas WHERE semana = ? AND evento IS NULL) GROUP BY x HAVING COUNT(*) >= ?").all(semana, semana, POR_SEMANA) as Fila[]).map((f) => f.id as string);
    const lista = (await gastando(yo, (m) => m.proponerPara(yo, { excluir: [...ya, ...llenos], cuantas: MAX_CANDIDATAS }))).map((pm) => desde(pm, yo))
      .filter((pm) => pm.a === yo && pm.b !== yo && compartenComunidad(db, yo, pm.b) && usuario(pm.b) && propuestasDeLaSemana(pm.b) < POR_SEMANA);
    const vistos = new Set<string>();
    const unicas = lista.filter((pm) => !vistos.has(pm.b) && vistos.add(pm.b)).slice(0, MAX_CANDIDATAS);
    if (tieneEleccion(yo) || propuestasDeLaSemana(yo) > 0) return; // otra petición se adelantó mientras el motor pensaba
    if (unicas.length <= POR_SEMANA) { for (const pm of unicas) insertarPropuesta(pm); return; }
    const base = ahora();
    unicas.forEach((pm, i) => {
      const id = insertarPropuesta(pm, { evento: "candidata" });
      q("UPDATE propuestas SET creada = ? WHERE id = ?").run(base + i, id); // conserva el orden del motor
    });
  }

  // Lo que ve la app con ?eleccion=1: las propuestas normales y, si toca, las candidatas.
  function vistaEleccion(yo: string) {
    const semana = semanaISO(ahora());
    const propias = () => q("SELECT * FROM propuestas WHERE (a = ? OR b = ?) AND semana = ? AND evento IS NULL ORDER BY creada").all(yo, yo, semana) as Fila[];
    let eleccion: Record<string, unknown> | null = null;
    if (soloEquipo(yo)) {
      // Sobres señuelo de una versión anterior (elección de 6 del equipo): fuera. El equipo ve sus cartas directas.
      filasEleccion(yo, "candidata").forEach((c) => descartar(c.id));
    } else if (ELECCION) {
      for (const c of filasEleccion(yo, "candidata")) if (propuestasDeLaSemana(c.b as string) >= POR_SEMANA) descartar(c.id);
      let candidatas = filasEleccion(yo, "candidata");
      const elegir = POR_SEMANA - propias().length;
      if (elegir <= 0) candidatas.forEach((c) => descartar(c.id));
      else if (candidatas.length && candidatas.length <= elegir) {
        q("UPDATE propuestas SET evento = NULL WHERE a = ? AND semana = ? AND evento = 'candidata'").run(yo, semana);
      } else if (candidatas.length) {
        const sinClaude = !cfg.demo && motor.origen === "real" && !process.env.ANTHROPIC_API_KEY && !process.env.ANTHROPIC_AUTH_TOKEN && process.env.KITH_CLAUDE !== "1";
        eleccion = {
          pendiente: true, elegir, candidatas: candidatas.map((c) => verPropuesta(c, yo)),
          motor_real: motor.origen === "real" && !motor.degradado(), con_claude: !sinClaude,
        };
      }
    }
    const filas = propias();
    return { semana, propuestas: filas.map((p) => verPropuesta(p, yo)), nadie_encaja: filas.length === 0 && eleccion === null, eleccion };
  }

  // El equipo elige a ciegas: cualquier combinación válida de sus seis sobres deja a los compañeros y descarta el resto.
  function elegirEquipo(yo: string, ids: unknown) {
    const senuelos = filasEleccion(yo, "candidata");
    const companeros = q("SELECT id FROM propuestas WHERE (a = ? OR b = ?) AND semana = ? AND evento IS NULL").all(yo, yo, semanaISO(ahora())) as Fila[];
    const elegir = companeros.length;
    const n = Array.isArray(ids) && ids.every((x) => typeof x === "string") ? new Set(ids as string[]).size : -1;
    if (!Array.isArray(ids) || n !== ids.length || n < 0) falla(400, `Elige exactamente ${elegir} sobres.`);
    if (!senuelos.length && tieneEleccion(yo)) return vistaEleccion(yo); // ya elegido: repetir devuelve lo mismo
    const suyos = new Set([...senuelos, ...companeros].map((f) => f.id as string));
    if ((ids as string[]).some((x) => !suyos.has(x))) falla(404, "Ese sobre no es tuyo.");
    if ((ids as string[]).length !== elegir) falla(400, `Elige exactamente ${elegir} sobres.`);
    for (const c of senuelos) descartar(c.id);
    return vistaEleccion(yo);
  }

  async function esperarEleccion(yo: string) {
    if (!generandoEleccion.has(yo)) generandoEleccion.set(yo, asegurarEleccion(yo).finally(() => generandoEleccion.delete(yo)));
    await generandoEleccion.get(yo);
  }

  function crearQuedada(p: Fila, extra: { local?: string; estado?: string } = {}) {
    if (p.quedada_id) return p.quedada_id as string;
    // Una sola quedada viva por par: otro match de las mismas dos personas reutiliza la que ya existe.
    const viva = q(`SELECT id FROM quedadas WHERE ((a = ? AND b = ?) OR (a = ? AND b = ?)) AND estado NOT IN ('cancelada', 'conectados')
                    ORDER BY creada DESC LIMIT 1`).get(p.a, p.b, p.b, p.a) as Fila | undefined;
    if (viva) { q("UPDATE propuestas SET quedada_id = ? WHERE id = ?").run(viva.id, p.id); return viva.id as string; }
    const id = nuevoId("Q");
    q("INSERT INTO quedadas (id, propuesta_id, a, b, estado, local, creada) VALUES (?, ?, ?, ?, ?, ?, ?)")
      .run(id, p.id, p.a, p.b, extra.estado ?? "eligiendo", extra.local ?? null, ahora());
    q("UPDATE propuestas SET quedada_id = ? WHERE id = ?").run(id, p.id);
    if (!extra.estado) kithPropone(id);
    const auto = [p.a, p.b].find(esAuto);
    if (auto && !extra.estado) programar(() => kitPropone(id, auto));
    return id;
  }

  // Al hacer match, Kith ya trae sitio y hora: la primera franja común de los dos y el mejor local
  // (patrocinados primero, dentro de la distancia máxima). Los dos tienen que aceptar.
  function kithPropone(quedadaId: string) {
    const x = q("SELECT * FROM quedadas WHERE id = ?").get(quedadaId) as Fila;
    const l = sugeridos(x.a, x.b)[0];
    if (!l) return;
    const { hora } = horaParaQuedada(disponibilidadDe(x.a), disponibilidadDe(x.b), ahora());
    q("UPDATE quedadas SET local = ?, hora = ?, propuesta_por = 'kith', estado = 'propuesta', acepta_a = 0, acepta_b = 0 WHERE id = ?")
      .run(l.id, hora, quedadaId);
  }
  function aceptarKith(quedadaId: string, quien: string) {
    const x = q("SELECT * FROM quedadas WHERE id = ?").get(quedadaId) as Fila | undefined;
    if (!x || x.estado !== "propuesta" || x.propuesta_por !== "kith") return;
    q(`UPDATE quedadas SET acepta_${x.a === quien ? "a" : "b"} = 1 WHERE id = ?`).run(x.id);
    q("UPDATE quedadas SET estado = 'confirmada' WHERE id = ? AND acepta_a = 1 AND acepta_b = 1").run(x.id);
  }

  // Hora que propone el kit: dentro de ~2 h, en punto o y media.
  function horaPropuesta() {
    const d = new Date(ahora() + 2 * 3600000);
    d.setUTCMinutes(d.getUTCMinutes() < 30 ? 30 : 60, 0, 0);
    return d.toISOString();
  }
  // La persona del kit acepta lo que propone Kith o, si no hay propuesta, propone ella.
  function kitPropone(quedadaId: string, kit: string) {
    const x = q("SELECT * FROM quedadas WHERE id = ?").get(quedadaId) as Fila;
    if (x?.estado === "propuesta" && x.propuesta_por === "kith") return aceptarKith(quedadaId, kit);
    if (!x || x.estado !== "eligiendo") return;
    const l = sugeridos(otroDe(x, kit), kit)[0];
    if (!l) return;
    q("UPDATE quedadas SET local = ?, hora = ?, propuesta_por = ?, estado = 'propuesta' WHERE id = ?").run(l.id, horaPropuesta(), kit, quedadaId);
  }

  function responder(p: Fila, yo: string, acepta: boolean) {
    const col = p.a === yo ? "resp_a" : "resp_b";
    q(`UPDATE propuestas SET ${col} = ? WHERE id = ?`).run(acepta ? 1 : 0, p.id);
    const otro = otroDe(p, yo);
    motor.registrarSenal({ de: yo, a: otro, tipo: acepta ? "acepta" : "pasa" });
    const f = q("SELECT * FROM propuestas WHERE id = ?").get(p.id) as Fila;
    if (f.resp_a === 1 && f.resp_b === 1) {
      const ev = eventoReal(f.evento);
      if (!ev?.empieza) crearQuedada(f);
      else { // evento con hora: la quedada es en el sitio del evento, media hora después de empezar
        const qid = crearQuedada(f, { local: LOCAL_EVENTO.id, estado: "confirmada" });
        q("UPDATE quedadas SET hora = ? WHERE id = ? AND propuesta_id = ?").run(new Date(ev.empieza + 30 * 60000).toISOString(), qid, f.id);
      }
    } else if (acepta && esAuto(otro) && (p.a === otro ? f.resp_a : f.resp_b) === null) programar(() => autoAcepta(p.id, otro, col));
  }
  // Lo que hace una persona del kit tras un tiempo; también se reprograma al arrancar (reconciliar).
  function autoAcepta(propuestaId: string, auto: string, colHumano: string) {
    const g = q("SELECT * FROM propuestas WHERE id = ?").get(propuestaId) as Fila;
    if (g && g[colHumano] === 1 && semanaVigente(g)) responder(g, auto, true);
  }
  function autoConfirma(quedadaId: string, humano: string) {
    const y = q("SELECT * FROM quedadas WHERE id = ?").get(quedadaId) as Fila;
    if (y?.estado === "propuesta" && y.propuesta_por === humano) q("UPDATE quedadas SET estado = 'confirmada' WHERE id = ?").run(quedadaId);
  }
  function autoLlega(quedadaId: string, lado: "a" | "b") {
    q(`UPDATE quedadas SET llegado_${lado} = 1 WHERE id = ? AND estado = 'llegado'`).run(quedadaId);
  }

  // ---------- Tap ----------
  // Cuándo se conectó cada par (también si ya había conexión de un ensayo): el segundo iPhone que
  // sigue preguntando dentro de la ventana recibe "conectados" aunque su fila de taps ya no exista.
  const conectadosEn = new Map<string, { en: number; conexion: string }>();
  const clavePar = (x: string, y: string) => (x < y ? `${x}|${y}` : `${y}|${x}`);
  function conectar(yo: string, otro: string) {
    const c = conectarEnBD(yo, otro);
    conectadosEn.set(clavePar(yo, otro), { en: ahora(), conexion: c.id });
    return c;
  }
  function conectarEnBD(yo: string, otro: string) {
    q("DELETE FROM taps WHERE (de = ? AND a = ?) OR (de = ? AND a = ?)").run(yo, otro, otro, yo);
    const x = q(`SELECT * FROM quedadas WHERE ((a = ? AND b = ?) OR (a = ? AND b = ?)) AND estado NOT IN ('cancelada', 'conectados')
                 ORDER BY creada DESC LIMIT 1`).get(yo, otro, otro, yo) as Fila | undefined;
    if (x) q("UPDATE quedadas SET estado = 'conectados' WHERE id = ?").run(x.id);
    const previa = q("SELECT * FROM conexiones WHERE (a = ? AND b = ?) OR (a = ? AND b = ?)").get(yo, otro, otro, yo) as Fila | undefined;
    motor.registrarSenal({ de: yo, a: otro, tipo: "tap" });
    motor.registrarSenal({ de: otro, a: yo, tipo: "tap" });
    const datosQuedada = (y: Fila) => ({
      origen: esDirecta(y) ? "presentacion" : "quedada",
      donde: localPorId(y.local)?.nombre ?? "Quedada",
      pregunta: (q("SELECT pregunta FROM propuestas WHERE id = ?").get(y.propuesta_id) as Fila | undefined)?.pregunta ?? null,
    });
    if (previa) {
      // Ya os conocíais (p. ej. el café sembrado de Ana y Bruno): la conexión pasa a ser este café, con su sitio, hora y pregunta.
      if (!x) return previa;
      const d = datosQuedada(x);
      q("UPDATE conexiones SET donde = ?, cuando = ?, origen = ?, pregunta = ?, quedada_id = ? WHERE id = ?")
        .run(d.donde, new Date(ahora()).toISOString(), d.origen, d.pregunta, x.id, previa.id);
      return q("SELECT * FROM conexiones WHERE id = ?").get(previa.id) as Fila;
    }
    let donde = "En persona", origen = "encuentro", pregunta: string | null = null;
    if (x) ({ origen, donde, pregunta } = datosQuedada(x));
    else {
      const ev = q(`SELECT e.lugar FROM eventos e JOIN checkins c1 ON c1.evento = e.id AND c1.usuario = ?
                    JOIN checkins c2 ON c2.evento = e.id AND c2.usuario = ? WHERE e.actual = 1`).get(yo, otro) as Fila | undefined;
      if (ev) { origen = "evento"; donde = ev.lugar; }
    }
    const id = nuevoId("C");
    q("INSERT INTO conexiones (id, a, b, donde, cuando, pregunta, origen, quedada_id, comunidad) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)")
      .run(id, yo, otro, donde, new Date(ahora()).toISOString(), pregunta, origen, x?.id ?? null, comunidadEnComun(db, yo, otro) ?? null);
    return q("SELECT * FROM conexiones WHERE id = ?").get(id) as Fila;
  }

  // Llegar y hacer tap solo cerca de la hora del café: de 30 min antes a 3 h después (sin hora, como las del agitar, siempre).
  // Con DEMO=1 o ATAJOS_DEMO=1 no hay ventana: la demo ensaya el café a cualquier hora.
  const VENTANA_ANTES_MS = 30 * 60_000, VENTANA_DESPUES_MS = 3 * 3600_000;
  const enHora = (x: Fila) => {
    if (cfg.atajosDemo || !x.hora) return true;
    const h = Date.parse(x.hora);
    return !Number.isFinite(h) || (ahora() >= h - VENTANA_ANTES_MS && ahora() <= h + VENTANA_DESPUES_MS);
  };
  // Solo se revela con una quedada confirmada/llegado del par (a su hora) o, sin quedada, estando los dos en el evento de hoy.
  const quedadaValida = (yo: string, otro: string) => (q(`SELECT * FROM quedadas WHERE ((a = ? AND b = ?) OR (a = ? AND b = ?))
    AND estado IN ('confirmada', 'llegado', 'conectados')`).all(yo, otro, otro, yo) as Fila[]).some((x) => x.estado === "conectados" || enHora(x));
  const juntosEnEvento = (yo: string, otro: string) => !!q(`SELECT 1 FROM eventos e JOIN checkins c1 ON c1.evento = e.id AND c1.usuario = ?
    JOIN checkins c2 ON c2.evento = e.id AND c2.usuario = ? WHERE e.actual = 1`).get(yo, otro);

  // Demo con un solo iPhone en un evento (DEMO=1 o KIT_AGITA=1): sin el otro iPhone, el tap de "alguien cerca"
  // conecta con una persona del kit que también está dentro, como el agitar. En modo real no existe.
  function tapCerca(yo: string) {
    if (!cfg.kitAgita || soloEquipo(yo)) falla(400, "Aún no veo el otro iPhone. Acercaos un poco más.");
    const ev = q(`SELECT e.id FROM eventos e JOIN checkins c ON c.evento = e.id AND c.usuario = ? WHERE e.actual = 1`).get(yo) as Fila | undefined;
    if (!ev) falla(403, "Para conectar hace falta una quedada confirmada o estar en el mismo evento.");
    const kits = (q("SELECT usuario FROM checkins WHERE evento = ? AND usuario != ?").all(ev!.id, yo) as Fila[])
      .map((r) => r.usuario as string)
      .filter((id) => esAuto(id) && compartenComunidad(db, yo, id)
        && !q("SELECT 1 FROM conexiones WHERE (a = ? AND b = ?) OR (a = ? AND b = ?)").get(yo, id, id, yo));
    const kit = kits[Math.floor(Math.random() * kits.length)];
    if (!kit) falla(404, "Ya conoces a todo el que está en el evento.");
    return { estado: "conectados", conexion: verConexion(conectar(yo, kit), yo) };
  }

  function tap(yo: string, con: string) {
    if (con === "cerca") return tapCerca(yo);
    let otro = con;
    if (con?.startsWith("Q")) { // sin Multipeer (persona del kit) o en cualquier quedada: el id de la quedada
      const x = quedadaDe(con, yo);
      otro = otroDe(x, yo);
      if (x.estado === "cancelada") falla(409, "Esta quedada se ha cancelado.");
      // Ya conectados (el otro iPhone lo confirmó o se reabre la pantalla): se devuelve la conexión de siempre.
      const hecha = x.estado === "conectados"
        ? q("SELECT * FROM conexiones WHERE (a = ? AND b = ?) OR (a = ? AND b = ?) LIMIT 1").get(yo, otro, otro, yo) as Fila | undefined
        : undefined;
      if (hecha) return { estado: "conectados", conexion: verConexion(hecha, yo) };
    }
    if (!otro || otro === yo || !usuario(otro)) falla(400, "No sé con quién has hecho tap.");
    const t = ahora();
    const mem = conectadosEn.get(clavePar(yo, otro));
    if (mem && t - mem.en < cfg.ventanaTap) {
      const c = q("SELECT * FROM conexiones WHERE id = ?").get(mem.conexion) as Fila | undefined;
      if (c) return { estado: "conectados", conexion: verConexion(c, yo) };
    }
    const reciente = q(`SELECT * FROM conexiones WHERE ((a = ? AND b = ?) OR (a = ? AND b = ?)) AND cuando >= ?`)
      .get(otro, yo, yo, otro, new Date(t - cfg.ventanaTap).toISOString()) as Fila | undefined;
    if (reciente) return { estado: "conectados", conexion: verConexion(reciente, yo) };
    const xq = con.startsWith("Q") ? quedadaDe(con, yo) : undefined;
    // La quedada ya terminó en conexión (la app se enteró tarde, p. ej. por el sondeo): se devuelve esa conexión.
    if (xq?.estado === "conectados") {
      const hecha = q(`SELECT * FROM conexiones WHERE (a = ? AND b = ?) OR (a = ? AND b = ?)`).get(otro, yo, yo, otro) as Fila | undefined;
      if (hecha) return { estado: "conectados", conexion: verConexion(hecha, yo) };
    }
    const enQuedada = quedadaValida(yo, otro);
    if (!enQuedada && !juntosEnEvento(yo, otro)) falla(403, "Para conectar hace falta una quedada confirmada o estar en el mismo evento.");
    const suyo = q("SELECT en FROM taps WHERE de = ? AND a = ?").get(otro, yo) as Fila | undefined;
    // En un café directo de una presentación la otra persona es del kit y toca sola, aunque alguien la vea desde un móvil.
    const kitEnDirecta = !!xq && !!usuario(otro)?.kit && esDirecta(xq);
    // Sin su iPhone, el tap lo confirma quien está allí: fuera de la demo, solo tras marcar «He llegado».
    // En la quedada del agitar (en el evento) el check-in ya cuenta como llegada.
    const yoLlegue = !!xq && (!!(xq.a === yo ? xq.llegado_a : xq.llegado_b) || xq.local === LOCAL_EVENTO.id || xq.local === LOCAL_CERCA.id);
    const sinSuMovil = (enQuedada && kitSinNadie(otro)) || kitEnDirecta;
    if (sinSuMovil && !kitSeMueveSolo() && !yoLlegue) falla(409, "Marca «He llegado» antes de conectar.");
    if (sinSuMovil || (suyo && t - suyo.en < cfg.ventanaTap)) return { estado: "conectados", conexion: verConexion(conectar(yo, otro), yo) };
    q("INSERT INTO taps (de, a, en) VALUES (?, ?, ?) ON CONFLICT (de, a) DO UPDATE SET en = excluded.en").run(yo, otro, t);
    return { estado: "esperando" };
  }

  // ---------- Evento: check-in con ubicación ----------
  const PRECISION_MAX_M = 150; // una precisión peor no ensancha más la geocerca
  const eventoOFalla = (id: string) => (q("SELECT * FROM eventos WHERE id = ?").get(id) as Fila | undefined) ?? falla(404, "No encuentro ese evento.");
  // Para el equipo de la demo (sandbox) solo cuentan los del equipo: nunca «40 aquí» por la gente precargada del kit.
  const asistentesDe = (ev: string, yo?: string) => yo && soloEquipo(yo)
    ? (q("SELECT usuario FROM checkins WHERE evento = ?").all(ev) as Fila[]).filter((f) => soloEquipo(f.usuario as string)).length
    : (q("SELECT COUNT(*) AS n FROM checkins WHERE evento = ?").get(ev) as Fila).n as number;
  const fmtDistancia = (m: number) => (m < 1000 ? `${Math.round(m / 10) * 10} m` : `${(m / 1000).toFixed(1).replace(".", ",")} km`);
  /** Comprueba que `body.lat/lon` está dentro de la geocerca (radio + precisión). Con DEMO=1 o ATAJOS_DEMO=1 no se mira. */
  function comprobarDentro(ev: Fila, body: Fila) {
    if (cfg.atajosDemo) return;
    const lat = Number(body.lat), lon = Number(body.lon);
    if (body.lat == null || body.lon == null || !Number.isFinite(lat) || !Number.isFinite(lon) || Math.abs(lat) > 90 || Math.abs(lon) > 180) {
      falla(403, "Para entrar en el evento necesitamos tu ubicación. Actívala y vuelve a probar.");
    }
    const precision = Math.min(Math.max(Number(body.precision) || 0, 0), PRECISION_MAX_M);
    const m = km({ lat, lon }, { lat: ev.lat ?? NOVA_HOUSE.lat, lon: ev.lon ?? NOVA_HOUSE.lon }) * 1000;
    if (m > RADIO_EVENTO_M + precision) falla(403, `Estás a ${fmtDistancia(m)} de ${ev.lugar}. El check-in se hace allí.`);
  }
  /** Ya dentro, nada que mirar; si no, la ubicación decide (o el modo demo). */
  function asegurarCheckin(yo: string, ev: Fila, body: Fila) {
    if (q("SELECT 1 FROM checkins WHERE evento = ? AND usuario = ?").get(ev.id, yo)) return;
    comprobarDentro(ev, body);
    q("INSERT OR IGNORE INTO checkins VALUES (?, ?, ?)").run(ev.id, yo, ahora());
  }

  const DIA_MS = 24 * 3600000;
  const estadoEvento = (e: Fila): "proximo" | "en_curso" | "terminado" =>
    e.empieza == null || ahora() >= e.empieza ? (e.termina != null && ahora() > e.termina ? "terminado" : "en_curso") : "proximo";
  function vistaEvento(e: Fila, yo: string) {
    const estado = estadoEvento(e);
    const inscritos = soloEquipo(yo)
      ? (q("SELECT usuario FROM inscritos WHERE evento = ?").all(e.id) as Fila[]).filter((f) => soloEquipo(f.usuario as string)).length
      : (q("SELECT COUNT(*) AS n FROM inscritos WHERE evento = ?").get(e.id) as Fila).n as number;
    return {
      id: e.id, nombre: e.nombre, lugar: e.lugar, asistentes: estado === "proximo" ? inscritos : asistentesDe(e.id, yo),
      lat: e.lat ?? NOVA_HOUSE.lat, lon: e.lon ?? NOVA_HOUSE.lon, radio_m: RADIO_EVENTO_M,
      dentro: !!q("SELECT 1 FROM checkins WHERE evento = ? AND usuario = ?").get(e.id, yo),
      ...(e.empieza != null ? { empieza: new Date(e.empieza).toISOString() } : {}),
      ...(e.termina != null ? { termina: new Date(e.termina).toISOString() } : {}),
      estado,
    };
  }

  // ---------- Posibles conexiones antes del evento ----------
  const MAX_POSIBLES = 4; // memoria de trabajo: no más de 4 por evento y persona
  const posiblesEnCurso = new Map<string, Promise<void>>();
  async function generarPosibles(yo: string, ev: Fila) {
    const todas = q("SELECT * FROM propuestas WHERE (a = ? OR b = ?) AND evento = ?").all(yo, yo, ev.id) as Fila[];
    if (todas.length) return; // ya generadas: siempre las mismas
    const ya = new Set([yo, ...conectadosCon(yo)]);
    if (soloEquipo(yo)) { // ultra demo: solo compañeros del equipo inscritos
      const otros = (q("SELECT usuario FROM inscritos WHERE evento = ? AND usuario != ?").all(ev.id, yo) as Fila[])
        .map((r) => r.usuario as string).filter((id) => !ya.has(id) && soloEquipo(id)).slice(0, MAX_POSIBLES);
      for (const otro of otros) insertarPropuesta(await contenidoPar(yo, otro), { evento: ev.id });
      return;
    }
    const sala = (q("SELECT usuario FROM inscritos WHERE evento = ?").all(ev.id) as Fila[]).map((r) => r.usuario as string);
    const validas = ((await gastando(yo, (m) => m.proponerSemana(sala))).get(yo) ?? []).map((x) => desde(x, yo))
      .filter((pm) => pm.a === yo && pm.b !== yo && !ya.has(pm.b) && compartenComunidad(db, yo, pm.b));
    let n = 0;
    for (const pm of validas) {
      if (n >= MAX_POSIBLES) break;
      if (ya.has(pm.b)) continue;
      ya.add(pm.b);
      insertarPropuesta(pm, { evento: ev.id });
      n++;
    }
  }
  async function verPosibles(yo: string, ev: Fila) {
    const estado = estadoEvento(ev);
    const base = { estado, ...(ev.empieza != null ? { empieza: new Date(ev.empieza).toISOString() } : {}) };
    if (estado !== "proximo") return { ...base, posibles: [] };
    q("INSERT OR IGNORE INTO inscritos VALUES (?, ?)").run(ev.id, yo);
    const clave = `${ev.id}|${yo}`;
    let tarea = posiblesEnCurso.get(clave);
    if (!tarea) {
      tarea = generarPosibles(yo, ev).finally(() => posiblesEnCurso.delete(clave));
      posiblesEnCurso.set(clave, tarea);
    }
    await tarea;
    const filas = q("SELECT * FROM propuestas WHERE (a = ? OR b = ?) AND evento = ? ORDER BY creada").all(yo, yo, ev.id) as Fila[];
    const vistas = filas.map((p) => verPropuesta(p, yo)).filter((v) => ["pendiente", "aceptada", "match"].includes(v.estado));
    return { ...base, posibles: vistas };
  }

  // ---------- Sala del evento ----------
  // Cuándo se calculó la sala de cada persona: solo se vuelve a llamar al motor si ha entrado alguien desde entonces.
  const salaCalculada = new Map<string, number>();
  const salaEnCurso = new Map<string, Promise<void>>();
  const esDeAgitar = (pid: string) => !!q("SELECT 1 FROM agitados WHERE propuesta_id = ? LIMIT 1").get(pid);
  async function completarSala(yo: string, ev: string) {
    const clave = `${ev}|${yo}`;
    const todas = q("SELECT * FROM propuestas WHERE (a = ? OR b = ?) AND evento = ?").all(yo, yo, ev) as Fila[];
    const vivas = todas.filter((p) => !esDeAgitar(p.id) && !p.quedada_id && (p.a === yo ? p.resp_a : p.resp_b) == null);
    if (vivas.length >= POR_SEMANA) return;
    const ultima = salaCalculada.get(clave);
    if (ultima != null && !q("SELECT 1 FROM checkins WHERE evento = ? AND usuario != ? AND en > ? LIMIT 1").get(ev, yo, ultima)) return;
    salaCalculada.set(clave, ahora());
    if (soloEquipo(yo)) { // ultra demo: en la sala solo te salen los del equipo que han entrado
      const ya = new Set([...todas.map((p) => otroDe(p, yo)), ...conectadosCon(yo)]);
      const companeros = (q("SELECT usuario FROM checkins WHERE evento = ? AND usuario != ?").all(ev, yo) as Fila[])
        .map((r) => r.usuario as string).filter((id) => !ya.has(id) && soloEquipo(id));
      for (const otro of companeros) {
        if (vivas.length >= POR_SEMANA) break;
        vivas.push({ id: insertarPropuesta(await contenidoPar(yo, otro), { evento: ev }) });
      }
      return;
    }
    // A quien ya conoces (Tus kith) no te lo propone la sala: el motor elige solo entre el resto.
    const ya = new Set([...todas.map((p) => otroDe(p, yo)), ...conectadosCon(yo)]);
    const sala = (q("SELECT usuario FROM checkins WHERE evento = ?").all(ev) as Fila[]).map((r) => r.usuario as string).filter((id) => !ya.has(id) || id === yo);
    // El filtro de comunidad va antes del tope: los de fuera no gastan los huecos.
    const validas = ((await gastando(yo, (m) => m.proponerSemana(sala))).get(yo) ?? []).map((x) => desde(x, yo))
      .filter((pm) => pm.a === yo && pm.b !== yo && !ya.has(pm.b) && compartenComunidad(db, yo, pm.b));
    for (const pm of validas) {
      if (vivas.length >= POR_SEMANA) break;
      if (ya.has(pm.b)) continue;
      ya.add(pm.b);
      vivas.push({ id: insertarPropuesta(pm, { evento: ev }) });
    }
  }
  async function verSala(yo: string, ev: Fila) {
    if (!cfg.atajosDemo && !q("SELECT 1 FROM checkins WHERE evento = ? AND usuario = ?").get(ev.id, yo)) {
      falla(403, `Haz check-in en ${ev.lugar} para ver quién hay en la sala.`);
    }
    asegurarCheckin(yo, ev, {});
    const clave = `${ev.id}|${yo}`;
    let tarea = salaEnCurso.get(clave);
    if (!tarea) {
      tarea = completarSala(yo, ev.id).finally(() => salaEnCurso.delete(clave));
      salaEnCurso.set(clave, tarea);
    }
    await tarea;
    const filas = q("SELECT * FROM propuestas WHERE (a = ? OR b = ?) AND evento = ? ORDER BY creada").all(yo, yo, ev.id) as Fila[];
    const vistas = filas.map((p) => ({ agitar: esDeAgitar(p.id), p: verPropuesta(p, yo) }));
    return {
      // Te conviene aquí: lo que propone la sala, sin lo que ya pasaste. Ya conectados: los pares del agitar.
      propuestas: vistas.filter((v) => !v.agitar && (v.p.estado === "pendiente" || v.p.estado === "aceptada" || v.p.estado === "match")).map((v) => v.p),
      conectados: vistas.filter((v) => v.agitar).map((v) => v.p),
      asistentes: asistentesDe(ev.id, yo),
    };
  }

  // ---------- Agitar ----------
  const dormir = (ms: number) => new Promise((r) => setTimeout(r, ms));
  // Fila de un agitado fuera de un evento: `evento` lleva esta marca y la fila guarda dónde se agitó.
  const CERCA = "~cerca";
  const RADIO_AGITAR_M = 200;
  async function emparejarAgitados(evento: string, miFila: number, yo: string, otro: string, suFila?: number) {
    // Primero se reservan los dos (síncrono) para que nadie más se cuele mientras el motor contesta.
    q("UPDATE agitados SET con = ? WHERE id = ?").run(otro, miFila);
    if (suFila) q("UPDATE agitados SET con = ? WHERE id = ?").run(yo, suFila);
    const enEvento = evento !== CERCA ? evento : null;
    // Volver a agitar con la misma persona en el mismo evento (o fuera) reutiliza su propuesta y su quedada: sin duplicados.
    const ya = q(`SELECT p.id FROM propuestas p JOIN agitados g ON g.propuesta_id = p.id
                  WHERE p.evento IS ? AND ((p.a = ? AND p.b = ?) OR (p.a = ? AND p.b = ?)) AND p.quedada_id IS NOT NULL LIMIT 1`)
      .get(enEvento, yo, otro, otro, yo) as Fila | undefined;
    if (ya) {
      q("UPDATE agitados SET propuesta_id = ? WHERE id IN (?, ?)").run(ya.id, miFila, suFila ?? -1);
      return;
    }
    let pid: string;
    try {
      pid = insertarPropuesta(await contenidoPar(yo, otro), { ...(enEvento ? { evento: enEvento } : {}), resp: 1 });
    } catch (e) { // sin propuesta no hay par: se cierran las dos filas para que nadie espere ni quede reservado
      q("UPDATE agitados SET con = '-' WHERE id IN (?, ?)").run(miFila, suFila ?? -1);
      console.warn(`[agitar] ${(e as Error).message}`);
      return;
    }
    const p = q("SELECT * FROM propuestas WHERE id = ?").get(pid) as Fila;
    crearQuedada(p, { local: enEvento ? LOCAL_EVENTO.id : LOCAL_CERCA.id, estado: "confirmada" });
    q("UPDATE agitados SET propuesta_id = ? WHERE id IN (?, ?)").run(pid, miFila, suFila ?? -1);
  }

  /** Mismas reglas que en el evento: el equipo de la demo solo con el equipo; el resto, con quien comparte comunidad. */
  const puedenAgitar = (yo: string, otro: string) =>
    soloEquipo(yo) || soloEquipo(otro) ? soloEquipo(yo) && soloEquipo(otro) : compartenComunidad(db, yo, otro);

  /** Posición que manda la app, si es válida. */
  function posicionDe(body: Fila) {
    const lat = Number(body.lat), lon = Number(body.lon);
    if (body.lat == null || body.lon == null || !Number.isFinite(lat) || !Number.isFinite(lon) || Math.abs(lat) > 90 || Math.abs(lon) > 180) return undefined;
    return { lat, lon, precision: Math.min(Math.max(Number(body.precision) || 0, 0), PRECISION_MAX_M) };
  }

  /** El evento de ahora en el que estás dentro (check-in): solo etiqueta el agitado, nunca lo limita. */
  function eventoDentro(yo: string, pedido?: string, body: Fila = {}): Fila | undefined {
    if (pedido) {
      const ev = eventoOFalla(pedido);
      try { asegurarCheckin(yo, ev, body); return ev; } catch { return undefined; }
    }
    return q(`SELECT e.* FROM eventos e JOIN checkins c ON c.evento = e.id AND c.usuario = ? WHERE e.actual = 1`).get(yo) as Fila | undefined;
  }

  /**
   * Un agitado, en cualquier sitio. Empareja con quien agita a ± 5 s y cerca: a menos de 200 m (más la precisión
   * de los dos, hasta 100 m) o dentro del mismo evento. El evento solo pone la etiqueta (la propuesta y la quedada
   * son «del evento» si los dos están dentro); nunca deja fuera a nadie. Quien ya está en tu red no sale.
   * En la demo (DEMO=1 o ATAJOS_DEMO=1), si nadie agita contigo, alguien del kit te devuelve el agitado.
   * La posición solo vive mientras se busca.
   */
  async function agitar(yo: string, pedido: string | undefined, en: string, body: Fila) {
    const ev = eventoDentro(yo, pedido, body);
    // Sin posición: la del evento en el que estás; en la demo, la de la sede (dos simuladores sin GPS se encuentran).
    const pos = posicionDe(body)
      ?? (ev ? { lat: (ev.lat as number) ?? NOVA_HOUSE.lat, lon: (ev.lon as number) ?? NOVA_HOUSE.lon, precision: RADIO_EVENTO_M / 2 } : undefined)
      ?? (cfg.atajosDemo ? { lat: NOVA_HOUSE.lat, lon: NOVA_HOUSE.lon, precision: 100 } : undefined)
      ?? falla(400, "Para agitar necesitamos saber que estáis cerca. Activa la ubicación y vuelve a agitar.");
    const marca = (ev?.id as string | undefined) ?? CERCA;
    const t = Number.isFinite(Date.parse(en)) ? Date.parse(en) : ahora();
    const fila = Number(q("INSERT INTO agitados (evento, usuario, en, recibido, lat, lon, precision) VALUES (?, ?, ?, ?, ?, ?, ?)")
      .run(marca, yo, t, ahora(), pos.lat, pos.lon, pos.precision).lastInsertRowid);
    const enRed = new Set(conectadosCon(yo));
    const cerca = (f: Fila) => (marca !== CERCA && f.evento === marca) || (f.lat != null && f.lon != null &&
      km(pos, { lat: f.lat as number, lon: f.lon as number }) * 1000 <= RADIO_AGITAR_M + Math.min(pos.precision + Number(f.precision ?? 0), 100));
    const par = (q(`SELECT * FROM agitados WHERE usuario != ? AND con IS NULL AND ABS(recibido - ?) <= ? AND recibido >= ?
                   ORDER BY ABS(recibido - ?)`).all(yo, ahora(), cfg.ventanaAgitar, ahora() - 15000, ahora()) as Fila[])
      // El equipo de la demo se vuelve a encontrar aunque ya sean kith: la demo con dos iPhone se repite.
      // El equipo de la demo (solo se empareja entre sí) no depende del GPS: dentro de un edificio puede fallar.
      .find((f) => puedenAgitar(yo, f.usuario as string) && (cerca(f) || (soloEquipo(yo) && soloEquipo(f.usuario as string))) &&
        (!enRed.has(f.usuario as string) || (soloEquipo(yo) && soloEquipo(f.usuario as string))));
    // La etiqueta del evento, solo si los dos están dentro del mismo.
    if (par) await emparejarAgitados(par.evento === marca ? marca : CERCA, fila, yo, par.usuario as string, par.id as number);
    else {
      const fin = Date.now() + cfg.esperaAgitar;
      while (Date.now() < fin) {
        const f = q("SELECT con FROM agitados WHERE id = ?").get(fila) as Fila;
        if (f.con) break;
        await dormir(50);
      }
      const f = q("SELECT con FROM agitados WHERE id = ?").get(fila) as Fila;
      if (!f.con && cfg.kitAgita) {
        // Demo: alguien del kit «agita contigo». En el evento, de los que están dentro; si no hay, cualquiera de tu comunidad.
        const dentro = ev ? (q("SELECT usuario FROM checkins WHERE evento = ? AND usuario != ?").all(ev.id, yo) as Fila[]).map((r) => r.usuario as string) : [];
        const todos = (q("SELECT id FROM usuarios WHERE kit = 1").all() as Fila[]).map((r) => r.id as string);
        const vale = (id: string) => id !== yo && esAuto(id) && compartenComunidad(db, yo, id) && !enRed.has(id);
        const kits = dentro.filter(vale).length ? dentro.filter(vale) : todos.filter(vale);
        const kit = kits[Math.floor(Math.random() * kits.length)];
        // Sigue libre (nadie llegó mientras se elegía): se reserva para el kit.
        if (kit && !(q("SELECT con FROM agitados WHERE id = ?").get(fila) as Fila).con) await emparejarAgitados(marca, fila, yo, kit);
      }
      // Nadie llegó: se cierra la fila para que un agitado tardío no se empareje con alguien que ya se fue.
      q("UPDATE agitados SET con = '-' WHERE id = ? AND con IS NULL").run(fila);
    }
    const finPropuesta = Date.now() + cfg.esperaPropuesta;
    try {
      while (Date.now() < finPropuesta) { // espera a que el otro lado termine de crear la propuesta
        const f = q("SELECT con, propuesta_id FROM agitados WHERE id = ?").get(fila) as Fila;
        if (!f.con || f.con === "-") return {};
        if (f.propuesta_id) return { otro: ficha(f.con as string, yo), propuesta: verPropuesta(propuestaDe(f.propuesta_id as string, yo), yo) };
        await dormir(50);
      }
      return {};
    } finally {
      // La posición solo sirve para emparejar: cuando ya no se busca, se borra (la del otro, cuando termine el suyo).
      q("UPDATE agitados SET lat = NULL, lon = NULL, precision = NULL WHERE id = ? AND con IS NOT NULL").run(fila);
    }
  }

  const grafo = montarGrafo({ db, personas: fuente.personas, usuario, indiceEquipo });
  const presentaciones = montarPresentaciones({
    db, ahora, atajosDemo: cfg.atajosDemo, aceptaCarlaMs: cfg.aceptaCarla, falla, nuevoId, usuario, revelada, controlado,
    personas: fuente.personas, insertarPropuesta, crearQuedada, aceptarKith, programar,
    // Demo del equipo: presentaciones al momento y con la red prestada (server/api/grafo.ts), para enseñarlas en vivo.
    sugerirDemo: (yo, otro) => (indiceEquipo(yo) != null || indiceEquipo(otro) != null ? grafo.sugerirPara(yo, otro) : null),
    sinEspera: (a, b) => indiceEquipo(a) != null || indiceEquipo(b) != null,
  });
  const gracias = montarGracias({
    db, ahora, demo: cfg.demo, graciasKitMs: cfg.graciasKit, falla, nuevoId, usuario, revelada, programar,
    registrarSenal: (s) => motor.registrarSenal(s),
  });

  // ---------- Rutas ----------
  type Ruta = [string, RegExp, (c: Ctx) => unknown, boolean?];
  const rutas: Ruta[] = [
    ["GET", /^\/api\/salud$/, () => {
      // Fuera de DEMO=1, sin clave de Claude el motor real solo usa plantillas: también es un motor degradado.
      const sinClaude = !cfg.demo && motor.origen === "real" && !process.env.ANTHROPIC_API_KEY && !process.env.ANTHROPIC_AUTH_TOKEN && process.env.KITH_CLAUDE !== "1";
      const degradado = motor.origen === "stub" || motor.degradado() || sinClaude;
      const motivo = sinClaude && !motor.degradado() ? "sin ANTHROPIC_API_KEY: el motor real va con plantillas, sin Claude" : motor.motivo();
      return { ok: true, demo: cfg.demo, atajos: cfg.atajosDemo, motor_degradado: degradado, version: VERSION, motor: motor.origen, motivo };
    }, true],

    // Entrar como cualquier persona del kit solo con DEMO=1 o ATAJOS_DEMO=1: en el servidor público
    // (modo real) dejaría suplantarlas. La app no usa esta ruta (el alta de demo va por /api/alta con demo-…).
    ["POST", /^\/api\/demo\/entrar$/, ({ body }) => {
      if (!cfg.atajosDemo) falla(404, "Ruta no encontrada.");
      const u = usuario(String(body.persona_id ?? ""));
      if (!u || !u.kit) falla(404, "No existe esa persona.");
      const token = randomUUID();
      q("INSERT INTO tokens VALUES (?, ?, ?)").run(token, u!.id, ahora());
      return { token, usuario: verUsuario(u!) };
    }, true],

    ["POST", /^\/api\/demo\/equipo\/reiniciar$/, ({ yo }) => reiniciarDemoEquipo(yo)],

    // Modo "dos iPhone": propuesta mutua entre dos usuarios (match: true la deja ya en quedada).
    // Los ids se teclean a mano (U + hex en minúsculas, R/NV- en mayúsculas): se aceptan con cualquier mayúscula.
    ["POST", /^\/api\/demo\/pareja$/, async ({ yo, body }) => {
      const a0 = String(body.a ?? "").trim(), b0 = String(body.b ?? "").trim();
      if (!a0 || !b0) falla(400, "Necesito dos personas distintas: { a, b }.");
      const a = idDe(a0), b = idDe(b0);
      if (!a || !b) falla(404, `No existe esa persona (${!a ? a0 : b0}). Copia su id desde Yo › Ajustes en su iPhone.`);
      if (a === b) falla(400, "Ese id es el tuyo: pon el de la otra persona.");
      // Con dos iPhone reales sigue funcionando; las personas del kit solo en demo.
      if (!cfg.atajosDemo && (usuario(a!)!.kit || usuario(b!)!.kit)) falla(403, "Solo en el modo demo.");
      if (yo !== a && yo !== b) falla(403, "Solo puedes emparejarte tú.");
      // En modo real hace falta el sí de los dos: se crea una propuesta que tú ya aceptas y la otra persona decide.
      // Cuenta en las 3 semanales de cada uno; match: true solo con DEMO=1 o ATAJOS_DEMO=1.
      const real = !cfg.atajosDemo, otro = yo === a ? b! : a!;
      // Con DEMO=1 o ATAJOS_DEMO=1 es idempotente: si ya hay quedada viva o propuesta sin cerrar entre los dos,
      // se devuelve esa (doble toque). En modo real manda la regla de QA: repetirla da 409.
      const viva = real ? undefined : q(`SELECT id, propuesta_id FROM quedadas WHERE ((a = ? AND b = ?) OR (a = ? AND b = ?)) AND estado NOT IN ('cancelada', 'conectados')
                      ORDER BY creada DESC LIMIT 1`).get(a, b, b, a) as Fila | undefined;
      if (viva) return { propuesta_id: viva.propuesta_id, quedada_id: viva.id };
      const pendiente = real ? undefined : q(`SELECT * FROM propuestas WHERE ((a = ? AND b = ?) OR (a = ? AND b = ?)) AND semana = ? AND evento IS NULL AND quedada_id IS NULL
                           AND COALESCE(resp_a, 1) = 1 AND COALESCE(resp_b, 1) = 1 ORDER BY creada DESC LIMIT 1`).get(a, b, b, a, semanaISO(ahora())) as Fila | undefined;
      if (pendiente) {
        if (!body.match) return { propuesta_id: pendiente.id };
        q("UPDATE propuestas SET resp_a = 1, resp_b = 1 WHERE id = ?").run(pendiente.id);
        return { propuesta_id: pendiente.id, quedada_id: crearQuedada(q("SELECT * FROM propuestas WHERE id = ?").get(pendiente.id) as Fila) };
      }
      if (real) {
        if (propuestasDeLaSemana(yo) >= POR_SEMANA || propuestasDeLaSemana(otro) >= POR_SEMANA) falla(409, "Ya tenéis las propuestas de esta semana.");
        if (q("SELECT 1 FROM propuestas WHERE ((a = ? AND b = ?) OR (a = ? AND b = ?)) AND semana = ? AND evento IS NULL")
          .get(a, b, b, a, semanaISO(ahora()))) falla(409, "Ya tenéis una propuesta esta semana.");
      }
      const id = insertarPropuesta(await contenidoPar(a!, b!), !real && body.match ? { resp: 1 } : {});
      if (real) q(`UPDATE propuestas SET resp_${yo === a ? "a" : "b"} = 1 WHERE id = ?`).run(id);
      const p = q("SELECT * FROM propuestas WHERE id = ?").get(id) as Fila;
      const quedada_id = !real && body.match ? crearQuedada(p) : undefined;
      return { propuesta_id: id, ...(quedada_id ? { quedada_id } : {}) };
    }],

    ["POST", /^\/api\/alta$/, async ({ body }) => {
      if (!body.apple_user) falla(400, "Falta apple_user.");
      // Apple solo manda el nombre la primera vez: al volver a entrar llega vacío y no hace falta.
      const appleUser = texto(body.apple_user, "apple_user", 255), nombre = textoOpc(body.nombre, "nombre", 80);
      const email = textoOpc(body.email, "email", 254) || null, novaPerfil = textoOpc(body.nova_perfil, "nova_perfil", 500);
      const idToken = textoOpc(body.identity_token, "identity_token", 8192);
      const esDemo = appleUser.startsWith("demo-");
      // Apple: con el token se comprueba firma, emisor, bundle id, caducidad y que el sub sea este apple_user.
      let verificado = false;
      if (idToken) {
        const sub = await verificarIdentityToken(idToken, { claves: appleClaves, audiencias: appleAudiencias, ahoraMs: ahora() })
          .catch((e) => { throw e instanceof ErrorApple ? new ErrorHttp(e.codigo, e.message) : e; });
        if (sub !== appleUser) falla(401, "No hemos podido comprobar tu cuenta de Apple. Vuelve a entrar con Apple.");
        verificado = true;
      } else if (appleVerificar && (!esDemo || !cfg.atajosDemo)) falla(401, "Falta la comprobación de tu cuenta de Apple. Actualiza la app y vuelve a entrar.");
      // Las cuentas demo-… son siempre nuevas, con sufijo propio del servidor: nadie puede reentrar en una ajena.
      let u = esDemo ? undefined : (q("SELECT * FROM usuarios WHERE apple_user = ?").get(appleUser) as Fila | undefined);
      if (u && !verificado) falla(409, "Esa cuenta ya existe. Entra con Apple desde la app para recuperarla.");
      if (body.comunidad != null && !esComunidad(body.comunidad)) falla(400, "Esa comunidad no existe.");
      if (!u) {
        // Solo una cuenta nueva necesita nombre (es el que se ve al revelar). La app lo pide y vuelve a llamar.
        if (!nombre) falla(400, "Falta tu nombre.");
        const id = nuevoId("U");
        const disp = normalizarDisponibilidad(body.disponibilidad);
        const guardado = esDemo ? `${appleUser.slice(0, 100)}-${randomBytes(6).toString("hex")}` : appleUser;
        q(`INSERT INTO usuarios (id, apple_user, email, nombre, puesto, empresa, ciudad, nova_importado, disponibilidad, comunidades) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)`)
          .run(id, guardado, email, nombre, "", "", "Madrid", 0, disp.length ? JSON.stringify(disp) : null,
            JSON.stringify([body.comunidad ?? COMUNIDAD_POR_DEFECTO]));
        // Nova tarda 45-100 s: el alta no espera. El perfil llega a la ficha cuando Nova responde.
        if (novaPerfil) importarNovaEnSegundoPlano(id, novaPerfil);
        // Con el correo de Apple también cuenta como registro (altas por comunidad de /api/stats).
        if (email && !esDemo) {
          q(`INSERT INTO registros (email, nombre, comunidad, usuario, en) VALUES (?, ?, ?, ?, ?)
             ON CONFLICT (email) DO UPDATE SET nombre = excluded.nombre, comunidad = excluded.comunidad, usuario = excluded.usuario, en = excluded.en`)
            .run(email.toLowerCase(), nombre, (body.comunidad as string | undefined) ?? COMUNIDAD_POR_DEFECTO, id, ahora());
        }
        u = usuario(id)!;
      }
      const token = randomUUID();
      q("INSERT INTO tokens VALUES (?, ?, ?)").run(token, u.id, ahora());
      return { token, usuario: verUsuario(u) };
    }, true],

    // Nombre y correo al final del alta (los queremos todos). Un correo, una fila: si repite, se actualiza.
    ["POST", /^\/api\/registro$/, ({ yo, body }) => {
      const nombre = String(body.nombre ?? "").trim(), email = String(body.email ?? "").trim().toLowerCase();
      if (!nombre) falla(400, "Falta tu nombre.");
      if (!/^[^\s@]+@[^\s@]+\.[^\s@]{2,}$/.test(email)) falla(400, "Ese correo no parece válido.");
      if (body.comunidad != null && !esComunidad(body.comunidad)) falla(400, "Esa comunidad no existe.");
      const comunidad = (body.comunidad as string | undefined) ?? comunidadPrincipal(db, yo);
      q(`INSERT INTO registros (email, nombre, comunidad, usuario, en) VALUES (?, ?, ?, ?, ?)
         ON CONFLICT (email) DO UPDATE SET nombre = excluded.nombre, comunidad = excluded.comunidad, usuario = excluded.usuario, en = excluded.en`)
        .run(email, nombre, comunidad, yo, ahora());
      return { ok: true };
    }],

    ["GET", /^\/api\/stats$/, () => {
      const filas = q("SELECT comunidad, COUNT(*) AS n FROM registros GROUP BY comunidad").all() as Fila[];
      return { altas: { total: filas.reduce((s, f) => s + f.n, 0), por_comunidad: Object.fromEntries(filas.map((f) => [f.comunidad, f.n])) } };
    }, true],

    ["POST", /^\/api\/entrevista\/turno$/, async ({ yo, body }) => {
      const u = usuario(yo)!;
      const historial = historialValido(body.historial);
      // Solo se pasa perfil si viene de Nova: con uno inventado el guion se saltaría "¿a qué te dedicas?".
      const deNova = u.nova_importado ? { nombre: u.nombre, puesto: u.puesto, empresa: u.empresa, ciudad: u.ciudad } : null;
      const r = await gastando(yo, (m) => m.turnoEntrevista(historial, deNova));
      if (r.terminado && r.perfil) {
        // Lo que escribe o dicta una persona se cita luego a otras: se guarda sin datos personales y con tope de longitud.
        const lista = (x: unknown) => (Array.isArray(x) ? x : []).slice(0, MAX_ITEMS).map((t) => limpiar(String(t), u)).filter(Boolean);
        const regla = limpiar(String(r.perfil.regla ?? ""), u);
        // Puesto y empresa salen de la entrevista si Nova no los dio; la ciudad solo si no es de Nova.
        q(`UPDATE usuarios SET busca = ?, ofrece = ?, regla = ?,
             puesto = CASE WHEN puesto = '' THEN ? ELSE puesto END,
             empresa = CASE WHEN empresa = '' THEN ? ELSE empresa END,
             ciudad = CASE WHEN nova_importado = 0 AND ? <> '' THEN ? ELSE ciudad END
           WHERE id = ?`)
          .run(JSON.stringify(lista(r.perfil.busca)), JSON.stringify(lista(r.perfil.ofrece)), regla || null,
            String(r.perfil.rol ?? ""), String(r.perfil.empresa ?? ""), String(r.perfil.ciudad ?? ""), String(r.perfil.ciudad ?? ""), yo);
      }
      if (r.terminado && r.perfil) buscarEnNovaTrasEntrevista(yo); // en segundo plano: 45-100 s
      return { ...(r.pregunta ? { pregunta: r.pregunta } : {}), terminado: r.terminado, ...(r.terminado ? { usuario: verUsuario(usuario(yo)!) } : {}) };
    }],

    // Alta sin chat: la app manda el perfil entero de una vez. Mismo destino y misma limpieza que la entrevista.
    ["POST", /^\/api\/perfil$/, ({ yo, body }) => {
      const u = usuario(yo)!;
      if (!Array.isArray(body.busca) || !Array.isArray(body.ofrece)) falla(400, "Faltan busca y ofrece: listas de frases.");
      const lista = (x: unknown[], campo: string) => listaTextos(x, campo).slice(0, MAX_ITEMS).map((t) => limpiar(t, u)).filter(Boolean);
      const busca = lista(body.busca, "busca"), ofrece = lista(body.ofrece, "ofrece");
      if (!busca.length) falla(400, "Cuéntanos qué buscas ahora: sin enlaces ni datos de contacto.");
      if (!ofrece.length) falla(400, "Cuéntanos en qué puedes ofrecer ayuda: sin enlaces ni datos de contacto.");
      const regla = limpiar(textoOpc(body.regla, "regla", 1000), u);
      const rol = limpiar(textoOpc(body.rol, "rol", 200), u).slice(0, 80);
      const ciudad = textoOpc(body.ciudad, "ciudad", 200).slice(0, 40);
      // Si el perfil vino de Nova, su puesto y su ciudad mandan; si no, lo que diga la persona.
      q(`UPDATE usuarios SET busca = ?, ofrece = ?, regla = ?,
           puesto = CASE WHEN nova_importado = 1 AND puesto <> '' THEN puesto WHEN ? <> '' THEN ? ELSE puesto END,
           ciudad = CASE WHEN nova_importado = 0 AND ? <> '' THEN ? ELSE ciudad END
         WHERE id = ?`)
        .run(JSON.stringify(busca), JSON.stringify(ofrece), regla || null, rol, rol, ciudad, ciudad, yo);
      buscarEnNovaTrasEntrevista(yo); // en segundo plano: 45-100 s
      precalcularPropuestas(yo, body.eleccion === true); // en segundo plano: cuando la app pida /api/propuestas, ya estarán (o casi)
      const candidatos = (q("SELECT COUNT(*) AS n FROM usuarios WHERE kit > 0").get() as Fila).n as number;
      return { usuario: verUsuario(usuario(yo)!), candidatos };
    }],

    ["GET", /^\/api\/yo$/, ({ yo }) => verUsuario(usuario(yo)!)],

    // Disponibilidad (franjas de HUECOS en huecos.ts) y/o el contacto que das a tus kith.
    ["PUT", /^\/api\/yo$/, ({ yo, body }) => {
      const hayDisp = body.disponibilidad !== undefined, hayContacto = body.contacto !== undefined;
      if (!hayDisp && !hayContacto) falla(400, "Falta disponibilidad (lista de franjas) o contacto.");
      if (hayDisp && !Array.isArray(body.disponibilidad)) falla(400, "Falta disponibilidad: lista de franjas.");
      const contacto = hayContacto ? normalizarContacto(body.contacto, contactoDe(usuario(yo))) : undefined;
      if (hayDisp) q("UPDATE usuarios SET disponibilidad = ? WHERE id = ?").run(JSON.stringify(normalizarDisponibilidad(body.disponibilidad)), yo);
      if (contacto) q("UPDATE usuarios SET contacto = ? WHERE id = ?").run(Object.keys(contacto).length ? JSON.stringify(contacto) : null, yo);
      return verUsuario(usuario(yo)!);
    }],

    // Zona para los minutos andando: la app manda su posición cuando tiene permiso y aquí se redondea a ~200 m antes de guardarla.
    ["POST", /^\/api\/yo\/ubicacion$/, ({ yo, body }) => {
      const lat = Number(body.lat), lon = Number(body.lon);
      if (typeof body.lat !== "number" || typeof body.lon !== "number" || !Number.isFinite(lat) || !Number.isFinite(lon) || Math.abs(lat) > 90 || Math.abs(lon) > 180)
        falla(400, "lat y lon tienen que ser números válidos.");
      const z = zona(lat, lon);
      q("UPDATE usuarios SET zona_lat = ?, zona_lon = ?, zona_en = ? WHERE id = ?").run(z.lat, z.lon, ahora(), yo);
      return { ok: true };
    }],
    ["DELETE", /^\/api\/yo\/ubicacion$/, ({ yo }) => {
      q("UPDATE usuarios SET zona_lat = NULL, zona_lon = NULL, zona_en = NULL WHERE id = ?").run(yo);
      return { ok: true };
    }],

    // Repaso semanal: el agente entiende si sigue valiendo, si añade algo o si lo cambia (sin Claude, un guion).
    // Si cambia, Nova busca de nuevo y las propuestas de la semana que nadie ha tocado se rehacen con lo nuevo.
    ["POST", /^\/api\/repaso$/, async ({ yo, body }) => {
      const repaso = textoOpc(body.texto, "texto", 5000);
      if (!repaso) falla(400, "Falta el texto del repaso.");
      const u = usuario(yo)!;
      const limpio = limpiar(repaso, u);
      if (!limpio) falla(400, "El repaso no tiene texto que guardar: sin enlaces ni datos de contacto.");
      const actual = json(u.busca) as string[];
      const r = await gastando(yo, (m) => m.interpretarRepaso?.(limpio, actual) ?? Promise.resolve(null));
      if (!r) falla(400, "No he entendido qué buscas ahora. Cuéntalo con algo más de detalle: a quién y para qué.");
      const busca = r!.busca.map((t) => limpiar(t, u)).filter(Boolean).slice(0, MAX_BUSCA_REPASO);
      if (r!.accion !== "sigue" && busca.length) {
        q("UPDATE usuarios SET busca = ? WHERE id = ?").run(JSON.stringify(busca), yo);
        const semana = semanaISO(ahora());
        q(`DELETE FROM propuestas WHERE (a = ? OR b = ?) AND semana = ? AND evento IS NULL AND quedada_id IS NULL
             AND resp_a IS NULL AND resp_b IS NULL`).run(yo, yo, semana);
        buscarEnNovaTrasEntrevista(yo); // en segundo plano: 45-100 s
        precalcularPropuestas(yo);
      }
      return { ...verUsuario(usuario(yo)!), repaso: { accion: busca.length ? r!.accion : "sigue" } };
    }],

    // Cerrar sesión: este token deja de valer en el servidor.
    ["POST", /^\/api\/salir$/, ({ token }) => {
      q("DELETE FROM tokens WHERE token = ?").run(token);
      return { ok: true };
    }],

    // Eliminar la cuenta (App Store 5.1.1(v)): borra a la persona y todo lo suyo. Las personas del kit no se borran.
    ["DELETE", /^\/api\/yo$/, ({ yo }) => {
      const u = usuario(yo)!;
      if (u.kit) falla(409, "Las personas de la demo no se pueden eliminar. Cierra sesión.");
      db.exec("BEGIN");
      try {
        const de = (sql: string, n: number) => q(sql).run(...Array(n).fill(yo));
        de("DELETE FROM presentaciones WHERE presenta = ? OR a_quien = ? OR presentado = ?", 3);
        de("DELETE FROM presentaciones_hechas WHERE conexion_id IN (SELECT id FROM conexiones WHERE a = ? OR b = ?)", 2);
        de("DELETE FROM gracias WHERE de = ? OR a = ?", 2);
        de("DELETE FROM bloqueos WHERE usuario = ? OR bloqueado = ?", 2);
        de("DELETE FROM conexiones WHERE a = ? OR b = ?", 2);
        de("DELETE FROM quedadas WHERE a = ? OR b = ?", 2);
        de("DELETE FROM propuestas WHERE a = ? OR b = ?", 2);
        de("DELETE FROM taps WHERE de = ? OR a = ?", 2);
        de("DELETE FROM agitados WHERE usuario = ? OR con = ?", 2);
        de("DELETE FROM checkins WHERE usuario = ?", 1);
        de("DELETE FROM registros WHERE usuario = ?", 1);
        de("DELETE FROM gasto_usuario WHERE usuario = ?", 1);
        de("DELETE FROM tokens WHERE usuario = ?", 1);
        de("DELETE FROM usuarios WHERE id = ?", 1);
        db.exec("COMMIT");
      } catch (e) { db.exec("ROLLBACK"); throw e; }
      ultimoUso.delete(yo);
      return { ok: true };
    }],

    ["GET", /^\/api\/propuestas$/, async ({ yo, query }) => {
      if (query.get("eleccion") === "1") {
        await esperarEleccion(yo);
        return vistaEleccion(yo);
      }
      if (!generando.has(yo)) generando.set(yo, asegurarSemana(yo).finally(() => generando.delete(yo)));
      await generando.get(yo);
      const semana = semanaISO(ahora());
      const filas = q("SELECT * FROM propuestas WHERE (a = ? OR b = ?) AND semana = ? AND evento IS NULL ORDER BY creada").all(yo, yo, semana) as Fila[];
      return { semana, propuestas: filas.map((p) => verPropuesta(p, yo)), nadie_encaja: filas.length === 0 };
    }],

    // Elegir 3 de las candidatas (#150). Idempotente: repetir con los mismos ids ya elegidos devuelve lo mismo.
    ["POST", /^\/api\/propuestas\/elegir$/, async ({ yo, body }) => {
      await esperarEleccion(yo);
      if (ELECCION && soloEquipo(yo)) return elegirEquipo(yo, body.ids);
      const semana = semanaISO(ahora());
      const ids = body.ids;
      const hechas = q("SELECT id FROM propuestas WHERE (a = ? OR b = ?) AND semana = ? AND evento IS NULL").all(yo, yo, semana) as Fila[];
      const elegir = POR_SEMANA - hechas.length;
      const n = Array.isArray(ids) && ids.every((x) => typeof x === "string") ? new Set(ids as string[]).size : -1;
      if (!Array.isArray(ids) || n !== ids.length || n < 0) falla(400, `Elige exactamente ${Math.max(elegir, POR_SEMANA)} sobres.`);
      const lista = ids as string[];
      // Idempotente: ya están elegidos (mismos ids, en cualquier orden).
      const yaElegidas = new Set(hechas.map((h) => h.id as string));
      if (lista.length && lista.every((x) => yaElegidas.has(x)) && lista.length === yaElegidas.size && tieneEleccion(yo)) return vistaEleccion(yo);
      const candidatas = new Map(filasEleccion(yo, "candidata").map((c) => [c.id as string, c]));
      if (lista.some((x) => !candidatas.has(x))) falla(404, "Ese sobre no es tuyo.");
      if (lista.length !== elegir) falla(400, `Elige exactamente ${elegir} sobres.`);
      if (lista.some((x) => propuestasDeLaSemana(candidatas.get(x)!.b as string) >= POR_SEMANA)) falla(409, "Esa persona ya tiene sus 3 de esta semana.");
      db.exec("BEGIN");
      try {
        for (const x of lista) q("UPDATE propuestas SET evento = NULL WHERE id = ?").run(x);
        q("UPDATE propuestas SET evento = 'descartada' WHERE a = ? AND semana = ? AND evento = 'candidata'").run(yo, semana);
        db.exec("COMMIT");
      } catch (e) { db.exec("ROLLBACK"); throw e; }
      return vistaEleccion(yo);
    }],

    // Una sola propuesta, sin llamar al motor: la app lo mira mientras espera a que la otra persona diga que sí.
    ["GET", /^\/api\/propuestas\/([^/]+)$/, ({ yo, params }) => verPropuesta(propuestaDe(params[0], yo), yo)],

    ["POST", /^\/api\/propuestas\/([^/]+)\/responder$/, ({ yo, body, params }) => {
      const p = propuestaDe(params[0], yo);
      sinEleccionPendiente(p);
      if (typeof body.acepta !== "boolean") falla(400, "Falta acepta: true o false.");
      if (p.quedada_id) return verPropuesta(p, yo);
      if (verPropuesta(p, yo).estado === "caducada") falla(409, "Esta propuesta ya ha caducado.");
      const ev = eventoReal(p.evento);
      if (body.acepta && ev?.empieza != null && ahora() >= ev.empieza) falla(409, "El evento ya ha empezado: cuando le veas, agitad a la vez para conectar.");
      responder(p, yo, body.acepta);
      return verPropuesta(propuestaDe(p.id, yo), yo);
    }],

    // Deshacer "Pasar": la propuesta vuelve a pendiente (solo la tuya, de esta semana y sin quedada).
    ["POST", /^\/api\/propuestas\/([^/]+)\/deshacer$/, ({ yo, params }) => {
      const p = propuestaDe(params[0], yo);
      sinEleccionPendiente(p);
      const v = verPropuesta(p, yo);
      // "pasada" gana a "caducada" en verPropuesta: la semana se mira aparte para no revivir una de otra semana.
      if (p.semana !== semanaISO(ahora()) || v.estado === "caducada") falla(409, "Esta propuesta ya ha caducado.");
      if (v.estado !== "pasada") falla(409, "Solo se puede deshacer un «Pasar».");
      q(`UPDATE propuestas SET ${p.a === yo ? "resp_a" : "resp_b"} = NULL WHERE id = ?`).run(p.id);
      return verPropuesta(propuestaDe(p.id, yo), yo);
    }],

    // v1.5 "Así te ha encontrado Nova": embudo, criterios de Nova, desglose y Con/Sin Nova de esta propuesta.
    // Todo pasa por el filtro de anonimato; de las personas alternativas solo sale su ficha (rol, nivel, ciudad, sector).
    ["GET", /^\/api\/propuestas\/([^/]+)\/traza$/, async ({ yo, params }) => {
      const p = propuestaDe(params[0], yo);
      const otro = otroDe(p, yo);
      try {
        // Import dinámico: sin las dependencias del motor el servidor sigue arrancando (motor stub).
        const { trazar } = await import("../agents/traza.ts");
        const t = await trazar(yo, otro, []);
        if (!t) return { disponible: false };
        const prohibidos = prohibidosDe(otro, yo);
        const ok = (x: string) => problemas(x, prohibidos).length === 0;
        const criterios = {
          roles: t.criterios.roles.filter(ok), sectores: t.criterios.sectores.filter(ok),
          seniority: t.criterios.seniority.filter(ok), ubicaciones: t.criterios.ubicaciones.filter(ok),
        };
        const sinNova = t.contrafactual.top_sin_nova.filter((id) => id !== yo && id !== otro).map((id) => {
          const f = ficha(id, yo);
          return { rol: f.rol, nivel: f.nivel, ciudad: f.ciudad, sector: f.sector };
        });
        const r3 = (x: number) => Math.round(x * 1000) / 1000;
        return {
          disponible: true, criterios, fuente_criterios: t.fuente_criterios, embudo: t.embudo,
          nova: { e: t.nova.e, motivos: t.nova.motivos.filter(ok), peso: t.nova.peso },
          desglose: { sin_nova: t.desglose.sin_nova, final: t.desglose.final, aporte_nova: r3(t.desglose.final - t.desglose.sin_nova) },
          contrafactual: { rango_con_nova: t.contrafactual.rango_con_nova, rango_sin_nova: t.contrafactual.rango_sin_nova, sin_nova: sinNova },
        };
      } catch (e) {
        console.warn(`[traza] ${params[0]}: ${(e as Error).message}`);
        return { disponible: false };
      }
    }],

    ["GET", /^\/api\/quedadas$/, ({ yo }) =>
      (q("SELECT * FROM quedadas WHERE a = ? OR b = ? ORDER BY creada DESC").all(yo, yo) as Fila[]).map((x) => verQuedada(x, yo))],

    ["GET", /^\/api\/quedadas\/([^/]+)$/, ({ yo, params }) => verQuedada(quedadaDe(params[0], yo), yo)],

    ["GET", /^\/api\/quedadas\/([^/]+)\/charla$/, async ({ yo, params }) => {
      const x = quedadaDe(params[0], yo);
      if (x.estado === "cancelada") falla(409, "Esta quedada está cancelada.");
      return charlaDe(x, yo);
    }],

    ["POST", /^\/api\/quedadas\/([^/]+)\/proponer$/, ({ yo, body, params }) => {
      const x = quedadaDe(params[0], yo);
      // Solo mientras se decide (eligiendo o propuesta) o si ya pasó sin veros ("Volver a quedar").
      // Confirmada ya no se cambia: si no puedes ir, se cancela.
      // La confirmada pasa este primer filtro para que proponer lo mismo siga siendo idempotente; el 409 va más abajo.
      if (!["eligiendo", "propuesta", "confirmada"].includes(x.estado) && !pasada(x)) {
        falla(409, x.estado === "llegado" ? "Ya habéis llegado: ahora toca encontraros." : "Esta quedada ya está cerrada.");
      }
      if (typeof body.local_id !== "string" || typeof body.hora !== "string" || !Number.isFinite(Date.parse(body.hora))) falla(400, "Necesito local_id válido y hora en ISO 8601.");
      // Solo los sitios que Kith sugiere para este par (GET /api/locales?quedada=) y una hora dentro de las franjas.
      const l = sugeridos(x.a, x.b).find((s) => s.id === body.local_id);
      if (!l) falla(400, "Ese sitio no está entre los que Kith sugiere para vosotros.");
      if (!horaValida(body.hora, ahora())) falla(400, "Elige una hora de las próximas semanas, entre 9-12, 13-16 o 17-20 (hora de Madrid).");
      const iso = new Date(Date.parse(body.hora)).toISOString();
      const otro = otroDe(x, yo);
      // Proponer exactamente lo que ya hay no borra el "sí" de nadie: sobre una confirmada no cambia nada
      // y sobre la propuesta del otro (p. ej. los dos eligen lo mismo a la vez) es decir que sí.
      if (l!.id === x.local && iso === x.hora) {
        if (x.estado === "confirmada") return verQuedada(x, yo);
        if (x.estado === "propuesta" && x.propuesta_por === otro) {
          q("UPDATE quedadas SET estado = 'confirmada' WHERE id = ?").run(x.id);
          return verQuedada(quedadaDe(x.id, yo), yo);
        }
      }
      if (x.estado === "confirmada" && !pasada(x)) falla(409, "Ya está confirmado. Si no puedes ir, cancela el café.");
      // Quien ya dijo que sí (proponiendo, o aceptando la de Kith) no cambia nada hasta que el otro cambie o cancele.
      const yaAcepte = x.propuesta_por === yo || (x.propuesta_por === "kith" && x[`acepta_${x.a === yo ? "a" : "b"}`] === 1);
      if (x.estado === "propuesta" && !pasada(x) && yaAcepte) falla(409, "Ya dijiste que sí a esto. Si la otra persona cambia algo o cancela, te avisamos.");
      q(`UPDATE quedadas SET local = ?, hora = ?, propuesta_por = ?, estado = 'propuesta', acepta_a = 0, acepta_b = 0,
           llegado_a = 0, llegado_b = 0, ni_a = NULL, ni_b = NULL WHERE id = ?`).run(l!.id, iso, yo, x.id);
      if (esAuto(otro)) programar(() => autoConfirma(x.id, yo));
      return verQuedada(quedadaDe(x.id, yo), yo);
    }],

    ["POST", /^\/api\/quedadas\/([^/]+)\/confirmar$/, ({ yo, params }) => {
      const x = quedadaDe(params[0], yo);
      if (x.estado === "confirmada") return verQuedada(x, yo);
      if (x.estado !== "propuesta") falla(409, "Aún no hay sitio y hora que confirmar.");
      // Una propuesta aceptada tarde, con la hora ya pasada: Kith busca otra y la tenéis que aceptar los dos.
      if (typeof x.hora === "string" && Date.parse(x.hora) < ahora()) {
        kithPropone(x.id);
        const otro = otroDe(x, yo);
        if (esAuto(otro)) programar(() => kitPropone(x.id, otro));
        falla(409, "Esa hora ya ha pasado. Kith os propone otra.");
      }
      if (x.propuesta_por === "kith") {
        aceptarKith(x.id, yo);
        return verQuedada(quedadaDe(x.id, yo), yo);
      }
      if (x.propuesta_por === yo) falla(409, "La tiene que confirmar la otra persona.");
      q("UPDATE quedadas SET estado = 'confirmada' WHERE id = ?").run(x.id);
      return verQuedada(quedadaDe(x.id, yo), yo);
    }],

    ["POST", /^\/api\/quedadas\/([^/]+)\/llegado$/, ({ yo, body, params }) => {
      const x = quedadaDe(params[0], yo);
      // Tras el tap la app aún puede subir un token nuevo: no es un error, la quedada ya terminó.
      if (x.estado === "conectados") return verQuedada(x, yo);
      if (x.estado === "cancelada") falla(409, "Este café se ha cancelado.");
      if (!["confirmada", "llegado"].includes(x.estado)) falla(409, "La quedada no está confirmada.");
      if (!enHora(x)) falla(409, "Aún no es la hora de vuestro café: podrás marcar que has llegado desde media hora antes.");
      if (body.ni_token != null && (typeof body.ni_token !== "string" || body.ni_token.length > 4000)) falla(400, "ni_token tiene que ser texto de menos de 4000 caracteres.");
      const lado = x.a === yo ? "a" : "b";
      q(`UPDATE quedadas SET llegado_${lado} = 1, ni_${lado} = COALESCE(?, ni_${lado}), estado = 'llegado' WHERE id = ?`).run(body.ni_token ?? null, x.id);
      const otro = otroDe(x, yo), ladoOtro = lado === "a" ? "b" : "a";
      if (kitSeMueveSolo() && esAuto(otro) && !x[`llegado_${ladoOtro}`]) programar(() => autoLlega(x.id, ladoOtro));
      return verQuedada(quedadaDe(x.id, yo), yo);
    }],

    // Cancelar libera a los dos y no revela quién: los dos ven "cancelada", sin llegadas ni tokens.
    ["POST", /^\/api\/quedadas\/([^/]+)\/cancelar$/, ({ yo, params }) => {
      const x = quedadaDe(params[0], yo);
      if (x.estado === "conectados") falla(409, "Esta quedada ya terminó: os habéis conectado.");
      if (x.estado !== "cancelada") {
        q("UPDATE quedadas SET estado = 'cancelada', llegado_a = 0, llegado_b = 0, ni_a = NULL, ni_b = NULL, acepta_a = 0, acepta_b = 0 WHERE id = ?").run(x.id);
      }
      return verQuedada(quedadaDe(x.id, yo), yo);
    }],

    ["POST", /^\/api\/tap$/, ({ yo, body }) => {
      if (typeof body.con !== "string") falla(400, "Falta con: id del otro o de la quedada.");
      return tap(yo, body.con);
    }],

    // ¿Puede hacer tap ahora con alguien? Con una quedada confirmada o estando dentro del evento de hoy.
    ["GET", /^\/api\/tap\/puedo$/, ({ yo }) => {
      const quedada = !!q(`SELECT 1 FROM quedadas WHERE (a = ? OR b = ?) AND estado IN ('confirmada', 'llegado') LIMIT 1`).get(yo, yo);
      const evento = !!q(`SELECT 1 FROM eventos e JOIN checkins c ON c.evento = e.id AND c.usuario = ? WHERE e.actual = 1`).get(yo);
      return { puede: quedada || evento, motivo: evento ? "evento" : quedada ? "quedada" : null };
    }],

    ["GET", /^\/api\/grafo$/, ({ yo }) => grafo.ver(yo)],

    ["GET", /^\/api\/red$/, ({ yo }) =>
      (q("SELECT * FROM conexiones WHERE a = ? OR b = ? ORDER BY cuando DESC").all(yo, yo) as Fila[]).map((c) => verConexion(c, yo))],

    ["POST", /^\/api\/conexiones\/([^/]+)\/valoracion$/, ({ yo, body, params }) => {
      const c = q("SELECT * FROM conexiones WHERE id = ?").get(params[0]) as Fila | undefined;
      if (!c || (c.a !== yo && c.b !== yo)) falla(404, "No encuentro esa conexión.");
      if (typeof body.servido !== "boolean") falla(400, "Falta servido: true o false.");
      const col = `servido_${c!.a === yo ? "a" : "b"}`;
      const antes = c![col];
      q(`UPDATE conexiones SET ${col} = ? WHERE id = ?`).run(body.servido ? 1 : 0, c!.id);
      // Solo la primera valoración llega al motor: repetirla o cambiarla no suma otra señal a los pesos.
      if (antes === null || antes === undefined) motor.registrarSenal({ de: yo, a: otroDe(c!, yo), tipo: body.servido ? "servido" : "no_servido" });
      return verConexion(q("SELECT * FROM conexiones WHERE id = ?").get(c!.id) as Fila, yo);
    }],

    ["GET", /^\/api\/eventos\/actual$/, ({ yo }) => {
      const e = q("SELECT * FROM eventos WHERE actual = 1 LIMIT 1").get() as Fila | undefined;
      return e ? vistaEvento(e, yo) : null;
    }],

    // Eventos de tus comunidades: en curso primero, luego próximos por fecha; los terminados hace más de un día no salen.
    ["GET", /^\/api\/eventos$/, ({ yo }) => {
      const mias = comunidadesDe(db, yo);
      const lista = (q("SELECT * FROM eventos").all() as Fila[])
        .filter((e) => !e.comunidad || mias.includes(e.comunidad))
        .map((e) => ({ e, estado: estadoEvento(e) }))
        .filter(({ e, estado }) => estado !== "terminado" || ahora() - e.termina <= DIA_MS);
      const orden = (x: { e: Fila; estado: string }) => (x.estado === "en_curso" ? 0 : x.estado === "proximo" ? 1 : 2);
      lista.sort((x, y) => orden(x) - orden(y) || (x.e.empieza ?? 0) - (y.e.empieza ?? 0));
      return { eventos: lista.map(({ e }) => vistaEvento(e, yo)) };
    }],

    ["GET", /^\/api\/eventos\/([^/]+)\/posibles$/, ({ yo, params }) => verPosibles(yo, eventoOFalla(params[0]))],

    ["POST", /^\/api\/eventos\/([^/]+)\/checkin$/, ({ yo, body, params }) => {
      const ev = eventoOFalla(params[0]);
      asegurarCheckin(yo, ev, body);
      return { ok: true, asistentes: asistentesDe(ev.id, yo) };
    }],

    ["GET", /^\/api\/eventos\/([^/]+)\/sala$/, ({ yo, params }) => verSala(yo, eventoOFalla(params[0]))],

    ["POST", /^\/api\/eventos\/([^/]+)\/agitar$/, ({ yo, body, params }) => agitar(yo, params[0], String(body.en ?? ""), body)],
    // Agitar en cualquier sitio: empareja con quien agita a la vez y cerca (±5 s, ≤ 200 m). Necesita la ubicación.
    ["POST", /^\/api\/agitar$/, ({ yo, body }) => agitar(yo, undefined, String(body.en ?? ""), body)],

    ...presentaciones.rutas,
    ...gracias.rutas,

    ["GET", /^\/api\/locales$/, ({ yo, query }) => {
      const qid = query.get("quedada");
      if (qid) return sugeridos(yo, otroDe(quedadaDe(qid, yo), yo));
      return ordenarLocales(puntoDe(yo), null, filasLocales());
    }],
  ];

  async function leerCuerpo(req: http.IncomingMessage): Promise<Fila> {
    const trozos: Buffer[] = [];
    let total = 0;
    for await (const t of req) {
      total += (t as Buffer).length;
      if (total > MAX_CUERPO) falla(413, "El cuerpo es demasiado grande.");
      trozos.push(t as Buffer);
    }
    const texto = Buffer.concat(trozos).toString("utf8").trim();
    if (!texto) return {};
    let v: unknown;
    try { v = JSON.parse(texto); } catch { return falla(400, "El cuerpo no es JSON válido."); }
    if (!v || typeof v !== "object" || Array.isArray(v)) falla(400, "El cuerpo tiene que ser un objeto JSON.");
    return v as Fila;
  }

  // ---------- Límites de ritmo ----------
  // Mensaje en voz de Kith: tutea, dice qué pasa y cuándo puede volver; sin pedir perdón.
  function pasa(v: Veredicto, que: string) {
    if (v.ok) return;
    const s = Math.max(1, Math.ceil(v.esperaMs / 1000));
    throw new ErrorHttp(429, `Has llegado al máximo de ${que} por ahora. Puedes volver a intentarlo en ${textoEspera(v.esperaMs)}.`, s);
  }
  // Tope por ruta y usuario; los de IP (altas, demo) se miran antes de leer el cuerpo.
  // GET /api/propuestas solo cuenta si va a llamar al motor (semana sin llenar): con la semana llena es una lectura de la base.
  function limitarRuta(metodo: string, ruta: string, yo: string, body: Fila) {
    if (!limites) return;
    const c = limites.cfg;
    if (metodo === "POST" && ruta === "/api/perfil") pasa(limites.hora(`perfil:${yo}`, c.perfilHora), "cambios de perfil");
    else if (metodo === "POST" && ruta === "/api/entrevista/turno") {
      pasa(limites.hora(`turnos:${yo}`, c.turnosHora), "turnos de entrevista");
      if (!Array.isArray(body.historial) || body.historial.length === 0) pasa(limites.hora(`entrevista:${yo}`, c.entrevistaHora), "entrevistas");
    } else if (metodo === "GET" && ((ruta === "/api/propuestas" && propuestasDeLaSemana(yo) < POR_SEMANA && !tieneEleccion(yo) && !soloEquipo(yo)) || /^\/api\/eventos\/[^/]+\/sala$/.test(ruta))) pasa(limites.hora(`propuestas:${yo}`, c.propuestasHora), "peticiones de propuestas");
    else if (metodo === "POST" && (/^\/api\/eventos\/[^/]+\/agitar$/.test(ruta) || ruta === "/api/agitar")) pasa(limites.hora(`agitar:${yo}`, c.agitarHora), "agitados");
    else if (metodo === "POST" && ruta === "/api/demo/pareja") pasa(limites.hora(`pareja:${yo}`, c.parejaHora), "emparejamientos de prueba");
  }

  const server = http.createServer(async (req, res) => {
    const enviar = (codigo: number, datos: unknown, extra: Record<string, string> = {}) => {
      res.writeHead(codigo, { "content-type": "application/json; charset=utf-8", "access-control-allow-origin": "*", ...extra });
      res.end(JSON.stringify(datos));
    };
    try {
      if (req.method === "OPTIONS") {
        res.writeHead(204, { "access-control-allow-origin": "*", "access-control-allow-headers": "authorization, content-type", "access-control-allow-methods": "GET, POST, PUT, DELETE" });
        return res.end();
      }
      let url: URL;
      try { url = new URL(req.url ?? "/", "http://kith"); } catch { return falla(400, "La dirección no es válida."); }
      const ip = ipDe(req.socket.remoteAddress ?? "", req.headers);
      if (limites) pasa(limites.minuto(`ip:${ip}`, limites.cfg.ipMin), "peticiones");
      let encontrada = false;
      for (const [metodo, patron, fn, publica] of rutas) {
        const m = url.pathname.match(patron);
        if (!m) continue;
        encontrada = true;
        if (metodo !== req.method) continue;
        if (limites) {
          if (metodo === "POST" && url.pathname === "/api/alta") {
            // En demo todo el público comparte la wifi del evento (una IP): solo cuenta el tope global.
            if (!cfg.demo) pasa(limites.hora(`altas:${ip}`, limites.cfg.altasIpHora), "altas desde esta conexión");
            pasa(limites.hora("altas:global", limites.cfg.altasGlobalHora), "altas en Kith");
          } else if (metodo === "POST" && url.pathname === "/api/demo/entrar") pasa(limites.hora(`demo:${ip}`, limites.cfg.demoIpHora), "entradas de demo desde esta conexión");
        }
        let yo = "", token = "";
        if (!publica) {
          // Solo "Authorization: Bearer <token>": un token pelado o con otro esquema no vale.
          token = (req.headers.authorization ?? "").match(/^Bearer +(\S+)$/i)?.[1] ?? "";
          const fila = token ? (q("SELECT usuario FROM tokens WHERE token = ?").get(token) as Fila | undefined) : undefined;
          if (!fila) return enviar(401, { error: "Sesión no válida. Vuelve a entrar." });
          yo = fila.usuario;
          ultimoUso.set(yo, ahora());
          if (limites) pasa(limites.minuto(`usuario:${yo}`, limites.cfg.usuarioMin), "peticiones");
        }
        let params: string[];
        try { params = m.slice(1).map(decodeURIComponent); } catch { return falla(400, "La dirección no es válida."); }
        const body = req.method === "POST" || req.method === "PUT" || req.method === "DELETE" ? await leerCuerpo(req) : {};
        if (!publica) limitarRuta(metodo, url.pathname, yo, body);
        return enviar(200, await fn({ yo, token, body, params, query: url.searchParams }));
      }
      enviar(encontrada ? 405 : 404, { error: encontrada ? "Método no permitido." : "Ruta no encontrada." });
    } catch (e) {
      if (e instanceof ErrorHttp) return enviar(e.codigo, { error: e.message, ...(e.reintentarS ? { reintentar_en_s: e.reintentarS } : {}) }, e.reintentarS ? { "retry-after": String(e.reintentarS) } : {});
      console.error(e);
      enviar(500, { error: "Algo ha fallado en el servidor." });
    }
  });

  async function cerrar() {
    for (const t of timers) clearTimeout(t);
    timers.clear();
    const cerrado = new Promise<void>((r) => server.close(() => r()));
    server.closeAllConnections();
    await cerrado;
    db.close();
  }

  // Los temporizadores del kit viven en memoria: tras un reinicio se reprograma lo que las personas del kit tenían pendiente.
  function reconciliar() {
    for (const p of q("SELECT * FROM propuestas WHERE quedada_id IS NULL AND (resp_a = 1 OR resp_b = 1)").all() as Fila[]) {
      if (p.resp_a === 1 && p.resp_b === null && esAuto(p.b)) programar(() => autoAcepta(p.id, p.b, "resp_a"));
      if (p.resp_b === 1 && p.resp_a === null && esAuto(p.a)) programar(() => autoAcepta(p.id, p.a, "resp_b"));
    }
    for (const x of q("SELECT * FROM quedadas WHERE estado IN ('eligiendo', 'propuesta', 'llegado')").all() as Fila[]) {
      const auto = [x.a, x.b].find(esAuto);
      if (!auto) continue;
      const humano = otroDe(x, auto), ladoAuto = x.a === auto ? "a" : "b";
      if (x.estado === "eligiendo" || (x.estado === "propuesta" && x.propuesta_por === "kith")) programar(() => kitPropone(x.id, auto));
      else if (x.estado === "propuesta" && x.propuesta_por === humano) programar(() => autoConfirma(x.id, humano));
      else if (kitSeMueveSolo() && x.estado === "llegado" && !x[`llegado_${ladoAuto}`] && x[`llegado_${ladoAuto === "a" ? "b" : "a"}`]) programar(() => autoLlega(x.id, ladoAuto));
    }
  }
  reconciliar();

  return { server, db, motor, cfg, cerrar, rutas: rutas.map(([metodo, patron]) => ({ metodo, patron: patron.source })) };
}
