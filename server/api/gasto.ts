// Tope diario de gasto de Claude por persona. El gasto total lo apunta server/agents/comun.ts (estado/gasto.json);
// aquí se mide cuánto sube mientras se atiende a cada persona y, pasado su tope, su motor pasa a ser la plantilla.
import type { DB } from "./db.ts";

export const TOPE_USUARIO_USD = 0.1;

/** Lee el gasto acumulado de comun.ts sin depender de que el SDK de Claude esté instalado. */
export async function lectorGastoAgentes(): Promise<() => number> {
  try {
    const { gasto } = await import("../agents/comun.ts");
    return () => gasto().usd;
  } catch {
    return () => 0;
  }
}

export function crearPresupuesto(db: DB, leer: () => number, topeUsd: number, ahora: () => number) {
  const dia = () => new Date(ahora()).toISOString().slice(0, 10);
  const gastado = (id: string) =>
    ((db.prepare("SELECT usd FROM gasto_usuario WHERE usuario = ? AND dia = ?").get(id, dia()) as { usd: number } | undefined)?.usd) ?? 0;
  return {
    topeUsd,
    gastado,
    agotado: (id: string) => gastado(id) >= topeUsd,
    /** Ejecuta la llamada y apunta a esta persona lo que haya subido el gasto total mientras tanto. */
    async medir<T>(id: string, llamada: () => Promise<T>): Promise<T> {
      const antes = leer();
      try { return await llamada(); }
      finally {
        const subida = leer() - antes;
        if (subida > 0) {
          db.prepare(`INSERT INTO gasto_usuario (usuario, dia, usd) VALUES (?, ?, ?)
                      ON CONFLICT (usuario, dia) DO UPDATE SET usd = usd + excluded.usd`).run(id, dia(), subida);
        }
      }
    },
  };
}
export type Presupuesto = ReturnType<typeof crearPresupuesto>;
