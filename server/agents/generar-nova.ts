// Estructura con el agente de Nova lo que busca cada persona del kit y lo guarda en cache/nova-criterios.json.
// Solo agent_search_criteria (~4-24 s): no ejecuta búsquedas ni gasta créditos de contacto.
// Requiere sesión de Nova (node server/nova/login.ts). Reanuda: salta a quien ya tiene criterios de Nova.
//   node generar-nova.ts            # todas
//   node generar-nova.ts R001 R004  # solo esas
//   NOVA_PARALELO=4 node generar-nova.ts
import { dataset } from "./personas.ts";
import { criteriosDesdeNova, guardarCriterios, tablaCriterios } from "./nova.ts";

const ids = process.argv.slice(2);
const personas = dataset().personas.filter((p) => (ids.length ? ids.includes(p.id) : true));
const pendientes = personas.filter((p) => tablaCriterios()[p.id]?.fuente !== "nova" && p.campos.p11_conexiones_que_buscas?.trim());
const N = Number(process.env.NOVA_PARALELO ?? 3);
console.log(`${pendientes.length} personas pendientes (de ${personas.length}), de ${N} en ${N}`);

let hechas = 0, fallos = 0;
const t0 = Date.now();
for (let i = 0; i < pendientes.length; i += N) {
  await Promise.all(pendientes.slice(i, i + N).map(async (p) => {
    try {
      const c = await criteriosDesdeNova(p.campos.p11_conexiones_que_buscas);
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
