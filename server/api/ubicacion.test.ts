// Ruta y minutos andando: coordenadas de los locales comprobadas y la zona (~200 m) que manda la app.
import { test } from "node:test";
import assert from "node:assert/strict";
import { DISTANCIA_MAX_KM, km, LOCALES, NOVA_HOUSE, zona } from "./locales.ts";

process.env.KITH_MOTOR = "stub";

test("locales: todos dentro de la distancia máxima de Nova House salvo el lejano de la demo (L010)", () => {
  for (const l of LOCALES) {
    const d = km(NOVA_HOUSE, l);
    if (l.id === "L010") assert.ok(d > DISTANCIA_MAX_KM, `${l.nombre} tiene que quedar fuera (${d.toFixed(2)} km)`);
    else assert.ok(d <= DISTANCIA_MAX_KM, `${l.nombre} está a ${d.toFixed(2)} km`);
  }
});

test("locales: el patrocinado principal está en la puerta del Meliá Castilla, no a 380 m", () => {
  const l001 = LOCALES.find((l) => l.id === "L001")!;
  assert.ok(km(l001, { lat: 40.4614, lon: -3.69194 }) < 0.03);
});

test("zona: redondea a una rejilla de ~200 m y nunca guarda el punto exacto", () => {
  const p = { lat: 40.461234, lon: -3.691876 };
  const z = zona(p.lat, p.lon);
  assert.ok(km(p, z) < 0.16, "cerca del punto real");
  assert.notDeepEqual(z, p);
  assert.deepEqual(zona(40.4613, -3.6919), z, "dos puntos a pocos metros caen en la misma zona");
});

test("sin zona no hay minutos (sin DEMO=1 no se inventan); con zona sí, y se puede borrar", async () => {
  const { crearApp } = await import("./app.ts");
  const app = await crearApp({ demo: false, retrasoKitMs: 20, kitAgita: false });
  await new Promise<void>((r) => app.server.listen(0, "127.0.0.1", () => r()));
  const base = `http://127.0.0.1:${(app.server.address() as { port: number }).port}`;
  const llamar = async (metodo: string, ruta: string, token: string, body?: unknown) => {
    const r = await fetch(base + ruta, { method: metodo, headers: { "content-type": "application/json", authorization: `Bearer ${token}` }, body: body === undefined ? undefined : JSON.stringify(body) });
    return { status: r.status, json: await r.json() };
  };
  try {
    const alta = await (await fetch(`${base}/api/alta`, { method: "POST", headers: { "content-type": "application/json" }, body: JSON.stringify({ apple_user: "apple-ruta", nombre: "Ruta" }) })).json();
    const t = alta.token as string;
    let ls = (await llamar("GET", "/api/locales", t)).json as any[];
    assert.ok(ls.length > 0);
    assert.ok(ls.every((l) => l.minutos_a === undefined && l.minutos_b === undefined), "sin zona no salen minutos");

    assert.equal((await llamar("POST", "/api/yo/ubicacion", t, { lat: "40", lon: -3.7 })).status, 400);
    assert.equal((await llamar("POST", "/api/yo/ubicacion", t, { lat: 140, lon: -3.7 })).status, 400);
    assert.equal((await llamar("POST", "/api/yo/ubicacion", t, {})).status, 400);

    // Al lado de VIPS Orense: VIPS sale a 1-2 minutos.
    assert.deepEqual((await llamar("POST", "/api/yo/ubicacion", t, { lat: 40.4497, lon: -3.6951 })).json, { ok: true });
    ls = (await llamar("GET", "/api/locales", t)).json as any[];
    assert.ok(ls.every((l) => l.minutos_a > 0 && l.minutos_b === undefined), "mis minutos sí; los del otro no existen sin quedada");
    const vips = ls.find((l) => l.id === "L007");
    if (vips) assert.ok(vips.minutos_a <= 3, `VIPS a ${vips.minutos_a} min`);

    assert.deepEqual((await llamar("DELETE", "/api/yo/ubicacion", t)).json, { ok: true });
    ls = (await llamar("GET", "/api/locales", t)).json as any[];
    assert.ok(ls.every((l) => l.minutos_a === undefined));
  } finally {
    await app.cerrar();
  }
});
