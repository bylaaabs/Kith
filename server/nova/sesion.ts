// Dónde vive la sesión de Nova y si hay una guardada. Sin imports del SDK: se puede llamar en caliente.
import { existsSync, readFileSync } from "node:fs";
import { fileURLToPath } from "node:url";
import path from "node:path";

const here = path.dirname(fileURLToPath(import.meta.url));
export const rutaAuth = () => process.env.NOVA_AUTH_FILE ?? path.join(here, ".nova-auth.json");

// Hay tokens guardados (no garantiza que sigan valiendo: el SDK los renueva con el refresh token).
export function haySesionNova(): boolean {
  const ruta = rutaAuth();
  if (!existsSync(ruta)) return false;
  try {
    const t = (JSON.parse(readFileSync(ruta, "utf8")) as { tokens?: { access_token?: string; refresh_token?: string } }).tokens;
    return !!(t?.access_token || t?.refresh_token);
  } catch {
    return false;
  }
}
