// Estructura con el agente de Nova lo que busca cada persona del kit y lo guarda en cache/nova-criterios.json.
// Solo agent_search_criteria (~4-24 s): no ejecuta búsquedas ni gasta créditos de contacto.
// Requiere sesión de Nova (node server/nova/login.ts). Reanuda: salta a quien ya tiene criterios de Nova.
//   node generar-nova.ts            # todas
//   node generar-nova.ts R001 R004  # solo esas
//   NOVA_PARALELO=4 node generar-nova.ts
import { dataset } from "./personas.ts";
import { criteriosDesdeNova, guardarCriterios, tablaCriterios } from "./nova.ts";
import { conectar } from "../nova/cliente.ts";
import { proponerSemana, semanaISO } from "./index.ts";
import { escribirJSON, rutaCache } from "./comun.ts";

// Primero la sesión: si no hay token, abre el navegador para pulsar "Permitir" (una vez por máquina).
try {
  const c = await conectar({ interactivo: true });
  await c.close();
} catch (e) {
  console.error(`No hay sesión con Nova Recruiter: ${(e as Error).message}`);
  console.error("Si sale access_denied, esa cuenta no tiene acceso al MCP (las cuentas de prueba no lo traen).");
  process.exit(1);
}

const ids = process.argv.slice(2);
const personas = dataset().personas.filter((p) => (ids.length ? ids.includes(p.id) : true));
const pendientes = personas.filter((p) => tablaCriterios()[p.id]?.fuente !== "nova" && p.campos.p11_conexiones_que_buscas?.trim());
const N = Number(process.env.NOVA_PARALELO ?? 3);
console.log(`${pendientes.length} personas pendientes (de ${personas.length}), de ${N} en ${N}`);

let hechas = 0, fallos = 0, vacias = 0;
const t0 = Date.now();
for (let i = 0; i < pendientes.length; i += N) {
  await Promise.all(pendientes.slice(i, i + N).map(async (p) => {
    try {
      const c = await criteriosDesdeNova(p.campos.p11_conexiones_que_buscas);
      if (!c.roles.length && !c.ubicaciones.length && !c.sectores.length) vacias++;
      guardarCriterios(p.id, c);
      hechas++;
      console.log(`${p.id} ok · roles ${c.roles.slice(0, 3).join(", ") || "-"} · ${c.ubicaciones.slice(0, 2).join(", ") || "-"}`);
    } catch (e) {
      fallos++;
      console.error(`${p.id} falló: ${(e as Error).message.slice(0, 160)}`);
    }
  }));
}
console.log(`Hechas ${hechas}, fallos ${fallos}, ${((Date.now() - t0) / 1000).toFixed(0)} s`);
const total = Object.values(tablaCriterios()).filter((c) => c.fuente === "nova").length;
console.log(`cache/nova-criterios.json: ${total} personas con criterios de Nova.`);

// La semana del modo demo se recalcula con los criterios nuevos. Sin Claude: no gasta créditos
// ni toca las etiquetas ni los porqués que ya hizo Claude (se reutilizan de cache/textos.json).
const semana = await proponerSemana(undefined, { usarClaude: false, sinCache: true });
const lista = [...semana.values()];
escribirJSON(rutaCache("semana.json"), { semana: semanaISO(), generado: new Date().toISOString(), fuente: "plantilla", propuestas: Object.fromEntries(semana) });
console.log(`cache/semana.json: ${lista.flat().length / 2} parejas, ${lista.filter((l) => !l.length).length} personas sin propuesta.`);
console.log("Siguiente: npm run bench y commit de server/agents/cache/ y server/agents/bench/.");
if (vacias > hechas / 2) console.error(`OJO: ${vacias} de ${hechas} sin roles, ubicación ni sector. Nova ha cambiado la forma de la respuesta: mira estado/nova-crudo.json y ajusta normalizarCriterios() en nova.ts.`);
if (fallos) process.exit(1);
