// Mide la calidad del emparejamiento SIN clave de Claude (modo reglas) con el banco de casos-reglas.ts.
// Uso: cd server/agents && node bench/medir-reglas.ts   (o --nova para sumar el pool sintético de Nova)
import { mkdtempSync } from "node:fs";
import { tmpdir } from "node:os";
import path from "node:path";
import { dataset } from "../personas.ts";
import { proponerPara } from "../index.ts";
import { perfilDeCandidato } from "../nova-pool.ts";
import { normalizarTexto } from "../etiquetas.ts";
import { CASOS, NOVA_PRUEBA, type Caso } from "./casos-reglas.ts";

process.env.DEMO = "1";
process.env.KITH_NOVA = "0";
process.env.KITH_ESTADO_DIR ??= mkdtempSync(path.join(tmpdir(), "kith-medir-"));

const { personas } = dataset();
const textoDe = new Map(personas.map((p) => [p.id, normalizarTexto([p.campos.rol_actual, ...p.historial.map((h) => h.puesto), p.sector, p.campos.p22_tema_mentoria].filter(Boolean).join(" · "))]));
const novaPerfiles = NOVA_PRUEBA.map(perfilDeCandidato);
// Como los pasa el servidor al motor: PerfilTexto (rol, no puesto).
const novaExtra = novaPerfiles.map((n) => ({ ...n, rol: n.puesto }));
for (const n of novaPerfiles) textoDe.set(n.id, normalizarTexto(`${n.puesto} ${n.sector}`));
const rolDe = (id: string) => personas.find((p) => p.id === id)?.campos.rol_actual ?? novaPerfiles.find((n) => n.id === id)?.puesto ?? id;

export type Medida = { caso: Caso; top: { id: string; rol: string; bueno: boolean; absurdo: boolean }[]; aciertos: number; absurdos: number; posibles: number };

export async function medir(conNova: boolean): Promise<Medida[]> {
  const out: Medida[] = [];
  for (const caso of CASOS) {
    const extra = conNova ? [caso.perfil, ...novaExtra] : [caso.perfil];
    const props = await proponerPara(caso.perfil.id, { extra, cuantas: 3, usarClaude: false, sinCache: true });
    const top = props.map((p) => {
      const t = textoDe.get(p.b) ?? "";
      const bueno = caso.bueno.test(t);
      return { id: p.b, rol: rolDe(p.b), bueno, absurdo: !bueno && caso.absurdo.test(t) };
    });
    // Cuántas personas buenas existen en el pool (techo del acierto).
    const posibles = [...textoDe.entries()].filter(([id, t]) => (conNova || !id.startsWith("NV-")) && caso.bueno.test(t)).length;
    out.push({ caso, top, aciertos: top.filter((x) => x.bueno).length, absurdos: top.filter((x) => x.absurdo).length, posibles });
  }
  return out;
}

export const resumen = (m: Medida[]) => ({
  casos: m.length,
  propuestas: m.reduce((s, x) => s + x.top.length, 0),
  aciertos: m.reduce((s, x) => s + x.aciertos, 0),
  absurdos: m.reduce((s, x) => s + x.absurdos, 0),
  casosConAlgunAcierto: m.filter((x) => x.aciertos > 0).length,
});

if (process.argv[1]?.endsWith("medir-reglas.ts")) {
  const conNova = process.argv.includes("--nova");
  const m = await medir(conNova);
  for (const x of m) console.log(`${x.caso.id} ${x.caso.titulo}\n   ${x.aciertos}/3 buenas, ${x.absurdos} absurdas (${x.posibles} buenas posibles) -> ${x.top.map((t) => `${t.bueno ? "+" : t.absurdo ? "X" : "-"} ${t.rol.slice(0, 48)}`).join(" | ") || "(sin propuestas)"}`);
  console.log(JSON.stringify(resumen(m)));
}
