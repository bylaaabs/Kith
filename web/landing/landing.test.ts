// Landing en la raíz, redirecciones, contadores anónimos y panel de gráficas (/panel, /api/panel).
import { test, before, after } from "node:test";
import assert from "node:assert/strict";
import { spawn, type ChildProcess } from "node:child_process";
import { mkdtempSync, rmSync, readFileSync } from "node:fs";
import { DatabaseSync } from "node:sqlite";
import { tmpdir } from "node:os";
import path from "node:path";
import { fileURLToPath } from "node:url";

const SERVIDOR = fileURLToPath(new URL("./server.ts", import.meta.url));
const CLAVE = "clave-del-panel-larga";
const dir = mkdtempSync(path.join(tmpdir(), "kith-landing-"));
const procesos: ChildProcess[] = [];
let base = "";

async function arrancar(puerto: number, env: Record<string, string>) {
  const p = spawn(process.execPath, [SERVIDOR], {
    env: { ...process.env, PORT: String(puerto), LANDING_HOST: "127.0.0.1", ...env },
    stdio: "ignore",
  });
  procesos.push(p);
  for (let i = 0; i < 50; i++) {
    try {
      if ((await fetch(`http://127.0.0.1:${puerto}/salud`)).ok) return `http://127.0.0.1:${puerto}`;
    } catch { /* aún arrancando */ }
    await new Promise((r) => setTimeout(r, 100));
  }
  throw new Error("La landing no arrancó");
}
const basic = (clave: string) => ({ authorization: `Basic ${Buffer.from(`x:${clave}`).toString("base64")}` });
const alta = (cuerpo: Record<string, unknown>) =>
  fetch(`${base}/api/alta`, { method: "POST", headers: { "content-type": "application/json" }, body: JSON.stringify(cuerpo) });

before(async () => {
  base = await arrancar(18911, { LANDING_DB: path.join(dir, "altas.db"), LANDING_ADMIN_CLAVE: CLAVE });
});
after(() => {
  for (const p of procesos) p.kill();
  rmSync(dir, { recursive: true, force: true });
});

test("la landing vive en la raíz y /mezcla redirige conservando la query", async () => {
  const raiz = await fetch(`${base}/`);
  assert.equal(raiz.status, 200);
  assert.match(await raiz.text(), /data-signup/);
  const viejo = await fetch(`${base}/mezcla/?src=n&utm_source=nova`, { redirect: "manual" });
  assert.equal(viejo.status, 301);
  assert.equal(viejo.headers.get("location"), "/?src=n&utm_source=nova");
  const corto = await fetch(`${base}/cc`, { redirect: "manual" });
  assert.equal(corto.headers.get("location"), "/?src=cc");
  assert.equal((await fetch(`${base}/legal`)).status, 200);
});

test("un alta repetida actualiza en vez de fallar y lo dice", async () => {
  const datos = { email: "Rep@Ejemplo.com", nombre: "Rep", busca: "Compartir lo que sé", origen: "ex", acepto: true };
  assert.deepEqual(await (await alta(datos)).json(), { ok: true, nuevo: true });
  assert.deepEqual(await (await alta({ ...datos, nombre: "Rep 2" })).json(), { ok: true, nuevo: false });
  assert.equal((await alta({ ...datos, acepto: false })).status, 400);
});

test("los eventos solo aceptan tipos conocidos", async () => {
  const ev = (tipo: string) => fetch(`${base}/api/evento`, { method: "POST", body: JSON.stringify({ tipo, origen: "n" }) });
  assert.equal((await ev("visita")).status, 204);
  assert.equal((await ev("formulario")).status, 204);
  assert.equal((await ev("otra-cosa")).status, 400);
});

test("el panel pide la misma clave que /admin/altas", async () => {
  assert.equal((await fetch(`${base}/api/panel`)).status, 401);
  assert.equal((await fetch(`${base}/panel/`)).status, 401);
  assert.equal((await fetch(`${base}/panel/`, { headers: basic("mala") })).status, 401);
  const pagina = await fetch(`${base}/panel/`, { headers: basic(CLAVE) });
  assert.equal(pagina.status, 200);
  assert.match(await pagina.text(), /\/api\/panel/);
});

test("el panel da agregados sin correos ni nombres", async () => {
  const r = await fetch(`${base}/api/panel`, { headers: basic(CLAVE) });
  assert.equal(r.status, 200);
  const texto = await r.text();
  assert.doesNotMatch(texto, /ejemplo\.com|Rep 2/);
  const d = JSON.parse(texto);
  assert.equal(d.total, 1);
  assert.equal(d.porDia.length, 30);
  assert.equal(d.porDia.at(-1).altas, 1);
  assert.deepEqual(d.embudo, { visitas: 1, formularios: 1, altas: 1 });
  assert.deepEqual(d.origen, [{ clave: "ex", n: 1 }]);
});

test("sin clave configurada no hay panel", async () => {
  const otra = await arrancar(18912, { LANDING_DB: path.join(dir, "otra.db"), LANDING_ADMIN_CLAVE: "" });
  assert.equal((await fetch(`${otra}/api/panel`, { headers: basic("") })).status, 404);
  assert.equal((await fetch(`${otra}/panel/`)).status, 404);
});

test("la comunidad sale del enlace si no viene utm_source", async () => {
  await alta({ email: "oai@ejemplo.com", nombre: "O", origen: "oai", acepto: true });
  await alta({ email: "utm@ejemplo.com", nombre: "U", origen: "n", comunidad: "mi-meetup", acepto: true });
  const d = await (await fetch(`${base}/api/panel`, { headers: basic(CLAVE) })).json();
  const c = Object.fromEntries(d.comunidad.map((f: { clave: string; n: number }) => [f.clave, f.n]));
  assert.equal(c.OpenAI, 1);
  assert.equal(c["mi-meetup"], 1, "utm_source manda sobre el origen");
});

test("al arrancar, las altas antiguas sin comunidad la toman de su origen", async () => {
  const ruta = path.join(dir, "antigua.db");
  const vieja = new DatabaseSync(ruta);
  vieja.exec(readFileSync(new URL("./schema.sql", import.meta.url), "utf8"));
  vieja.exec("ALTER TABLE altas ADD COLUMN comunidad TEXT");
  vieja.prepare("INSERT INTO altas (email, nombre, rol, origen) VALUES (?, ?, 'profesional', ?)").run("a@x.com", "A", "cc");
  vieja.prepare("INSERT INTO altas (email, nombre, rol, origen) VALUES (?, ?, 'profesional', ?)").run("b@x.com", "B", "qr-mesa3");
  vieja.close();
  const otra = await arrancar(18913, { LANDING_DB: ruta, LANDING_ADMIN_CLAVE: CLAVE });
  const d = await (await fetch(`${otra}/api/panel`, { headers: basic(CLAVE) })).json();
  assert.deepEqual(d.comunidad.map((f: { clave: string }) => f.clave).sort(), ["", "Claude Community"]);
});

test("cuenta visitantes únicos del día sin guardar nada personal, y métricas por origen", async () => {
  const visita = (ua: string) => fetch(`${base}/api/evento`, { method: "POST", headers: { "user-agent": ua }, body: JSON.stringify({ tipo: "visita", origen: "cc" }) });
  for (const ua of ["Navegador A", "Navegador A", "Navegador B"]) assert.equal((await visita(ua)).status, 204);
  const d = await (await fetch(`${base}/api/panel`, { headers: basic(CLAVE) })).json();
  assert.equal(d.metricas.visitas.total, 4);
  assert.equal(d.metricas.visitas.d1, 4);
  assert.equal(d.metricas.unicos.total, 3, "el mismo navegador dos veces cuenta una");
  assert.equal(d.metricas.formularios.total, 1);
  const cc = d.porOrigen.find((o: { origen: string }) => o.origen === "cc");
  assert.deepEqual(cc, { origen: "cc", visitas: 3, unicos: 2, formularios: 0, altas: 0 });
  assert.equal(d.porDia.at(-1).unicos, 3);
  const db = new DatabaseSync(path.join(dir, "altas.db"));
  const texto = JSON.stringify(db.prepare("SELECT * FROM eventos_hora").all());
  db.close();
  assert.doesNotMatch(texto, /Navegador|127\.0\.0\.1/, "no queda ni la IP ni el navegador");
});
