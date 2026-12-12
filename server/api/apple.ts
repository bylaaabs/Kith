// Verificación del identityToken de Sign in with Apple: JWT RS256 firmado con las claves públicas de Apple.
import { createPublicKey, createVerify, type JsonWebKey } from "node:crypto";

export type JwkApple = JsonWebKey & { kid?: string };
export type ObtenerClaves = () => Promise<JwkApple[]>;

export const CLAVES_APPLE_URL = "https://appleid.apple.com/auth/keys";
export const EMISOR_APPLE = "https://appleid.apple.com";
export const AUDIENCIAS_POR_DEFECTO = ["com.antonioriveroto.kith", "com.laaabs.kith"];

export class ErrorApple extends Error {
  codigo: 401 | 503;
  constructor(codigo: 401 | 503, mensaje: string) { super(mensaje); this.codigo = codigo; }
}

/** Claves de Apple con caché de 1 h; si llega un kid que no conocemos se vuelve a pedir, como mucho una vez por minuto. */
export function clavesDeApple(ahora: () => number = Date.now): ObtenerClaves & { refrescar: () => Promise<JwkApple[]> } {
  let guardadas: JwkApple[] = [];
  let desde = 0;
  const pedir = async () => {
    try {
      const r = await fetch(CLAVES_APPLE_URL, { signal: AbortSignal.timeout(5000) });
      if (!r.ok) throw new Error(`HTTP ${r.status}`);
      const j = (await r.json()) as { keys?: JwkApple[] };
      if (!Array.isArray(j.keys) || !j.keys.length) throw new Error("respuesta sin claves");
      guardadas = j.keys;
      desde = ahora();
    } catch (e) {
      console.warn(`[apple] no se pudieron leer las claves: ${(e as Error).message}`);
      if (!guardadas.length) throw new ErrorApple(503, "Ahora mismo no podemos comprobar tu cuenta de Apple. Inténtalo en un minuto.");
    }
    return guardadas;
  };
  const f = async () => (guardadas.length && ahora() - desde < 3_600_000 ? guardadas : pedir());
  return Object.assign(f, { refrescar: async () => (ahora() - desde > 60_000 ? pedir() : guardadas) });
}

const trozo = (s: string) => JSON.parse(Buffer.from(s, "base64url").toString("utf8")) as Record<string, any>;

/** Devuelve el `sub` (el apple_user) si el token es válido; si no, lanza ErrorApple. */
export async function verificarIdentityToken(
  token: string,
  o: { claves: ObtenerClaves; audiencias: string[]; ahoraMs: number },
): Promise<string> {
  const malo = () => new ErrorApple(401, "No hemos podido comprobar tu cuenta de Apple. Vuelve a entrar con Apple.");
  const partes = token.split(".");
  if (partes.length !== 3) throw malo();
  let cab: Record<string, any>, cuerpo: Record<string, any>;
  try { cab = trozo(partes[0]); cuerpo = trozo(partes[1]); } catch { throw malo(); }
  if (cab.alg !== "RS256" || typeof cab.kid !== "string") throw malo();

  let claves = await o.claves();
  let jwk = claves.find((k) => k.kid === cab.kid);
  if (!jwk) {
    const refrescar = (o.claves as { refrescar?: ObtenerClaves }).refrescar;
    if (refrescar) { claves = await refrescar(); jwk = claves.find((k) => k.kid === cab.kid); }
  }
  if (!jwk) throw malo();

  let firmaOk = false;
  try {
    firmaOk = createVerify("RSA-SHA256").update(`${partes[0]}.${partes[1]}`).verify(createPublicKey({ key: jwk, format: "jwk" }), Buffer.from(partes[2], "base64url"));
  } catch { throw malo(); }
  if (!firmaOk) throw malo();

  const aud = Array.isArray(cuerpo.aud) ? cuerpo.aud : [cuerpo.aud];
  if (cuerpo.iss !== EMISOR_APPLE || !aud.some((a) => o.audiencias.includes(a))) throw malo();
  if (typeof cuerpo.exp !== "number" || cuerpo.exp * 1000 <= o.ahoraMs) throw malo();
  if (typeof cuerpo.sub !== "string" || !cuerpo.sub) throw malo();
  return cuerpo.sub;
}
