// Deja en estado/nova-pool.json los candidatos de unas búsquedas típicas de la demo, para no depender
// de los 45-100 s de Nova en directo. Requiere sesión de Nova (node server/nova/login.ts).
//   node server/agents/precalentar-nova.ts                 # las búsquedas de abajo
//   node server/agents/precalentar-nova.ts "otra búsqueda" # las que le pases
// Buscar no gasta créditos de contacto; cada búsqueda cuenta como una ejecución en Nova.
import { candidatosNova, poolNova } from "./nova-pool.ts";
import { hayNova } from "./nova.ts";

const TIPICAS = [
  "Product manager o head of product en una fintech en Madrid o Barcelona que haya pasado de consultoría a producto",
  "Inversor o business angel en etapa semilla en España que conozca startups de IA",
  "Responsable de talento o recursos humanos en una tecnológica en Madrid que contrate perfiles de producto e ingeniería",
];

if (!hayNova()) {
  console.error("Sin sesión de Nova (o DEMO=1): ejecuta `node server/nova/login.ts` primero.");
  process.exit(1);
}
// Rescate: `--rescatar 3650 "texto de la búsqueda"` mete en el pool los resultados de una búsqueda que Nova
// ya terminó (útil si search_execute dio timeout), sin gastar otra ejecución.
if (process.argv[2] === "--rescatar") {
  const { conectar } = await import("../nova/cliente.ts");
  const { recogerBusqueda } = await import("../nova/buscar.ts");
  const { guardarEnPool } = await import("./nova-pool.ts");
  const cliente = await conectar();
  const r = await recogerBusqueda(cliente, Number(process.argv[3]));
  guardarEnPool(process.argv[4] ?? `búsqueda ${r.searchId}`, r.perfiles.map((n) => ({ profileId: n.profileId, nombre: n.nombre, cargo: n.cargo, empresa: n.empresa, ciudad: n.ciudad, anos: n.anos, carrera: n.carrera, encaje: n.encaje, url: n.url })));
  console.log(`Búsqueda ${r.searchId}: ${r.perfiles.length} candidatos al pool (${poolNova().length} en total).`);
  await cliente.close();
  process.exit(0);
}
const consultas = process.argv.slice(2).length ? process.argv.slice(2) : TIPICAS;
const t0 = Date.now();
const antes = poolNova().length;
// De una en una: en paralelo el staging de Nova se satura y da timeouts.
for (const c of consultas) {
  const t = Date.now();
  const r = await candidatosNova(c);
  console.log(`${r.length ? "ok" : "sin resultados"} ${((Date.now() - t) / 1000).toFixed(0)} s · ${r.length} candidatos · ${c.slice(0, 70)}`);
}
console.log(`Pool: ${antes} -> ${poolNova().length} personas de Nova (${((Date.now() - t0) / 1000).toFixed(0)} s).`);
