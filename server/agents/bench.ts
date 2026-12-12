// Banco de pruebas (#33): 4 motores sobre las 200 personas del kit, sin IA y reproducible (semilla fija).
// Uso: node bench.ts   -> escribe bench/resultados.md, bench/pares-ciegos.{json,md} y bench/clave.json
import { writeFileSync, mkdirSync } from "node:fs";
import { fileURLToPath } from "node:url";
import path from "node:path";
import { dataset, type Persona } from "./personas.ts";
import { etiquetasRapidas } from "./etiquetas.ts";
import { crearComunidad, mutuo, todosLosPares, CONFIG, type Par } from "./puntuacion.ts";
import { repartir } from "./reparto.ts";
import { identificables } from "./match.ts";

const DIR = path.join(path.dirname(fileURLToPath(import.meta.url)), "bench");
mkdirSync(DIR, { recursive: true });

function azar(semilla: number) {
  return () => {
    semilla = (semilla + 0x6d2b79f5) | 0;
    let t = Math.imul(semilla ^ (semilla >>> 15), 1 | semilla);
    t = (t + Math.imul(t ^ (t >>> 7), 61 | t)) ^ t;
    return ((t ^ (t >>> 14)) >>> 0) / 4294967296;
  };
}
const barajar = <T,>(xs: T[], r: () => number) => {
  const a = [...xs];
  for (let i = a.length - 1; i > 0; i--) { const j = Math.floor(r() * (i + 1)); [a[i], a[j]] = [a[j], a[i]]; }
  return a;
};

const { personas, relaciones } = dataset();
const com = crearComunidad(personas.map((p) => ({ persona: p, et: etiquetasRapidas(p) })), relaciones);
const ids = personas.map((p) => p.id);
const perfil = (id: string) => com.perfiles.get(id)!;

// Todos los pares (también los que no pasan τ) para poder medir a los motores que no lo respetan.
const parDe = new Map<string, Par>();
for (const a of ids) for (const b of ids) {
  if (a >= b) continue;
  const p = mutuo(perfil(a), perfil(b), com);
  if (p) parDe.set(`${a}|${b}`, p);
}
const par = (a: string, b: string): Par | undefined => {
  const p = parDe.get(a < b ? `${a}|${b}` : `${b}|${a}`);
  return p && (p.a === a ? p : { ...p, a: p.b, b: p.a, sa: p.sb, sb: p.sa, va: p.vb, vb: p.va });
};

// Cada motor devuelve propuestas dirigidas: a quién se le propone (a) conocer a quién (b).
type Dirigida = { a: string; b: string };
const MOTORES: Record<string, () => Dirigida[]> = {
  aleatorio: () => {
    const r = azar(7);
    return ids.flatMap((a) => barajar(ids.filter((b) => b !== a && par(a, b)), r).slice(0, 3).map((b) => ({ a, b })));
  },
  un_lado: () => ids.flatMap((a) => ids.filter((b) => b !== a && par(a, b)).sort((x, y) => par(a, y)!.sa - par(a, x)!.sa).slice(0, 3).map((b) => ({ a, b }))),
  voraz_dos_lados: () => ids.flatMap((a) => ids.filter((b) => b !== a && par(a, b)).sort((x, y) => par(a, y)!.h - par(a, x)!.h).slice(0, 3).map((b) => ({ a, b }))),
  nuestro: () => {
    const rep = repartir(todosLosPares(com), ids);
    return [...rep.porPersona].flatMap(([a, lista]) => lista.map((p) => ({ a, b: p.a === a ? p.b : p.a })));
  },
};

function gini(xs: number[]) {
  const s = [...xs].sort((a, b) => a - b), n = s.length, total = s.reduce((a, b) => a + b, 0);
  if (!total) return 0;
  return s.reduce((acc, x, i) => acc + (2 * (i + 1) - n - 1) * x, 0) / (n * total);
}

type Fila = { motor: string; propuestas: number; dosLados: number; peorLado: number; cobertura: number; coberturaUtil: number; gini: number; maxRecibe: number };
const filas: Fila[] = [];
const muestras: Record<string, Dirigida[]> = {};
for (const [motor, f] of Object.entries(MOTORES)) {
  const props = f();
  const pares = props.map((d) => par(d.a, d.b)!);
  const ok = pares.filter((p) => Math.min(p.sa, p.sb) >= CONFIG.tau);
  const recibe = new Map(ids.map((id) => [id, 0]));
  for (const d of props) recibe.set(d.b, recibe.get(d.b)! + 1);
  const conAlguna = new Set(props.map((d) => d.a));
  const conUtil = new Set(props.filter((d) => { const p = par(d.a, d.b)!; return Math.min(p.sa, p.sb) >= CONFIG.tau; }).map((d) => d.a));
  filas.push({
    motor, propuestas: props.length,
    dosLados: ok.length / props.length,
    peorLado: pares.reduce((s, p) => s + Math.min(p.sa, p.sb), 0) / pares.length,
    cobertura: conAlguna.size / ids.length,
    coberturaUtil: conUtil.size / ids.length,
    gini: gini([...recibe.values()]),
    maxRecibe: Math.max(...recibe.values()),
  });
  muestras[motor] = barajar(props, azar(motor.length * 31)).slice(0, 30);
}

// --- Export a ciegas: 30 pares por motor, barajados, sin nombres ni empresas -----------------
function limpiar(texto: string, p: Persona) {
  let t = texto;
  for (const x of identificables(p)) t = t.replace(new RegExp(x.replace(/[.*+?^${}()|[\]\\]/g, "\\$&"), "gi"), "[…]");
  return t;
}
const ficha = (p: Persona) => ({
  rol: limpiar(p.campos.rol_actual, p), nivel: p.seniority, ciudad: p.ciudad, sector: p.sector,
  busca: limpiar(p.campos.p11_conexiones_que_buscas, p), reto: limpiar(p.campos.p09_reto_profesional, p),
  ofrece: limpiar([p.campos.p22_puede_ayudar, p.campos.p22_tema_mentoria].filter(Boolean).join(". "), p),
});
const ciegos = barajar(Object.entries(muestras).flatMap(([motor, ds]) => ds.map((d) => ({ motor, d }))), azar(2026));
const clave: Record<string, string> = {};
const pares = ciegos.map(({ motor, d }, i) => {
  const codigo = `X${String(i + 1).padStart(3, "0")}`;
  clave[codigo] = motor;
  return { codigo, A: ficha(perfil(d.a).persona), B: ficha(perfil(d.b).persona) };
});
writeFileSync(path.join(DIR, "pares-ciegos.json"), JSON.stringify(pares, null, 1) + "\n");
writeFileSync(path.join(DIR, "clave.json"), JSON.stringify(clave, null, 1) + "\n");
const md = pares.map((x) => `## ${x.codigo}\n\n**A** · ${x.A.rol} · ${x.A.nivel} · ${x.A.ciudad} · ${x.A.sector}\n- Busca: ${x.A.busca}\n- Reto: ${x.A.reto}\n- Ofrece: ${x.A.ofrece}\n\n**B** · ${x.B.rol} · ${x.B.nivel} · ${x.B.ciudad} · ${x.B.sector}\n- Busca: ${x.B.busca}\n- Reto: ${x.B.reto}\n- Ofrece: ${x.B.ofrece}\n\n¿Gana A? ☐ sí ☐ no · ¿Gana B? ☐ sí ☐ no\n`).join("\n");
writeFileSync(path.join(DIR, "pares-ciegos.md"), `# Valoración a ciegas (${pares.length} pares)\n\nNo mires bench/clave.json hasta terminar. Para cada par: ¿gana A? ¿gana B?\n\n${md}`);

// --- Resultados --------------------------------------------------------------------------------
const pct = (x: number) => `${Math.round(x * 100)} %`;
const tabla = [
  "| Motor | Propuestas | Dos lados ≥ τ | Lado peor (media) | Cobertura | Cobertura útil | Gini recibidas | Máx. recibidas |",
  "|---|---|---|---|---|---|---|---|",
  ...filas.map((f) => `| ${f.motor} | ${f.propuestas} | ${pct(f.dosLados)} | ${f.peorLado.toFixed(2)} | ${pct(f.cobertura)} | ${pct(f.coberturaUtil)} | ${f.gini.toFixed(2)} | ${f.maxRecibe} |`),
].join("\n");
const fuente = [...com.perfiles.values()].some((p) => p.et.fuente === "claude") ? "Claude (caché)" : "reglas (sin IA)";
writeFileSync(path.join(DIR, "resultados.md"), `# Banco de pruebas del motor (#33)

Generado con \`node bench.ts\` · ${personas.length} personas del kit · etiquetas: ${fuente} · τ = ${CONFIG.tau} · capacidad ${CONFIG.capacidad}/semana.

${tabla}

- **Dos lados ≥ τ**: % de propuestas en las que los dos ganan algo (min(s(A←B), s(B←A)) ≥ τ).
- **Lado peor**: media de min(s(A←B), s(B←A)); mide si el que menos gana gana algo.
- **Cobertura**: % de personas con al menos una propuesta; **útil**: con al menos una que pase τ.
- **Gini / máx. recibidas**: cuántas veces se propone a cada persona como "el otro". Alto = unos pocos acaparan.

Motores: **aleatorio** (3 al azar entre los que no se conocen); **un_lado** (las 3 que más cubren lo que busca A, como un buscador); **voraz_dos_lados** (las 3 con más media armónica para A, sin límite para el otro); **nuestro** (media armónica con mínimo τ por lado, rondas de emparejamiento, máx. ${CONFIG.capacidad} por persona y menos capacidad para los más demandados).

Ojo: las métricas usan la misma puntuación que optimiza nuestro motor, así que "dos lados" favorece por construcción a los que usan la puntuación. Por eso está la valoración a ciegas: \`bench/pares-ciegos.md\` tiene ${pares.length} pares (30 por motor, barajados y sin nombres ni empresas); la clave está en \`bench/clave.json\`.
`);
console.log(tabla);
