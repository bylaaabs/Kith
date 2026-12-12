// Filtro anti-identificación: nada que nombre a alguien antes del tap. Sin dependencias, lo usan el motor y el stub.
import type { Persona } from "./personas.ts";

const PARTICULAS = new Set(["del", "los", "las", "van", "von", "der", "dos", "san", "mac"]);

// Nombre y apellidos de las dos personas y sus empresas (actual e historial).
export function identificables(...ps: Persona[]): string[] {
  const t = ps.flatMap((p) => [
    ...p.nombre.split(/\s+/).filter((w, i) => i === 0 || !PARTICULAS.has(w.toLowerCase())),
    ...p.historial.map((h) => h.empresa), p.empresaActual?.empresa ?? "",
  ]);
  return [...new Set(t.map((x) => x.trim()).filter((x) => x.length >= 3))];
}
const contiene = (texto: string, termino: string) =>
  new RegExp(`(^|[^\\p{L}])${termino.replace(/[.*+?^${}()|[\]\\]/g, "\\$&")}($|[^\\p{L}])`, "iu").test(texto);
export const esAnonimo = (texto: string, prohibidos: string[]) => !prohibidos.some((t) => contiene(texto, t));
