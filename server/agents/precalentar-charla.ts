// Deja escritas por Claude (cache/charlas.json) las charlas "Antes del café" de las parejas que enseña la demo,
// para que DEMO=1 las sirva al instante y sin red. Uso: npm run precalentar:charla [R031 R038 ...]
//   Parejas: el trío de red-sembrada.json (pareja + presentaciones), la semana de R007 en cache/semana.json
//   y las que se pasen como pares de ids. Cada pareja, en los dos sentidos.
import { existsSync, readFileSync } from "node:fs";
import { dataset } from "./personas.ts";
import { gasto, hayClaude, leerJSON, rutaCache } from "./comun.ts";
import { RUTA_JSON, type RedSembrada } from "./trio-demo.ts";
import { prepararCharla, textosDe } from "./charla.ts";
import { esAnonimo, identificables } from "./anonimato.ts";

if (!hayClaude()) { console.error("Hace falta ANTHROPIC_API_KEY y presupuesto."); process.exit(1); }

const pares: [string, string][] = [];
if (existsSync(RUTA_JSON)) {
  const red = JSON.parse(readFileSync(RUTA_JSON, "utf8")) as RedSembrada;
  pares.push([red.pareja.a, red.pareja.b]);
  for (const s of red.presentaciones) pares.push([s.a_quien, s.presentado], [s.presenta, s.a_quien]);
}
const semana = leerJSON<{ propuestas?: Record<string, { a: string; b: string }[]> }>(rutaCache("semana.json"), {});
for (const p of semana.propuestas?.R007 ?? []) pares.push([p.a, p.b]);
const args = process.argv.slice(2);
for (let i = 0; i + 1 < args.length; i += 2) pares.push([args[i], args[i + 1]]);

const por = new Map(dataset().personas.map((p) => [p.id, p]));
const hechos = new Set<string>();
let claude = 0, total = 0;
for (const [a, b] of pares) for (const [x, y] of [[a, b], [b, a]]) {
  const clave = `${x}|${y}`;
  if (hechos.has(clave)) continue;
  hechos.add(clave);
  const yo = por.get(x), otro = por.get(y);
  if (!yo || !otro) { console.warn(`  ${clave}: no está en el kit`); continue; }
  const c = await prepararCharla(yo, otro, { usarClaude: true, guardar: true });
  total++;
  if (c.origen === "claude") claude++;
  const malos = textosDe(c).filter((t) => !esAnonimo(t, identificables(otro, yo)));
  console.log(`  ${clave}: ${c.origen}${malos.length ? ` (¡delata!: ${malos.join(" | ")})` : ""}`);
}
console.log(`Charlas: ${total}, de Claude: ${claude}. Gasto acumulado: ${gasto().usd.toFixed(2)} $`);
