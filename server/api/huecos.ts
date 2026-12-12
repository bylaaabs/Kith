// Disponibilidad por franjas y la hora que propone Kith al hacer match.
// Franja = "<lab|fin>-<manana|comida|tarde>": entre semana o fin de semana × 9-12 / 13-16 / 17-20 (hora de Madrid).

export const DIAS = ["lab", "fin"] as const;
export const FRANJAS = { manana: [10, 0], comida: [13, 30], tarde: [18, 0] } as const; // hora que se propone en cada franja
export const HUECOS = DIAS.flatMap((d) => Object.keys(FRANJAS).map((f) => `${d}-${f}`));

const ZONA = "Europe/Madrid";

export function normalizarDisponibilidad(x: unknown): string[] {
  if (!Array.isArray(x)) return [];
  const pedidos = new Set(x.map(String));
  return HUECOS.filter((h) => pedidos.has(h));
}

// Personas del kit: 2-4 franjas fijas por su id (siempre alguna entre semana).
export function disponibilidadPorDefecto(id: string): string[] {
  let h = 2166136261;
  for (const c of id) h = Math.imul(h ^ c.charCodeAt(0), 16777619) >>> 0;
  const elegidos = HUECOS.filter((_, i) => (h >>> (i * 3)) % 3 === 0);
  const lab = HUECOS[h % 3];
  return normalizarDisponibilidad([...elegidos, lab, ...(elegidos.length < 2 ? [HUECOS[3 + ((h >>> 5) % 3)]] : [])]);
}

// Desfase de Madrid respecto a UTC en ese instante, en minutos.
function desfaseMin(ms: number): number {
  const parte = new Intl.DateTimeFormat("en-US", { timeZone: ZONA, timeZoneName: "longOffset" })
    .formatToParts(ms).find((p) => p.type === "timeZoneName")?.value ?? "GMT";
  const m = parte.match(/GMT([+-])(\d{2}):?(\d{2})?/);
  return m ? (m[1] === "-" ? -1 : 1) * (Number(m[2]) * 60 + Number(m[3] ?? 0)) : 0;
}

function diaEnMadrid(ms: number): { y: number; m: number; d: number } {
  const p = Object.fromEntries(new Intl.DateTimeFormat("en-CA", { timeZone: ZONA, year: "numeric", month: "2-digit", day: "2-digit" })
    .formatToParts(ms).map((x) => [x.type, x.value]));
  return { y: Number(p.year), m: Number(p.month) - 1, d: Number(p.day) };
}

// Instante UTC de una hora local de Madrid.
export function enMadrid(y: number, m: number, d: number, h: number, min: number): number {
  const guess = Date.UTC(y, m, d, h, min);
  const t = guess - desfaseMin(guess) * 60000;
  return guess - desfaseMin(t) * 60000;
}

function candidatos(huecos: Set<string>, ahora: number, dias = 7): number[] {
  const hoy = diaEnMadrid(ahora);
  const out: number[] = [];
  for (let i = 0; i <= dias; i++) {
    const fecha = new Date(Date.UTC(hoy.y, hoy.m, hoy.d + i));
    const tipo = [0, 6].includes(fecha.getUTCDay()) ? "fin" : "lab";
    for (const [franja, [h, min]] of Object.entries(FRANJAS)) {
      if (!huecos.has(`${tipo}-${franja}`)) continue;
      const t = enMadrid(fecha.getUTCFullYear(), fecha.getUTCMonth(), fecha.getUTCDate(), h, min);
      if (t >= ahora + 3600000) out.push(t);
    }
  }
  return out;
}

// Primera franja común en los próximos 7 días; si no hay, cualquiera de las dos; si no, mañana a las 18:00.
export function horaParaQuedada(a: string[], b: string[], ahora: number): { hora: string; comun: boolean } {
  const setB = new Set(b);
  const comun = candidatos(new Set(a.filter((x) => setB.has(x))), ahora)[0];
  if (comun !== undefined) return { hora: new Date(comun).toISOString(), comun: true };
  const alguna = candidatos(new Set([...a, ...b]), ahora)[0];
  if (alguna !== undefined) return { hora: new Date(alguna).toISOString(), comun: false };
  const hoy = diaEnMadrid(ahora);
  return { hora: new Date(enMadrid(hoy.y, hoy.m, hoy.d + 1, 18, 0)).toISOString(), comun: false };
}

// Ventanas de las franjas, en minutos desde medianoche (hora de Madrid): 9-12, 13-16 y 17-20.
const VENTANAS_MIN: [number, number][] = [[9 * 60, 12 * 60], [13 * 60, 16 * 60], [17 * 60, 20 * 60]];
const MAX_DIAS_ADELANTE = 30;

// Una hora que se puede proponer para una quedada: ISO 8601, en el futuro, dentro de 30 días y dentro de una franja.
export function horaValida(iso: unknown, ahora: number): boolean {
  if (typeof iso !== "string" || iso.length > 40 || !/^\d{4}-\d{2}-\d{2}T/.test(iso)) return false;
  const t = Date.parse(iso);
  if (!Number.isFinite(t) || t < ahora || t > ahora + MAX_DIAS_ADELANTE * 86_400_000) return false;
  const p = Object.fromEntries(new Intl.DateTimeFormat("en-GB", { timeZone: ZONA, hour: "2-digit", minute: "2-digit", hourCycle: "h23" })
    .formatToParts(t).map((x) => [x.type, x.value]));
  const min = Number(p.hour) * 60 + Number(p.minute);
  return VENTANAS_MIN.some(([desde, hasta]) => min >= desde && min < hasta);
}

// Horas que la app ofrece al cambiar sitio u hora: las franjas de los dos en los próximos `dias` días, en orden.
// `comun` marca las que les van bien a los dos. Si ninguno ha dicho nada, todas las franjas.
export function huecosDelPar(a: string[], b: string[], ahora: number, dias = 14): { hora: string; comun: boolean }[] {
  const setB = new Set(b);
  const comunes = new Set(candidatos(new Set(a.filter((x) => setB.has(x))), ahora, dias));
  const union = new Set([...a, ...b]);
  const todos = candidatos(union.size ? union : new Set(HUECOS), ahora, dias);
  return todos.map((t) => ({ hora: new Date(t).toISOString(), comun: comunes.has(t) }));
}
