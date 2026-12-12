// Servidor HTTP de Kith: contrato v1.2 de shared/api.md.
import http from "node:http";
import { randomBytes, randomUUID } from "node:crypto";
import { abrirDB, type DB } from "./db.ts";
import { dataset, type Persona } from "./kit.ts";
import { crearMotor, type Motor, type MotorConEstado, type PropuestaMotor } from "./motor.ts";
import { aportes, aPorcentaje, encajeEstimado, etiquetarTexto, etiquetasEnCache, type Etiquetado } from "./aportes.ts";
import { aLocal, km, LOCAL_EVENTO, NOVA_HOUSE, ordenarLocales, ubicacionDe, type LocalFila } from "./locales.ts";
import { COMUNIDAD_POR_DEFECTO, comunidadEnComun, comunidadPrincipal, comunidadesDe, compartenComunidad, esComunidad, nombreComunidad } from "./comunidades.ts";
import { EVENTO_PRESENTACION, montarPresentaciones, sembrarRedDemo } from "./presentaciones.ts";
import { CAMPOS_PRIVADOS, depurar, esAnonimo, identificables, limpiarTextoLibre, nivelVisible, problemas, rolVisible } from "../agents/anonimato.ts";
import { disponibilidadPorDefecto, horaParaQuedada, horaValida, normalizarDisponibilidad } from "./huecos.ts";
import { configLimites, crearLimites, ipDe, textoEspera, type ConfigLimites, type Veredicto } from "./limites.ts";
import { crearPresupuesto, lectorGastoAgentes, TOPE_USUARIO_USD } from "./gasto.ts";
import { AUDIENCIAS_POR_DEFECTO, clavesDeApple, ErrorApple, verificarIdentityToken, type ObtenerClaves } from "./apple.ts";

export type Opciones = {
  db?: string;               // ruta del SQLite (":memory:" en los tests)
  demo?: boolean;            // DEMO=1: sin red, todo con el stub
  retrasoKitMs?: number;     // cuánto tardan en contestar las personas del kit
  ventanaTapMs?: number;     // los dos taps deben llegar en menos de esto
  ventanaAgitarMs?: number;  // dos agitados emparejan si están a ± esto
  esperaAgitarMs?: number;   // cuánto espera un agitado a que llegue otro
  kitAgita?: boolean;        // si nadie más agita, empareja con alguien del kit (por defecto solo en demo)
  esperaPropuestaMs?: number; // cuánto espera un agitado emparejado a que exista la propuesta
  motorTimeoutMs?: number;
  aceptaCarlaMs?: number;    // cuánto tarda Carla (persona del kit) en aceptar una presentación (3 s)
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
type Ctx = { yo: string; body: Fila; params: string[]; query: URLSearchParams };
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
function listaTextos(v: unknown, campo: string, max = 400): string[] {
  if (!Array.isArray(v)) return falla(400, `${campo} tiene que ser una lista de frases.`);
  return v.slice(0, 20).map((t) => (typeof t === "string" ? t.slice(0, max) : falla(400, `${campo} tiene que ser una lista de frases.`)));
}

export const VERSION = "1.4";
const POR_SEMANA = 3;
const RADIO_EVENTO_M = 250;
const MAX_CUERPO = 64 * 1024;
const MAX_ITEMS = 6; // frases de busca/ofrece que se guardan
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
const json = (s: string | null | undefined, def: any = []) => { try { return s ? JSON.parse(s) : def; } catch { return def; } };

export async function crearApp(o: Opciones = {}) {
  const ahora = o.ahora ?? (() => Date.now());
  const cfg = {
    demo: o.demo ?? process.env.DEMO === "1",
    retrasoKit: o.retrasoKitMs ?? Number(process.env.KIT_RETRASO_MS ?? 1500), // corto: en la demo no hay pantallas muertas
    ventanaTap: o.ventanaTapMs ?? 30000,
    ventanaAgitar: o.ventanaAgitarMs ?? 3000,
    esperaAgitar: o.esperaAgitarMs ?? 6000,
    esperaPropuesta: o.esperaPropuestaMs ?? 6000,
    aceptaCarla: o.aceptaCarlaMs ?? Number(process.env.CARLA_ACEPTA_MS ?? 3000),
    atajosDemo: (o.demo ?? process.env.DEMO === "1") || process.env.ATAJOS_DEMO === "1",
    kitAgita: false,
  };
  // Con dos iPhone reales, agitar solo empareja a quien agita: el kit entra solo en demo o con KIT_AGITA=1.
  cfg.kitAgita = o.kitAgita ?? (process.env.KIT_AGITA === "1" || (cfg.demo && process.env.KIT_AGITA !== "0"));
  const db: DB = abrirDB(o.db ?? ":memory:");
  const q = (sql: string) => db.prepare(sql);
  // Con ATAJOS_DEMO=1 (servidor real con los atajos para ensayar) también: así Ana y Bruno traen su café de ayer.
  if (cfg.atajosDemo) sembrarRedDemo(db, ahora);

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
    for (const p of perfiles) ins.run(p.id, p.nombre, p.puesto, p.empresa, p.ciudad, p.sector, p.nivel, JSON.stringify(p.busca), JSON.stringify(p.ofrece));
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
  // Controlada = alguien usó su token hace poco (un login de hace una hora no la deja muda).
  // Último uso por usuario, en memoria: al reiniciar vale la fecha de creación del token.
  const ultimoUso = new Map<string, number>();
  const controlado = (id: string) =>
    (ultimoUso.get(id) ?? 0) > ahora() - ACTIVO_MS || !!q("SELECT 1 FROM tokens WHERE usuario = ? AND creado > ? LIMIT 1").get(id, ahora() - ACTIVO_MS);
  // Persona del kit que nadie maneja desde un móvil: contesta sola.
  const esAuto = (id: string) => !!usuario(id)?.kit && !controlado(id);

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
    const actuales = () => q("SELECT * FROM propuestas WHERE (a = ? OR b = ?) AND semana = ? AND evento IS NULL").all(yo, yo, semana) as Fila[];
    if (actuales().some((p) => esNovaId(otroDe(p, yo)))) return;
    const lista = (await gastando(yo, (m) => m.proponerPara(yo))).map((pm) => desde(pm, yo)).filter((pm) => pm.a === yo && esNovaId(pm.b));
    const pm = lista[0];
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
      // Cuenta entrada con "Entrar con la demo" (persona del kit): la app solo enseña los sellos de verificación en ese modo.
      // Demo: persona del kit o cuenta creada con "Entrar con la demo" (apple_user "demo-…").
      ...(u.kit || String(u.apple_user ?? "").startsWith("demo-") ? { demo: true } : {}),
    };
  }
  // Qué no puede verse de una persona antes del tap: su nombre, su empresa y las del historial (kit) o las del perfil (real).
  const kitPorId = new Map(dataset.personas.map((p) => [p.id, p]));
  const prohibidosDe = (...ids: string[]) =>
    identificables(...ids.flatMap((id) => { const k = kitPorId.get(id); const u = usuario(id); return k ? [k] : u ? [personaDeUsuario(u)] : []; }));
  // Solo sale lo que pasa el filtro; si no, vacío (la ciudad o el sector de un usuario real son texto libre de Nova).
  const seguro = (t: string, prohibidos: string[]) => (t && esAnonimo(t, prohibidos) ? t : "");
  function ficha(otroId: string, yo: string) {
    const u = usuario(otroId) ?? {};
    const prohibidos = prohibidosDe(otroId, yo);
    const sector = seguro(u.sector || "", prohibidos);
    return {
      rol: rolVisible(u.puesto || "", prohibidos, sector), nivel: nivelVisible(u.nivel || ""), ciudad: seguro(u.ciudad || "", prohibidos), sector,
      distancia_km: Math.round(km(ubicacionDe(yo), ubicacionDe(otroId)) * 10) / 10,
      ...(comunidadEnComun(db, yo, otroId) ? { comunidad: comunidadEnComun(db, yo, otroId) } : {}),
    };
  }
  function revelada(id: string) {
    const u = usuario(id) ?? {};
    return { id, nombre: u.nombre, ...(u.foto_url ? { foto_url: u.foto_url } : {}), puesto: u.puesto, empresa: u.empresa, ciudad: u.ciudad };
  }
  const otroDe = (fila: Fila, yo: string) => (fila.a === yo ? fila.b : fila.a);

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
    const estado = p.quedada_id ? "match" : mia === 0 ? "pasada" : p.semana !== semanaISO(ahora()) ? "caducada" : mia === 1 ? "aceptada" : "pendiente";
    return {
      id: p.id, otro: fichaOtro,
      porque_para_ti: textoVisible(soyA ? p.porque_a : p.porque_b, prohibidos, `Esta persona puede aportarte: ${tags.te_aporta.join(", ")}. Su perfil: ${perfilLc(fichaOtro.rol)}.`),
      porque_para_el_otro: textoVisible(soyA ? p.porque_b : p.porque_a, prohibidos, `Puedes aportarle: ${tags.le_aportas.join(", ")}.`),
      pregunta: preguntaVisible(p.pregunta, prohibidos), citas: citasVisibles(p.citas, prohibidos, otro, !!p.verificada), origen: origenDe(otro), estado, ...(p.quedada_id ? { quedada_id: p.quedada_id } : {}), semana: p.semana,
      comunidad: comunidadEnComun(db, yo, otro) ?? "",
      encaje_para_ti: paraTi, encaje_para_el_otro: paraOtro,
      ...tags,
    };
  }

  const filasLocales = () => (q("SELECT * FROM locales").all() as Fila[]).map((l): LocalFila => ({ ...l, patrocinado: !!l.patrocinado } as LocalFila));
  const localPorId = (id: string | null) => (id === LOCAL_EVENTO.id ? LOCAL_EVENTO : filasLocales().find((l) => l.id === id));
  const sugeridos = (yo: string, otro: string) => ordenarLocales(ubicacionDe(yo), ubicacionDe(otro), filasLocales());

  // Café directo de una presentación: la otra persona ya se ve, y no cuenta en las 3 semanales.
  const esDirecta = (x: Fila) => (q("SELECT evento FROM propuestas WHERE id = ?").get(x.propuesta_id) as Fila | undefined)?.evento === EVENTO_PRESENTACION;

  function verQuedada(x: Fila, yo: string) {
    const soyA = x.a === yo, otro = otroDe(x, yo);
    const yoLlego = !!(soyA ? x.llegado_a : x.llegado_b), otroLlego = !!(soyA ? x.llegado_b : x.llegado_a);
    const niOtro = soyA ? x.ni_b : x.ni_a;
    const l = localPorId(x.local);
    const prop = q("SELECT pregunta FROM propuestas WHERE id = ?").get(x.propuesta_id) as Fila | undefined;
    return {
      id: x.id, propuesta_id: x.propuesta_id, otro: esDirecta(x) ? { ...ficha(otro, yo), rol: "" } : ficha(otro, yo), // el puesto no se ve antes del café
      locales: sugeridos(yo, otro),
      ...(l ? { local: aLocal(l, ubicacionDe(yo), ubicacionDe(otro)) } : {}),
      ...(x.hora ? { hora: x.hora } : {}),
      ...(x.propuesta_por ? { propuesta_por_mi: x.propuesta_por === yo, propuesta_por: x.propuesta_por === "kith" ? "kith" : x.propuesta_por === yo ? "yo" : "otro" } : {}),
      ...(x.propuesta_por === "kith" ? { yo_acepto: !!(soyA ? x.acepta_a : x.acepta_b), otro_acepto: !!(soyA ? x.acepta_b : x.acepta_a) } : {}),
      estado: x.estado, yo_llegado: yoLlego, otro_llegado: otroLlego,
      ...(yoLlego && otroLlego && niOtro ? { otro_ni_token: niOtro } : {}),
      a_ciegas: !esDirecta(x),
      pregunta: prop?.pregunta ? preguntaVisible(prop.pregunta, prohibidosDe(otro, yo)) : "",
    };
  }
  function verConexion(c: Fila, yo: string) {
    const mio = c.a === yo ? c.servido_a : c.servido_b;
    const comunidad = comunidadEnComun(db, yo, otroDe(c, yo));
    return {
      ...(comunidad ? { comunidad } : {}),
      id: c.id, otra: revelada(otroDe(c, yo)), donde: c.donde, cuando: c.cuando,
      ...(c.pregunta ? { pregunta: c.pregunta } : {}), ...(mio === null || mio === undefined ? {} : { servido: !!mio }), origen: c.origen,
    };
  }

  const propuestaDe = (id: string, yo: string) => {
    const p = q("SELECT * FROM propuestas WHERE id = ?").get(id) as Fila | undefined;
    if (!p || (p.a !== yo && p.b !== yo)) falla(404, "No encuentro esa propuesta.");
    return p!;
  };
  const quedadaDe = (id: string, yo: string) => {
    const x = q("SELECT * FROM quedadas WHERE id = ?").get(id) as Fila | undefined;
    if (!x || (x.a !== yo && x.b !== yo)) falla(404, "No encuentro esa quedada.");
    return x!;
  };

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

  const generando = new Map<string, Promise<void>>();
  // Empieza a calcular las propuestas sin esperar a que se pidan. GET /api/propuestas se engancha a este mismo cálculo.
  function precalcularPropuestas(yo: string) {
    if (generando.has(yo)) return;
    const tarea = asegurarSemana(yo).finally(() => generando.delete(yo));
    generando.set(yo, tarea);
    tarea.catch((e) => console.warn(`[propuestas] no se pudieron precalcular para ${yo}: ${(e as Error).message}`)); // si falla, GET lo reintenta
  }
  // Demo con dos iPhone (solo con atajos): quien se da de alta con el mismo número al final del nombre
  // («Ángel Martín 1», «Álvaro Carpintero 1») recibe al otro como primera carta de la tirada, con el porqué del motor.
  // Desde ahí todo es el flujo real: aceptar los dos, quedada, juntar los iPhone o agitar.
  const parejasEnCurso = new Set<string>();
  const numeroDemo = (nombre: unknown) => String(nombre ?? "").trim().match(/\s(\d{1,3})$/)?.[1];
  async function parejaDemo(yo: string) {
    if (!cfg.atajosDemo) return;
    const u = usuario(yo);
    const n = u && !u.kit ? numeroDemo(u.nombre) : undefined;
    if (!n) return;
    const semana = semanaISO(ahora());
    const otros = (q("SELECT id, nombre FROM usuarios WHERE kit = 0 AND id != ?").all(yo) as Fila[]).filter((f) => numeroDemo(f.nombre) === n);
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

  async function asegurarSemana(yo: string) {
    await parejaDemo(yo);
    const semana = semanaISO(ahora());
    const actuales = q("SELECT * FROM propuestas WHERE (a = ? OR b = ?) AND semana = ? AND evento IS NULL").all(yo, yo, semana) as Fila[];
    if (actuales.length >= POR_SEMANA) return;
    const ya = new Set(actuales.map((p) => otroDe(p, yo)));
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
    if (f.resp_a === 1 && f.resp_b === 1) crearQuedada(f);
    else if (acepta && esAuto(otro) && (p.a === otro ? f.resp_a : f.resp_b) === null) programar(() => autoAcepta(p.id, otro, col));
  }
  // Lo que hace una persona del kit tras un tiempo; también se reprograma al arrancar (reconciliar).
  function autoAcepta(propuestaId: string, auto: string, colHumano: string) {
    const g = q("SELECT * FROM propuestas WHERE id = ?").get(propuestaId) as Fila;
    if (g && g[colHumano] === 1 && g.semana === semanaISO(ahora())) responder(g, auto, true);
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
    if (previa) return previa;
    let donde = "En persona", origen = "encuentro", pregunta: string | null = null;
    if (x) {
      origen = esDirecta(x) ? "presentacion" : "quedada";
      donde = localPorId(x.local)?.nombre ?? "Quedada";
      pregunta = (q("SELECT pregunta FROM propuestas WHERE id = ?").get(x.propuesta_id) as Fila | undefined)?.pregunta ?? null;
    } else {
      const ev = q(`SELECT e.lugar FROM eventos e JOIN checkins c1 ON c1.evento = e.id AND c1.usuario = ?
                    JOIN checkins c2 ON c2.evento = e.id AND c2.usuario = ? WHERE e.actual = 1`).get(yo, otro) as Fila | undefined;
      if (ev) { origen = "evento"; donde = ev.lugar; }
    }
    const id = nuevoId("C");
    q("INSERT INTO conexiones (id, a, b, donde, cuando, pregunta, origen, quedada_id) VALUES (?, ?, ?, ?, ?, ?, ?, ?)")
      .run(id, yo, otro, donde, new Date(ahora()).toISOString(), pregunta, origen, x?.id ?? null);
    return q("SELECT * FROM conexiones WHERE id = ?").get(id) as Fila;
  }

  // Solo se revela con una quedada confirmada/llegado del par o, sin quedada, estando los dos en el evento de hoy.
  const quedadaValida = (yo: string, otro: string) => !!q(`SELECT 1 FROM quedadas WHERE ((a = ? AND b = ?) OR (a = ? AND b = ?))
    AND estado IN ('confirmada', 'llegado', 'conectados') LIMIT 1`).get(yo, otro, otro, yo);
  const juntosEnEvento = (yo: string, otro: string) => !!q(`SELECT 1 FROM eventos e JOIN checkins c1 ON c1.evento = e.id AND c1.usuario = ?
    JOIN checkins c2 ON c2.evento = e.id AND c2.usuario = ? WHERE e.actual = 1`).get(yo, otro);

  function tap(yo: string, con: string) {
    let otro = con;
    if (con?.startsWith("Q")) otro = otroDe(quedadaDe(con, yo), yo); // sin Multipeer (persona del kit): el id de la quedada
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
    const enQuedada = quedadaValida(yo, otro);
    if (!enQuedada && !juntosEnEvento(yo, otro)) falla(403, "Para conectar hace falta una quedada confirmada o estar en el mismo evento.");
    const suyo = q("SELECT en FROM taps WHERE de = ? AND a = ?").get(otro, yo) as Fila | undefined;
    // En un café directo de una presentación la otra persona es del kit y toca sola, aunque alguien la vea desde un móvil.
    const kitEnDirecta = con.startsWith("Q") && !!usuario(otro)?.kit && esDirecta(quedadaDe(con, yo));
    if ((enQuedada && esAuto(otro)) || kitEnDirecta || (suyo && t - suyo.en < cfg.ventanaTap)) return { estado: "conectados", conexion: verConexion(conectar(yo, otro), yo) };
    q("INSERT INTO taps (de, a, en) VALUES (?, ?, ?) ON CONFLICT (de, a) DO UPDATE SET en = excluded.en").run(yo, otro, t);
    return { estado: "esperando" };
  }

  // ---------- Evento: check-in con ubicación ----------
  const PRECISION_MAX_M = 150; // una precisión peor no ensancha más la geocerca
  const eventoOFalla = (id: string) => (q("SELECT * FROM eventos WHERE id = ?").get(id) as Fila | undefined) ?? falla(404, "No encuentro ese evento.");
  const asistentesDe = (ev: string) => (q("SELECT COUNT(*) AS n FROM checkins WHERE evento = ?").get(ev) as Fila).n as number;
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
    const ya = new Set(todas.map((p) => otroDe(p, yo)));
    const sala = (q("SELECT usuario FROM checkins WHERE evento = ?").all(ev) as Fila[]).map((r) => r.usuario as string);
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
      asistentes: asistentesDe(ev.id),
    };
  }

  // ---------- Agitar ----------
  const dormir = (ms: number) => new Promise((r) => setTimeout(r, ms));
  async function emparejarAgitados(evento: string, miFila: number, yo: string, otro: string, suFila?: number) {
    // Primero se reservan los dos (síncrono) para que nadie más se cuele mientras el motor contesta.
    q("UPDATE agitados SET con = ? WHERE id = ?").run(otro, miFila);
    if (suFila) q("UPDATE agitados SET con = ? WHERE id = ?").run(yo, suFila);
    // Volver a agitar con la misma persona en el mismo evento reutiliza su propuesta y su quedada: sin duplicados.
    const ya = q(`SELECT p.id FROM propuestas p JOIN agitados g ON g.propuesta_id = p.id
                  WHERE p.evento = ? AND ((p.a = ? AND p.b = ?) OR (p.a = ? AND p.b = ?)) AND p.quedada_id IS NOT NULL LIMIT 1`)
      .get(evento, yo, otro, otro, yo) as Fila | undefined;
    if (ya) {
      q("UPDATE agitados SET propuesta_id = ? WHERE id IN (?, ?)").run(ya.id, miFila, suFila ?? -1);
      return;
    }
    let pid: string;
    try {
      pid = insertarPropuesta(await contenidoPar(yo, otro), { evento, resp: 1 });
    } catch (e) { // sin propuesta no hay par: se cierran las dos filas para que nadie espere ni quede reservado
      q("UPDATE agitados SET con = '-' WHERE id IN (?, ?)").run(miFila, suFila ?? -1);
      console.warn(`[agitar] ${(e as Error).message}`);
      return;
    }
    const p = q("SELECT * FROM propuestas WHERE id = ?").get(pid) as Fila;
    crearQuedada(p, { local: LOCAL_EVENTO.id, estado: "confirmada" });
    q("UPDATE agitados SET propuesta_id = ? WHERE id IN (?, ?)").run(pid, miFila, suFila ?? -1);
  }
  async function agitar(yo: string, evento: string, en: string, body: Fila) {
    asegurarCheckin(yo, eventoOFalla(evento), body);
    const t = Number.isFinite(Date.parse(en)) ? Date.parse(en) : ahora();
    const fila = Number(q("INSERT INTO agitados (evento, usuario, en, recibido) VALUES (?, ?, ?, ?)").run(evento, yo, t, ahora()).lastInsertRowid);
    const par = (q(`SELECT * FROM agitados WHERE evento = ? AND usuario != ? AND con IS NULL AND ABS(recibido - ?) <= ? AND recibido >= ?
                   ORDER BY ABS(recibido - ?)`).all(evento, yo, ahora(), cfg.ventanaAgitar, ahora() - 15000, ahora()) as Fila[])
      .find((f) => compartenComunidad(db, yo, f.usuario));
    if (par) await emparejarAgitados(evento, fila, yo, par.usuario, par.id);
    else {
      const fin = Date.now() + cfg.esperaAgitar;
      while (Date.now() < fin) {
        const f = q("SELECT con FROM agitados WHERE id = ?").get(fila) as Fila;
        if (f.con) break;
        await dormir(50);
      }
      const f = q("SELECT con FROM agitados WHERE id = ?").get(fila) as Fila;
      if (!f.con && cfg.kitAgita) {
        const kits = (q("SELECT usuario FROM checkins WHERE evento = ? AND usuario != ?").all(evento, yo) as Fila[]).map((r) => r.usuario as string).filter((id) => esAuto(id) && compartenComunidad(db, yo, id));
        const kit = kits[Math.floor(Math.random() * kits.length)];
        if (kit) await emparejarAgitados(evento, fila, yo, kit);
      }
      // Nadie llegó: se cierra la fila para que un agitado tardío no se empareje con alguien que ya se fue.
      q("UPDATE agitados SET con = '-' WHERE id = ? AND con IS NULL").run(fila);
    }
    const finPropuesta = Date.now() + cfg.esperaPropuesta;
    while (Date.now() < finPropuesta) { // espera a que el otro lado termine de crear la propuesta
      const f = q("SELECT con, propuesta_id FROM agitados WHERE id = ?").get(fila) as Fila;
      if (!f.con || f.con === "-") return {};
      if (f.propuesta_id) return { otro: ficha(f.con, yo), propuesta: verPropuesta(propuestaDe(f.propuesta_id, yo), yo) };
      await dormir(50);
    }
    return {};
  }

  const presentaciones = montarPresentaciones({
    db, ahora, atajosDemo: cfg.atajosDemo, aceptaCarlaMs: cfg.aceptaCarla, falla, nuevoId, usuario, revelada,
    personas: fuente.personas, insertarPropuesta, crearQuedada, aceptarKith, programar,
  });

  // ---------- Rutas ----------
  type Ruta = [string, RegExp, (c: Ctx) => unknown, boolean?];
  const rutas: Ruta[] = [
    ["GET", /^\/api\/salud$/, () => ({ ok: true, demo: cfg.demo, atajos: cfg.atajosDemo, motor_degradado: motor.origen === "stub" || motor.degradado(), version: VERSION, motor: motor.origen, motivo: motor.motivo() }), true],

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

    // Modo "dos iPhone": propuesta mutua entre dos usuarios (match: true la deja ya en quedada).
    ["POST", /^\/api\/demo\/pareja$/, async ({ yo, body }) => {
      const a = String(body.a ?? ""), b = String(body.b ?? "");
      if (!usuario(a) || !usuario(b) || a === b) falla(400, "Necesito dos personas distintas: { a, b }.");
      // Con dos iPhone reales sigue funcionando; las personas del kit solo en demo.
      if (!cfg.atajosDemo && (usuario(a)!.kit || usuario(b)!.kit)) falla(403, "Solo en el modo demo.");
      if (yo !== a && yo !== b) falla(403, "Solo puedes emparejarte tú.");
      const id = insertarPropuesta(await contenidoPar(a, b), body.match ? { resp: 1 } : {});
      const p = q("SELECT * FROM propuestas WHERE id = ?").get(id) as Fila;
      const quedada_id = body.match ? crearQuedada(p) : undefined;
      return { propuesta_id: id, ...(quedada_id ? { quedada_id } : {}) };
    }],

    ["POST", /^\/api\/alta$/, async ({ body }) => {
      if (!body.apple_user || !body.nombre) falla(400, "Faltan apple_user y nombre.");
      const appleUser = texto(body.apple_user, "apple_user", 255), nombre = texto(body.nombre, "nombre", 80);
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
      } else if (appleVerificar && !esDemo) falla(401, "Falta la comprobación de tu cuenta de Apple. Actualiza la app y vuelve a entrar.");
      // Las cuentas demo-… son siempre nuevas, con sufijo propio del servidor: nadie puede reentrar en una ajena.
      let u = esDemo ? undefined : (q("SELECT * FROM usuarios WHERE apple_user = ?").get(appleUser) as Fila | undefined);
      if (u && !verificado) falla(409, "Esa cuenta ya existe. Entra con Apple desde la app para recuperarla.");
      if (body.comunidad != null && !esComunidad(body.comunidad)) falla(400, "Esa comunidad no existe.");
      if (!u) {
        const id = nuevoId("U");
        const disp = normalizarDisponibilidad(body.disponibilidad);
        const guardado = esDemo ? `${appleUser.slice(0, 100)}-${randomBytes(6).toString("hex")}` : appleUser;
        q(`INSERT INTO usuarios (id, apple_user, email, nombre, puesto, empresa, ciudad, nova_importado, disponibilidad, comunidades) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)`)
          .run(id, guardado, email, nombre, "", "", "Madrid", 0, disp.length ? JSON.stringify(disp) : null,
            JSON.stringify([body.comunidad ?? COMUNIDAD_POR_DEFECTO]));
        // Nova tarda 45-100 s: el alta no espera. El perfil llega a la ficha cuando Nova responde.
        if (novaPerfil) importarNovaEnSegundoPlano(id, novaPerfil);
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
      precalcularPropuestas(yo); // en segundo plano: cuando la app pida /api/propuestas, ya estarán (o casi)
      const candidatos = (q("SELECT COUNT(*) AS n FROM usuarios WHERE kit > 0").get() as Fila).n as number;
      return { usuario: verUsuario(usuario(yo)!), candidatos };
    }],

    ["GET", /^\/api\/yo$/, ({ yo }) => verUsuario(usuario(yo)!)],

    // Por ahora solo cambia la disponibilidad (franjas de HUECOS en huecos.ts).
    ["PUT", /^\/api\/yo$/, ({ yo, body }) => {
      if (!Array.isArray(body.disponibilidad)) falla(400, "Falta disponibilidad: lista de franjas.");
      q("UPDATE usuarios SET disponibilidad = ? WHERE id = ?").run(JSON.stringify(normalizarDisponibilidad(body.disponibilidad)), yo);
      return verUsuario(usuario(yo)!);
    }],

    ["POST", /^\/api\/repaso$/, ({ yo, body }) => {
      const repaso = textoOpc(body.texto, "texto", 5000);
      if (!repaso) falla(400, "Falta el texto del repaso.");
      const limpio = limpiar(repaso, usuario(yo)!);
      if (!limpio) falla(400, "El repaso no tiene texto que guardar: sin enlaces ni datos de contacto.");
      const busca = [limpio, ...json(usuario(yo)!.busca)].slice(0, 3);
      q("UPDATE usuarios SET busca = ? WHERE id = ?").run(JSON.stringify(busca), yo);
      return verUsuario(usuario(yo)!);
    }],

    ["GET", /^\/api\/propuestas$/, async ({ yo }) => {
      if (!generando.has(yo)) generando.set(yo, asegurarSemana(yo).finally(() => generando.delete(yo)));
      await generando.get(yo);
      const semana = semanaISO(ahora());
      const filas = q("SELECT * FROM propuestas WHERE (a = ? OR b = ?) AND semana = ? AND evento IS NULL ORDER BY creada").all(yo, yo, semana) as Fila[];
      return { semana, propuestas: filas.map((p) => verPropuesta(p, yo)), nadie_encaja: filas.length === 0 };
    }],

    ["POST", /^\/api\/propuestas\/([^/]+)\/responder$/, ({ yo, body, params }) => {
      const p = propuestaDe(params[0], yo);
      if (typeof body.acepta !== "boolean") falla(400, "Falta acepta: true o false.");
      if (p.quedada_id) return verPropuesta(p, yo);
      if (verPropuesta(p, yo).estado === "caducada") falla(409, "Esta propuesta ya ha caducado.");
      responder(p, yo, body.acepta);
      return verPropuesta(propuestaDe(p.id, yo), yo);
    }],

    ["GET", /^\/api\/quedadas$/, ({ yo }) =>
      (q("SELECT * FROM quedadas WHERE a = ? OR b = ? ORDER BY creada DESC").all(yo, yo) as Fila[]).map((x) => verQuedada(x, yo))],

    ["GET", /^\/api\/quedadas\/([^/]+)$/, ({ yo, params }) => verQuedada(quedadaDe(params[0], yo), yo)],

    ["POST", /^\/api\/quedadas\/([^/]+)\/proponer$/, ({ yo, body, params }) => {
      const x = quedadaDe(params[0], yo);
      if (!["eligiendo", "propuesta"].includes(x.estado)) falla(409, "Esta quedada ya está cerrada.");
      if (typeof body.local_id !== "string" || typeof body.hora !== "string" || !Number.isFinite(Date.parse(body.hora))) falla(400, "Necesito local_id válido y hora en ISO 8601.");
      // Solo los sitios que Kith sugiere para este par (GET /api/locales?quedada=) y una hora dentro de las franjas.
      const l = sugeridos(x.a, x.b).find((s) => s.id === body.local_id);
      if (!l) falla(400, "Ese sitio no está entre los que Kith sugiere para vosotros.");
      if (!horaValida(body.hora, ahora())) falla(400, "Elige una hora de las próximas semanas, entre 9-12, 13-16 o 17-20 (hora de Madrid).");
      q("UPDATE quedadas SET local = ?, hora = ?, propuesta_por = ?, estado = 'propuesta' WHERE id = ?").run(l!.id, new Date(Date.parse(body.hora)).toISOString(), yo, x.id);
      const otro = otroDe(x, yo);
      if (esAuto(otro)) programar(() => autoConfirma(x.id, yo));
      return verQuedada(quedadaDe(x.id, yo), yo);
    }],

    ["POST", /^\/api\/quedadas\/([^/]+)\/confirmar$/, ({ yo, params }) => {
      const x = quedadaDe(params[0], yo);
      if (x.estado === "confirmada") return verQuedada(x, yo);
      if (x.estado !== "propuesta") falla(409, "Aún no hay sitio y hora que confirmar.");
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
      if (!["confirmada", "llegado"].includes(x.estado)) falla(409, "La quedada no está confirmada.");
      if (body.ni_token != null && (typeof body.ni_token !== "string" || body.ni_token.length > 4000)) falla(400, "ni_token tiene que ser texto de menos de 4000 caracteres.");
      const lado = x.a === yo ? "a" : "b";
      q(`UPDATE quedadas SET llegado_${lado} = 1, ni_${lado} = COALESCE(?, ni_${lado}), estado = 'llegado' WHERE id = ?`).run(body.ni_token ?? null, x.id);
      const otro = otroDe(x, yo), ladoOtro = lado === "a" ? "b" : "a";
      if (esAuto(otro) && !x[`llegado_${ladoOtro}`]) programar(() => autoLlega(x.id, ladoOtro));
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

    ["GET", /^\/api\/red$/, ({ yo }) =>
      (q("SELECT * FROM conexiones WHERE a = ? OR b = ? ORDER BY cuando DESC").all(yo, yo) as Fila[]).map((c) => verConexion(c, yo))],

    ["POST", /^\/api\/conexiones\/([^/]+)\/valoracion$/, ({ yo, body, params }) => {
      const c = q("SELECT * FROM conexiones WHERE id = ?").get(params[0]) as Fila | undefined;
      if (!c || (c.a !== yo && c.b !== yo)) falla(404, "No encuentro esa conexión.");
      if (typeof body.servido !== "boolean") falla(400, "Falta servido: true o false.");
      q(`UPDATE conexiones SET servido_${c!.a === yo ? "a" : "b"} = ? WHERE id = ?`).run(body.servido ? 1 : 0, c!.id);
      motor.registrarSenal({ de: yo, a: otroDe(c!, yo), tipo: body.servido ? "servido" : "no_servido" });
      return verConexion(q("SELECT * FROM conexiones WHERE id = ?").get(c!.id) as Fila, yo);
    }],

    ["GET", /^\/api\/eventos\/actual$/, ({ yo }) => {
      const e = q("SELECT * FROM eventos WHERE actual = 1 LIMIT 1").get() as Fila | undefined;
      if (!e) return null;
      const dentro = !!q("SELECT 1 FROM checkins WHERE evento = ? AND usuario = ?").get(e.id, yo);
      return { id: e.id, nombre: e.nombre, lugar: e.lugar, asistentes: asistentesDe(e.id), lat: e.lat ?? NOVA_HOUSE.lat, lon: e.lon ?? NOVA_HOUSE.lon, radio_m: RADIO_EVENTO_M, dentro };
    }],

    ["POST", /^\/api\/eventos\/([^/]+)\/checkin$/, ({ yo, body, params }) => {
      const ev = eventoOFalla(params[0]);
      asegurarCheckin(yo, ev, body);
      return { ok: true, asistentes: asistentesDe(ev.id) };
    }],

    ["GET", /^\/api\/eventos\/([^/]+)\/sala$/, ({ yo, params }) => verSala(yo, eventoOFalla(params[0]))],

    ["POST", /^\/api\/eventos\/([^/]+)\/agitar$/, ({ yo, body, params }) => agitar(yo, params[0], String(body.en ?? ""), body)],

    ...presentaciones.rutas,

    ["GET", /^\/api\/locales$/, ({ yo, query }) => {
      const qid = query.get("quedada");
      if (qid) return sugeridos(yo, otroDe(quedadaDe(qid, yo), yo));
      return ordenarLocales(ubicacionDe(yo), NOVA_HOUSE, filasLocales());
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
  function limitarRuta(metodo: string, ruta: string, yo: string, body: Fila) {
    if (!limites) return;
    const c = limites.cfg;
    if (metodo === "POST" && ruta === "/api/perfil") pasa(limites.hora(`perfil:${yo}`, c.perfilHora), "cambios de perfil");
    else if (metodo === "POST" && ruta === "/api/entrevista/turno") {
      pasa(limites.hora(`turnos:${yo}`, c.turnosHora), "turnos de entrevista");
      if (!Array.isArray(body.historial) || body.historial.length === 0) pasa(limites.hora(`entrevista:${yo}`, c.entrevistaHora), "entrevistas");
    } else if (metodo === "GET" && (ruta === "/api/propuestas" || /^\/api\/eventos\/[^/]+\/sala$/.test(ruta))) pasa(limites.hora(`propuestas:${yo}`, c.propuestasHora), "peticiones de propuestas");
    else if (metodo === "POST" && /^\/api\/eventos\/[^/]+\/agitar$/.test(ruta)) pasa(limites.hora(`agitar:${yo}`, c.agitarHora), "agitados");
    else if (metodo === "POST" && ruta === "/api/demo/pareja") pasa(limites.hora(`pareja:${yo}`, c.parejaHora), "emparejamientos de prueba");
  }

  const server = http.createServer(async (req, res) => {
    const enviar = (codigo: number, datos: unknown, extra: Record<string, string> = {}) => {
      res.writeHead(codigo, { "content-type": "application/json; charset=utf-8", "access-control-allow-origin": "*", ...extra });
      res.end(JSON.stringify(datos));
    };
    try {
      if (req.method === "OPTIONS") {
        res.writeHead(204, { "access-control-allow-origin": "*", "access-control-allow-headers": "authorization, content-type", "access-control-allow-methods": "GET, POST, PUT" });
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
            pasa(limites.hora(`altas:${ip}`, limites.cfg.altasIpHora), "altas desde esta conexión");
            pasa(limites.hora("altas:global", limites.cfg.altasGlobalHora), "altas en Kith");
          } else if (metodo === "POST" && url.pathname === "/api/demo/entrar") pasa(limites.hora(`demo:${ip}`, limites.cfg.demoIpHora), "entradas de demo desde esta conexión");
        }
        let yo = "";
        if (!publica) {
          // Solo "Authorization: Bearer <token>": un token pelado o con otro esquema no vale.
          const token = (req.headers.authorization ?? "").match(/^Bearer +(\S+)$/i)?.[1];
          const fila = token ? (q("SELECT usuario FROM tokens WHERE token = ?").get(token) as Fila | undefined) : undefined;
          if (!fila) return enviar(401, { error: "Sesión no válida. Vuelve a entrar." });
          yo = fila.usuario;
          ultimoUso.set(yo, ahora());
          if (limites) pasa(limites.minuto(`usuario:${yo}`, limites.cfg.usuarioMin), "peticiones");
        }
        let params: string[];
        try { params = m.slice(1).map(decodeURIComponent); } catch { return falla(400, "La dirección no es válida."); }
        const body = req.method === "POST" || req.method === "PUT" ? await leerCuerpo(req) : {};
        if (!publica) limitarRuta(metodo, url.pathname, yo, body);
        return enviar(200, await fn({ yo, body, params, query: url.searchParams }));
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
      else if (x.estado === "llegado" && !x[`llegado_${ladoAuto}`] && x[`llegado_${ladoAuto === "a" ? "b" : "a"}`]) programar(() => autoLlega(x.id, ladoAuto));
    }
  }
  reconciliar();

  return { server, db, motor, cfg, cerrar, rutas: rutas.map(([metodo, patron]) => ({ metodo, patron: patron.source })) };
}
