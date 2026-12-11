// Uso: node server/nova/buscar-cli.ts "head of product en Barcelona que haya contratado PMs"
//  o:  node server/nova/buscar-cli.ts R007   (usa lo que busca esa persona del dataset, P11)
import { conectar } from "./cliente.ts";
import { buscarFuera } from "./buscar.ts";

let peticion = process.argv.slice(2).join(" ").trim();
if (/^R\d{3}$/.test(peticion)) {
  const { cargarDataset } = await import("../agents/personas.ts");
  const p = cargarDataset().personas.find((x) => x.id === peticion);
  if (!p) { console.error(`No existe ${peticion}`); process.exit(1); }
  console.log(`${p.id} ${p.nombre} (${p.ciudad}) busca: ${p.campos.p11_conexiones_que_buscas}`);
  peticion = `${p.campos.p11_conexiones_que_buscas} (en ${p.ciudad} o cerca)`;
}
if (!peticion) { console.error('Uso: node buscar-cli.ts "qué buscas" | R007'); process.exit(1); }

try {
  const cliente = await conectar();
  const t0 = Date.now();
  const r = await buscarFuera(cliente, peticion);
  console.log(`\nBúsqueda ${r.searchId} "${r.titulo}": ${r.total} perfiles en Nova (${((Date.now() - t0) / 1000).toFixed(1)} s)\n`);
  for (const p of r.perfiles) {
    console.log(`→ ${p.nombre} · ${p.cargo}${p.empresa ? ` en ${p.empresa}` : ""} · ${p.ciudad} · ${p.anos ?? "?"} años · encaje ${p.encaje ?? "?"} %`);
    if (p.titular) console.log(`  "${p.titular}"`);
  }
  await cliente.close();
} catch (e) {
  console.error(`\n${(e as Error).message}`);
  process.exit(1);
}
