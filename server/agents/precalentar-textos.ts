// Escribe con Claude los porqués de las parejas que el modo demo enseña a cada persona (cache/textos.json),
// para que la demo los sirva al instante. Uso: node precalentar-textos.ts [R031 R038 ...]
import { precalentarTextos } from "./index.ts";
import { gasto, hayClaude } from "./comun.ts";

if (!hayClaude()) { console.error("Hace falta ANTHROPIC_API_KEY y presupuesto."); process.exit(1); }
const ids = process.argv.slice(2);
const r = await precalentarTextos(ids.length ? ids : undefined);
console.log(`Parejas: ${r.parejas}, con porqué de Claude verificado: ${r.claude}. Gasto acumulado: ${gasto().usd.toFixed(2)} $`);
