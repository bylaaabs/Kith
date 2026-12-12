// Utilidades compartidas: rutas de caché y estado, JSON en disco y si hay Claude disponible.
import { readFileSync, writeFileSync, mkdirSync, existsSync } from "node:fs";
import { fileURLToPath } from "node:url";
import path from "node:path";
import { sdk } from "./sdk.ts";

export const MODELO = "claude-opus-5-5";
// Textos cortos (porqués, etiquetas): un modelo rápido y barato; KITH_MODELO_TEXTO lo cambia.
export const MODELO_TEXTO = process.env.KITH_MODELO_TEXTO ?? "claude-haiku-5-5";
const here = path.dirname(fileURLToPath(import.meta.url));

// cache/: versionado, base del modo demo. estado/: datos de uso (señales, usuarios reales), sin versionar.
export const rutaCache = (f: string) => path.join(process.env.KITH_CACHE_DIR ?? path.join(here, "cache"), f);
export const rutaEstado = (f: string) => path.join(process.env.KITH_ESTADO_DIR ?? path.join(here, "estado"), f);

export function leerJSON<T>(ruta: string, porDefecto: T): T {
  if (!existsSync(ruta)) return porDefecto;
  try {
    return JSON.parse(readFileSync(ruta, "utf8")) as T;
  } catch {
    return porDefecto;
  }
}

export function escribirJSON(ruta: string, datos: unknown) {
  mkdirSync(path.dirname(ruta), { recursive: true });
  writeFileSync(ruta, JSON.stringify(datos, null, 1) + "\n");
}

// Modo demo: DEMO=1 o sin credenciales de Claude. Todo sale de cache/.
export const esDemo = () => process.env.DEMO === "1" || (!process.env.ANTHROPIC_API_KEY && !process.env.ANTHROPIC_AUTH_TOKEN && process.env.KITH_CLAUDE !== "1");
// Cliente de Claude con tope por llamada: el SDK cancela la petición al pasar el tiempo (AbortSignal interno)
// y no reintenta, para que una petición del servidor no se quede colgada ni degrade el motor.
export const clienteClaude = async () => new (await sdk()).Anthropic({ timeout: Number(process.env.KITH_CLAUDE_TIMEOUT_MS ?? 15_000), maxRetries: 0 });
export const hayClaude = () => !esDemo() && quedaPresupuesto();

// --- Presupuesto de la API de Claude --------------------------------------------------------
// Tope duro de gasto acumulado (en dólares, precios de la API de Anthropic por millón de tokens).
// Se guarda en estado/gasto.json; al llegar al tope, hayClaude() pasa a false y todo usa el camino
// sin IA o la caché. KITH_PRESUPUESTO_USD lo cambia (por defecto 25 $ de los ~100 € de créditos).
const PRECIOS: Record<string, { entrada: number; salida: number; cache: number }> = {
  "claude-opus-5-5": { entrada: 4, salida: 20, cache: 0.2 },
  "claude-sonnet-5-5": { entrada: 2, salida: 10, cache: 0.1 },
  "claude-haiku-5-5": { entrada: 0.1, salida: 0.5, cache: 0.01 },
};
const TOPE = () => Number(process.env.KITH_PRESUPUESTO_USD ?? 25);
type Gasto = { usd: number; llamadas: number; por_uso: Record<string, number> };
const rutaGasto = () => rutaEstado("gasto.json");
export const gasto = (): Gasto => leerJSON<Gasto>(rutaGasto(), { usd: 0, llamadas: 0, por_uso: {} });
export const quedaPresupuesto = () => gasto().usd < TOPE();

type ConUso = { usage: { input_tokens: number; output_tokens: number; cache_read_input_tokens?: number | null; cache_creation_input_tokens?: number | null } };

/** Envuelve cada llamada a Claude: no llama si no queda presupuesto y apunta lo gastado. */
export async function conPresupuesto<T extends ConUso>(uso: string, llamada: () => Promise<T>, modelo = MODELO): Promise<T> {
  const g0 = gasto();
  if (g0.usd >= TOPE()) throw new Error(`presupuesto de Claude agotado (${g0.usd.toFixed(2)} $ de ${TOPE()} $)`);
  const r = await llamada();
  const p = PRECIOS[modelo] ?? PRECIOS["claude-opus-5-5"];
  const u = r.usage;
  const usd = ((u.input_tokens + (u.cache_creation_input_tokens ?? 0) * 1.25) * p.entrada + (u.cache_read_input_tokens ?? 0) * p.cache * 1 + u.output_tokens * p.salida) / 1e6;
  const g = gasto();
  g.usd += usd;
  g.llamadas += 1;
  g.por_uso[uso] = (g.por_uso[uso] ?? 0) + usd;
  escribirJSON(rutaGasto(), g);
  return r;
}
