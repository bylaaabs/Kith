// Límite de ritmo en memoria (ventana deslizante) por IP y por usuario.
// Configurable con variables de entorno KITH_LIMITE_*; en los tests está apagado salvo que se pida con la opción `limites`.
import { isIP } from "node:net";

export type ConfigLimites = {
  altasIpHora: number;        // POST /api/alta por IP (alto: en un evento todos comparten la wifi; en demo no se aplica)
  altasGlobalHora: number;    // altas de todo el mundo: tope para que un ataque con muchas IP no vacíe los créditos
  demoIpHora: number;         // POST /api/demo/entrar por IP
  perfilHora: number;         // POST /api/perfil por usuario
  entrevistaHora: number;     // entrevistas NUEVAS (historial vacío) por usuario
  turnosHora: number;         // turnos de entrevista por usuario
  propuestasHora: number;     // GET /api/propuestas y /api/eventos/:id/sala por usuario
  agitarHora: number;         // POST /api/eventos/:id/agitar por usuario
  parejaHora: number;         // POST /api/demo/pareja por usuario
  usuarioMin: number;         // tope general por usuario
  ipMin: number;              // tope general por IP (alto: en una sala todos comparten la misma wifi)
};

const POR_DEFECTO: ConfigLimites = {
  altasIpHora: 200, altasGlobalHora: 300, demoIpHora: 60, perfilHora: 6, entrevistaHora: 6, turnosHora: 80,
  propuestasHora: 60, agitarHora: 30, parejaHora: 20, usuarioMin: 240, ipMin: 900,
};
const ENV: Record<keyof ConfigLimites, string> = {
  altasIpHora: "KITH_LIMITE_ALTAS_IP_HORA", altasGlobalHora: "KITH_LIMITE_ALTAS_GLOBAL_HORA", demoIpHora: "KITH_LIMITE_DEMO_IP_HORA",
  perfilHora: "KITH_LIMITE_PERFIL_HORA", entrevistaHora: "KITH_LIMITE_ENTREVISTA_HORA", turnosHora: "KITH_LIMITE_TURNOS_HORA",
  propuestasHora: "KITH_LIMITE_PROPUESTAS_HORA", agitarHora: "KITH_LIMITE_AGITAR_HORA", parejaHora: "KITH_LIMITE_PAREJA_HORA",
  usuarioMin: "KITH_LIMITE_USUARIO_MIN", ipMin: "KITH_LIMITE_IP_MIN",
};

export function configLimites(sobre: Partial<ConfigLimites> = {}, env: NodeJS.ProcessEnv = process.env): ConfigLimites {
  const cfg = { ...POR_DEFECTO };
  for (const k of Object.keys(cfg) as (keyof ConfigLimites)[]) {
    const e = Number(env[ENV[k]]);
    if (env[ENV[k]] !== undefined && Number.isFinite(e) && e > 0) cfg[k] = e;
    if (sobre[k] !== undefined) cfg[k] = sobre[k]!;
  }
  return cfg;
}

const HORA = 3_600_000, MINUTO = 60_000;
const LOCAL = new Set(["127.0.0.1", "::1", "::ffff:127.0.0.1"]);

// En Docker el nginx llega desde la red privada del contenedor (172.x), no desde 127.0.0.1.
// KITH_PROXY_RED_PRIVADA=1 se fía también de esas direcciones: solo si el puerto no está publicado fuera de esa red.
const PRIVADA = /^(::ffff:)?(10\.|192\.168\.|172\.(1[6-9]|2\d|3[01])\.)/;
const esProxy = (remota: string) => LOCAL.has(remota) || (process.env.KITH_PROXY_RED_PRIVADA === "1" && PRIVADA.test(remota));

/** IP del cliente. Las cabeceras del proxy solo se creen si la conexión llega del proxy (nginx / túnel). */
export function ipDe(remota: string, cabeceras: Record<string, unknown>): string {
  if (!esProxy(remota)) return remota;
  const una = (v: unknown) => (Array.isArray(v) ? v[0] : v);
  const cf = String(una(cabeceras["cf-connecting-ip"]) ?? "").trim();
  if (cf && isIP(cf)) return cf;
  const xff = String(una(cabeceras["x-forwarded-for"]) ?? "").split(",")[0].trim();
  if (xff && isIP(xff)) return xff;
  return remota;
}

export function textoEspera(ms: number): string {
  const s = Math.max(1, Math.ceil(ms / 1000));
  if (s < 90) return `${s} segundos`;
  const m = Math.ceil(s / 60);
  if (m < 90) return `${m} minutos`;
  const h = Math.ceil(m / 60);
  return `${h} horas`;
}

export type Veredicto = { ok: true } | { ok: false; esperaMs: number };

export function crearLimites(cfg: ConfigLimites, ahora: () => number) {
  const huellas = new Map<string, number[]>();
  const MAX_CLAVES = 50_000;

  function purgar(t: number) {
    for (const [k, v] of huellas) if (!v.length || t - v[v.length - 1] > HORA * 2) huellas.delete(k);
  }
  /** Cuenta un uso y dice si cabe. Un uso rechazado no cuenta. */
  function consumir(clave: string, max: number, ventanaMs: number): Veredicto {
    const t = ahora();
    if (huellas.size > MAX_CLAVES) purgar(t);
    const usos = (huellas.get(clave) ?? []).filter((x) => t - x < ventanaMs);
    if (usos.length >= max) {
      huellas.set(clave, usos);
      return { ok: false, esperaMs: usos[0] + ventanaMs - t };
    }
    usos.push(t);
    huellas.set(clave, usos);
    return { ok: true };
  }
  return {
    cfg,
    hora: (clave: string, max: number) => consumir(clave, max, HORA),
    minuto: (clave: string, max: number) => consumir(clave, max, MINUTO),
  };
}
export type Limites = ReturnType<typeof crearLimites>;
