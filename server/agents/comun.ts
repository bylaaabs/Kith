// Utilidades compartidas: rutas de caché y estado, JSON en disco y si hay Claude disponible.
import { readFileSync, writeFileSync, mkdirSync, existsSync } from "node:fs";
import { fileURLToPath } from "node:url";
import path from "node:path";

export const MODELO = "claude-opus-5-5";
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
export const hayClaude = () => !esDemo();
