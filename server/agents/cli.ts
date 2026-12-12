// Uso: node cli.ts R007 [--sin-claude]
// Enseña las etiquetas, los mejores candidatos en los dos sentidos y las propuestas para esa persona.
// Con --sin-claude (o sin clave, o DEMO=1) todo sale de reglas, plantillas y caché: no gasta nada.
import Anthropic from "@anthropic-ai/sdk";
import { dataset } from "./personas.ts";
import { etiquetasRapidas, nombreEtiqueta } from "./etiquetas.ts";
import { crearComunidad, mutuo, CONFIG, type Par } from "./puntuacion.ts";
import { proponerPara, proponerSemana } from "./index.ts";
import { hayClaude } from "./comun.ts";

const [id = "R007", ...flags] = process.argv.slice(2);
const usarClaude = hayClaude() && !flags.includes("--sin-claude");
const { personas, relaciones } = dataset();
const quien = personas.find((p) => p.id === id);
if (!quien) { console.error(`No existe ${id} (hay ${personas.length} personas, R001-R200)`); process.exit(1); }

const et = etiquetasRapidas(quien);
const lista = (xs: typeof et.busca) => xs.map((i) => `${nombreEtiqueta(i.etiqueta)} (${i.prioridad})`).join(", ");
console.log(`\n${quien.id} · ${quien.campos.rol_actual} · ${quien.seniority} · ${quien.ciudad}   [etiquetas: ${et.fuente}]`);
console.log(`Busca:  ${lista(et.busca)}`);
console.log(`Ofrece: ${lista(et.ofrece)}`);

const com = crearComunidad(personas.map((p) => ({ persona: p, et: etiquetasRapidas(p) })), relaciones);
const yo = com.perfiles.get(id)!;
const pares = personas.map((p) => mutuo(yo, com.perfiles.get(p.id)!, com)).filter((p): p is Par => !!p);
const validos = pares.filter((p) => p.pasa).sort((x, y) => y.h - x.h);
console.log(`\nPares con los dos lados ≥ τ=${CONFIG.tau}: ${validos.length} de ${pares.length} (descartados los que ya se conocen)`);
for (const p of validos.slice(0, 6)) console.log(`  ${p.b} · ${com.perfiles.get(p.b)!.persona.campos.rol_actual.slice(0, 40).padEnd(40)} para ti ${p.sa.toFixed(2)} · para el otro ${p.sb.toFixed(2)} · conjunto ${p.h.toFixed(2)}`);

try {
  const semana = (await proponerSemana([id], { usarClaude: false })).get(id) ?? [];
  const props = usarClaude ? await proponerPara(id, { usarClaude: true }) : semana;
  console.log(`\nPropuestas ${usarClaude ? "con Claude (ahora)" : "de la semana (reparto, sin IA)"}: ${props.length}${props.length ? "" : " (esta semana nadie te aporta de verdad)"}`);
  for (const p of props) {
    console.log(`\n→ ${p.b} · conjunto ${p.puntuacion} [${p.fuente}${p.verificada ? ", verificada" : `, NO verificada: ${p.fallos?.join("; ")}`}]`);
    console.log(`  Para ti:      ${p.porque_para_a}`);
    console.log(`  Para el otro: ${p.porque_para_b}`);
    console.log(`  Pregunta:     ${p.pregunta}`);
    for (const c of p.citas) console.log(`    ${c.valida ? "✓" : "✗"} ${c.persona_id}.${c.campo}: "${c.texto}"`);
  }
} catch (e) {
  if (e instanceof Anthropic.AuthenticationError) console.error("\nFalta la clave de Claude: ANTHROPIC_API_KEY (o usa --sin-claude)");
  else if (e instanceof Anthropic.RateLimitError) console.error("\nLímite de uso de la API, prueba en un minuto");
  else if (e instanceof Anthropic.APIError) console.error(`\nError de la API ${e.status}: ${e.message}`);
  else console.error(`\n${(e as Error).message}`);
  process.exit(1);
}
