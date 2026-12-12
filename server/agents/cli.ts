// Uso: node server/agents/cli.ts R007 [--sin-claude]
// Con --sin-claude solo enseña la preselección (no gasta nada).
import Anthropic from "@anthropic-ai/sdk";
import { cargarDataset } from "./personas.ts";
import { preseleccionar } from "./preseleccion.ts";
import { emparejar } from "./match.ts";

const [id = "R007", ...flags] = process.argv.slice(2);
const { personas, relaciones } = cargarDataset();
const quien = personas.find((p) => p.id === id);
if (!quien) { console.error(`No existe ${id} (hay ${personas.length} personas, R001-R200)`); process.exit(1); }

console.log(`\n${quien.id} ${quien.nombre} · ${quien.ciudad}\nBusca: ${quien.campos.p11_conexiones_que_buscas}\n`);
const candidatos = preseleccionar(quien, personas, relaciones);
console.log(`Preselección (${candidatos.length}):`);
for (const c of candidatos) console.log(`  ${c.persona.id} ${c.persona.nombre} (${c.puntos} pts) · ${c.pistas.join(" | ")}`);

if (flags.includes("--sin-claude")) process.exit(0);

try {
  const matches = await emparejar(quien, candidatos);
  console.log(`\nTop ${matches.length} de Claude:`);
  for (const m of matches) {
    const p = personas.find((x) => x.id === m.persona_id)!;
    console.log(`\n→ ${p.id} ${p.nombre} · ${p.campos.rol_actual} ${m.verificada ? "[citas verificadas]" : "[OJO: alguna cita no está en la ficha]"}`);
    console.log(`  Por qué: ${m.porque}`);
    for (const c of m.citas) console.log(`    ${c.valida ? "✓" : "✗"} ${c.persona_id}.${c.campo}: "${c.texto}"`);
    console.log(`  Primera pregunta: ${m.primera_pregunta}`);
    console.log(`  Su regla: ${m.como_respeta_su_regla}`);
  }
} catch (e) {
  if (e instanceof Anthropic.AuthenticationError) console.error("\nFalta la clave de Claude: ant auth login o ANTHROPIC_API_KEY");
  else if (e instanceof Anthropic.RateLimitError) console.error("\nLímite de uso de la API, prueba en un minuto");
  else if (e instanceof Anthropic.APIError) console.error(`\nError de la API ${e.status}: ${e.message}`);
  else console.error(`\n${(e as Error).message}`);
  process.exit(1);
}
