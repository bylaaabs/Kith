// Único punto de conmutación entre el motor real y el stub.
// - Si existe server/agents/index.ts y exporta la interfaz de shared/api.md: motor real, también con DEMO=1.
//   En DEMO=1 el motor real no llama a Claude ni a Nova (esDemo/hayNova): empareja con las etiquetas y los
//   criterios de Nova cacheados en server/agents/cache/, sin red. Así Nova decide también en la demo en directo.
// - Si no existe, no carga (faltan dependencias) o KITH_MOTOR=stub: motor-stub.ts.
// - Si una llamada al real falla o tarda más de MOTOR_TIMEOUT_MS, responde el stub y el servidor pasa a modo demo.
import { existsSync } from "node:fs";
import { fileURLToPath } from "node:url";
import { crearMotorStub, type Fuente, type Motor, type PerfilNova } from "./motor-stub.ts";
import { repasoGuion, type ResultadoRepaso } from "../agents/repaso.ts";

export type { Motor, PropuestaMotor, Senal, Turno, PerfilTexto, PerfilNova, Cita } from "./motor-stub.ts";
export type MotorConEstado = Motor & { interpretarRepaso(texto: string, actual: string[]): Promise<ResultadoRepaso | null>; stub: Motor; novaCandidatos(consulta: string): Promise<PerfilNova[]>; novaPool(): PerfilNova[]; origen: "real" | "stub"; degradado: () => boolean; motivo: () => string };

const INDICE = fileURLToPath(new URL("../agents/index.ts", import.meta.url));
const FUNCIONES = ["etiquetar", "proponerSemana", "proponerPara", "turnoEntrevista", "importarNova", "registrarSenal"] as const;

async function cargarReal(): Promise<{ motor?: Motor; motivo: string }> {
  if (!existsSync(INDICE)) return { motivo: "server/agents/index.ts aún no existe" };
  try {
    const m = (await import(INDICE)) as Partial<Motor>;
    const faltan = FUNCIONES.filter((f) => typeof m[f] !== "function");
    if (faltan.length) return { motivo: `al motor le faltan: ${faltan.join(", ")}` };
    return { motor: m as Motor, motivo: "motor real" };
  } catch (e) {
    return { motivo: `no carga el motor real: ${(e as Error).message.split("\n")[0]}` };
  }
}

export async function crearMotor(opts: { demo: boolean; fuente: Fuente; timeoutMs?: number; real?: Motor }): Promise<MotorConEstado> {
  const stub = crearMotorStub(opts.fuente);
  const { motor: real, motivo: m0 } = opts.real ? { motor: opts.real, motivo: "motor real (inyectado)" } : process.env.KITH_MOTOR === "stub" ? { motor: undefined, motivo: "KITH_MOTOR=stub" } : await cargarReal();
  // El motor real conoce así a los usuarios reales (U…), que viven en SQLite.
  (real as { configurarFuente?: (f: Fuente) => void } | undefined)?.configurarFuente?.(opts.fuente);
  let degradado = !real;
  let caidoEn = 0;
  let motivo = m0;
  const timeout = opts.timeoutMs ?? Number(process.env.MOTOR_TIMEOUT_MS ?? 45000);

  async function llamar<K extends Exclude<(typeof FUNCIONES)[number], "registrarSenal">>(f: K, args: Parameters<Motor[K]>): Promise<Awaited<ReturnType<Motor[K]>>> {
    const usarStub = () => (stub[f] as (...a: unknown[]) => Promise<Awaited<ReturnType<Motor[K]>>>)(...args);
    if (degradado && real && Date.now() - caidoEn > 60_000) { degradado = false; motivo = "motor real (reintento)"; }
    if (!real || degradado) return usarStub();
    try {
      let t: NodeJS.Timeout | undefined;
      const limite = new Promise<never>((_, rej) => { t = setTimeout(() => rej(new Error(`${f} tardó más de ${timeout} ms`)), timeout); });
      try {
        return await Promise.race([(real[f] as (...a: unknown[]) => Promise<Awaited<ReturnType<Motor[K]>>>)(...args), limite]);
      } finally { clearTimeout(t); }
    } catch (e) {
      degradado = true;
      caidoEn = Date.now();
      motivo = `motor real falló (${(e as Error).message}); sigo con el stub`;
      console.warn(`[motor] ${motivo}`);
      return usarStub();
    }
  }

  console.log(`[motor] ${real ? "real" : "stub"} (${motivo})`);
  return {
    stub,
    origen: real ? "real" : "stub",
    degradado: () => degradado,
    motivo: () => motivo,
    etiquetar: (p) => llamar("etiquetar", [p]),
    proponerSemana: (ids) => llamar("proponerSemana", [ids]),
    proponerPara: (id, opts) => llamar("proponerPara", [id, opts]),
    turnoEntrevista: (h, p) => llamar("turnoEntrevista", [h, p]),
    // Nova es independiente de Claude y tarda 45-100 s: ni cuenta para el timeout del motor ni lo degrada si falla.
    importarNova: async (c) => {
      if (!real) return stub.importarNova(c);
      try { return await real.importarNova(c); } catch (e) { console.warn(`[motor] importarNova: ${(e as Error).message}`); return null; }
    },
    novaCandidatos: async (c) => {
      if (!real?.novaCandidatos) return [];
      try { return await real.novaCandidatos(c); } catch (e) { console.warn(`[motor] novaCandidatos: ${(e as Error).message}`); return []; }
    },
    // Claude entiende el repaso; si no está, falla o tarda, el guion (sin degradar el motor por esto).
    interpretarRepaso: async (texto, actual) => {
      if (!real?.interpretarRepaso || degradado) return repasoGuion(texto, actual);
      let t: NodeJS.Timeout | undefined;
      try {
        const limite = new Promise<never>((_, rej) => { t = setTimeout(() => rej(new Error("tardó demasiado")), Math.min(timeout, 15_000)); });
        return await Promise.race([real.interpretarRepaso(texto, actual), limite]);
      } catch (e) { console.warn(`[motor] interpretarRepaso: ${(e as Error).message}`); return repasoGuion(texto, actual); }
      finally { clearTimeout(t); }
    },
    novaPool: () => { try { return real?.novaPool?.() ?? []; } catch { return []; } },
    registrarSenal: (s) => {
      stub.registrarSenal(s);
      if (real && !degradado) try { real.registrarSenal(s); } catch (e) { console.warn(`[motor] registrarSenal: ${(e as Error).message}`); }
    },
  };
}
