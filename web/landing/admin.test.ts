// Página privada de altas (/admin/altas): arranca la landing de verdad con una base temporal.
import { test, before, after } from "node:test";
import assert from "node:assert/strict";
import { spawn, type ChildProcess } from "node:child_process";
import { mkdtempSync, rmSync } from "node:fs";
import { tmpdir } from "node:os";
import path from "node:path";
import { fileURLToPath } from "node:url";

const SERVIDOR = fileURLToPath(new URL("./server.ts", import.meta.url));
const CLAVE = "clave-de-prueba-larga";
const dir = mkdtempSync(path.join(tmpdir(), "kith-admin-"));
const procesos: ChildProcess[] = [];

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

const basic = (clave: string) => ({ authorization: `Basic ${Buffer.from(`admin:${clave}`).toString("base64")}` });
let base = "";

before(async () => {
  base = await arrancar(18901, { LANDING_DB: path.join(dir, "altas.db"), LANDING_ADMIN_CLAVE: CLAVE });
  const alta = (cuerpo: Record<string, unknown>) =>
    fetch(`${base}/api/alta`, { method: "POST", headers: { "content-type": "application/json" }, body: JSON.stringify(cuerpo) });
  assert.equal((await alta({ email: "Ana@Ejemplo.com", nombre: "<b>Ana</b>", rol: "profesional", comunidad: "Claude", origen: "n", acepto: true })).status, 200);
  assert.equal((await alta({ email: "bar@ejemplo.com", nombre: "=HYPERLINK(\"x\")", rol: "local", acepto: true })).status, 200);
});

after(() => {
  for (const p of procesos) p.kill();
  rmSync(dir, { recursive: true, force: true });
});

test("sin contraseña pide entrar y no enseña ningún correo", async () => {
  const r = await fetch(`${base}/admin/altas`);
  assert.equal(r.status, 401);
  assert.match(r.headers.get("www-authenticate") ?? "", /^Basic /);
  assert.doesNotMatch(await r.text(), /ejemplo\.com/);
});

test("con la contraseña mala tampoco", async () => {
  const r = await fetch(`${base}/admin/altas`, { headers: basic("otra") });
  assert.equal(r.status, 401);
});

test("con la contraseña buena enseña las altas, la más nueva arriba y sin ejecutar HTML", async () => {
  const r = await fetch(`${base}/admin/altas`, { headers: basic(CLAVE) });
  assert.equal(r.status, 200);
  assert.equal(r.headers.get("cache-control"), "no-store");
  assert.match(r.headers.get("x-robots-tag") ?? "", /noindex/);
  const html = await r.text();
  assert.match(html, /ana@ejemplo\.com/);
  assert.ok(html.indexOf("bar@ejemplo.com") < html.indexOf("ana@ejemplo.com"), "la última alta va primero");
  assert.match(html, /&lt;b&gt;Ana&lt;\/b&gt;/);
  assert.doesNotMatch(html, /<b>Ana<\/b>/);
  assert.match(html, />2</, "el total sale en la página");
});

test("el CSV se descarga y neutraliza fórmulas de Excel", async () => {
  const r = await fetch(`${base}/admin/altas.csv`, { headers: basic(CLAVE) });
  assert.equal(r.status, 200);
  assert.match(r.headers.get("content-type") ?? "", /^text\/csv/);
  assert.match(r.headers.get("content-disposition") ?? "", /attachment/);
  const csv = await r.text();
  assert.match(csv, /ana@ejemplo\.com/);
  assert.match(csv, /"'=HYPERLINK\(""x""\)"/);
});

test("tras muchos intentos fallidos corta con 429", async () => {
  let ultimo = 0;
  for (let i = 0; i < 12; i++) {
    ultimo = (await fetch(`${base}/admin/altas`, { headers: { ...basic("mala"), "x-forwarded-for": "203.0.113.9" } })).status;
  }
  assert.equal(ultimo, 429);
});

test("si no hay contraseña configurada, la página no existe", async () => {
  const otra = await arrancar(18902, { LANDING_DB: path.join(dir, "otra.db"), LANDING_ADMIN_CLAVE: "" });
  const r = await fetch(`${otra}/admin/altas`, { headers: basic("") });
  assert.equal(r.status, 404);
});

test("los enlaces cortos /n, /cc, /ex y /st llevan a la waitlist con su origen", async () => {
  for (const corto of ["n", "cc", "ex", "st", "ST/"]) {
    const r = await fetch(`${base}/${corto}`, { redirect: "manual" });
    assert.equal(r.status, 302, `/${corto}`);
    assert.equal(r.headers.get("location"), `/mezcla/?src=${corto.replace("/", "").toLowerCase()}`);
  }
});
