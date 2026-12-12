import { test } from "node:test";
import assert from "node:assert/strict";
import { readFileSync } from "node:fs";

process.env.DEMO = "1";
const { trazar } = await import("./traza.ts");
const { comunidadPara } = await import("./index.ts");
const { mutuo, orientar } = await import("./puntuacion.ts");

const semana = JSON.parse(readFileSync(new URL("./cache/semana.json", import.meta.url), "utf8")) as { propuestas: Record<string, { a: string; b: string }[]> };
const YO = "R007";
const deLaSemana = semana.propuestas[YO].map((p) => (p.a === YO ? p.b : p.a));
const ENUM = /\b(MUST|NICE_TO_HAVE|CURRENT|CURRENT_AND_PAST|PAST)\b/;

test("traza de R007 con su primera propuesta en caché: embudo, motivos, criterios y desglose", async () => {
  const otro = deLaSemana[0];
  const t = await trazar(YO, otro);
  assert.ok(t, "hay traza");
  const e = t.embudo;
  const pasos = [e.comparten, e.pasan_tau, e.a_claude, e.por_semana];
  for (let i = 1; i < pasos.length; i++) assert.ok(pasos[i] <= pasos[i - 1], `embudo no monótono: ${pasos.join(" > ")}`);
  assert.ok(e.comunidad >= e.comparten && e.por_semana >= 1);
  assert.ok(t.nova.motivos.every((m) => !m.startsWith("empresa:")), t.nova.motivos.join(" | "));
  for (const xs of Object.values(t.criterios)) {
    assert.ok(xs.length <= 4);
    for (const x of xs) assert.ok(!ENUM.test(x), `queda un enumerado de Nova: ${x}`);
  }
  const com = await comunidadPara();
  const par = orientar(mutuo(com.perfiles.get(YO)!, com.perfiles.get(otro)!, com)!, YO);
  assert.ok(Math.abs(t.desglose.final - par.sa) < 1e-6, `${t.desglose.final} vs ${par.sa}`);
  assert.ok(t.desglose.sin_nova >= 0 && t.desglose.sin_nova <= 1);
  assert.ok(t.contrafactual.rango_con_nova >= 1 && t.contrafactual.rango_sin_nova >= 1);
  assert.ok(t.contrafactual.top_sin_nova.length <= 2 && !t.contrafactual.top_sin_nova.includes(otro));
});

test("en la semana de R007 hay una pareja que Nova sube en el orden (Con/Sin Nova)", async () => {
  const subidas: string[] = [];
  for (const otro of deLaSemana) {
    const t = await trazar(YO, otro);
    if (t && t.contrafactual.rango_sin_nova > t.contrafactual.rango_con_nova)
      subidas.push(`${YO}-${otro}: ${t.contrafactual.rango_sin_nova}.º sin Nova -> ${t.contrafactual.rango_con_nova}.º con Nova`);
  }
  assert.ok(subidas.length > 0, "ninguna pareja de la semana sube con Nova");
  console.log(`[traza] Demo Con/Sin Nova: ${subidas.join("; ")}`);
});
