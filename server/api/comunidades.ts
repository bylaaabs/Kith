// Comunidades: etiqueta del usuario que limita con quién se le empareja.
import type { DB } from "./db.ts";

// Lista cerrada, en orden de prioridad para mostrar (la primera en común es la que se enseña).
export const COMUNIDADES: Record<string, string> = {
  "claude-community-madrid": "Claude Community Madrid",
  nova: "Nova",
};
export const COMUNIDAD_POR_DEFECTO = "claude-community-madrid";
const ORDEN = Object.keys(COMUNIDADES);

export const esComunidad = (id: unknown): id is string => typeof id === "string" && Object.hasOwn(COMUNIDADES, id);
export const nombreComunidad = (id: string) => (Object.hasOwn(COMUNIDADES, id) ? COMUNIDADES[id] : id);

export function comunidadesDe(db: DB, id: string): string[] {
  const fila = db.prepare("SELECT comunidades FROM usuarios WHERE id = ?").get(id) as { comunidades?: string } | undefined;
  try {
    const lista = JSON.parse(fila?.comunidades ?? "[]");
    return Array.isArray(lista) ? lista.filter((c): c is string => typeof c === "string") : [];
  } catch { return []; }
}

const enComun = (db: DB, a: string, b: string) => {
  const de_b = new Set(comunidadesDe(db, b));
  return comunidadesDe(db, a).filter((c) => de_b.has(c));
};

export const compartenComunidad = (db: DB, a: string, b: string) => enComun(db, a, b).length > 0;

// Nombre visible de la primera comunidad en común, o undefined si no comparten ninguna.
export function comunidadEnComun(db: DB, a: string, b: string): string | undefined {
  const comunes = enComun(db, a, b);
  const primera = ORDEN.find((c) => comunes.includes(c)) ?? comunes[0];
  return primera ? nombreComunidad(primera) : undefined;
}

// Comunidad de origen de una persona (id): la del alta, que es la primera que se guardó en su lista
// (no la primera por orden de visualización: un del kit en el evento es de Nova aunque también esté en Claude Community Madrid).
export function comunidadPrincipal(db: DB, id: string): string {
  return comunidadesDe(db, id)[0] ?? COMUNIDAD_POR_DEFECTO;
}
