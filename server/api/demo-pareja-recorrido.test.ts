// Demo de dos personas (demo:dos, ATAJOS_DEMO=1): «antonio1» y «alvaro1» hacen el recorrido entero
// con dos iPhone: carta común, match, quedada de Kith, He llegado, tap con revelado, check-in y agitar en el evento.
import { test } from "node:test";
import assert from "node:assert/strict";

test("antonio1 y alvaro1: de la carta al revelado y al evento", async () => {
  delete process.env.DEMO; process.env.ATAJOS_DEMO = "1"; process.env.KITH_MOTOR = "stub";
  const { crearApp } = await import("./app.ts");
  const app = await crearApp({ demo: false, retrasoKitMs: 20, kitAgita: false });
  await new Promise<void>((r) => app.server.listen(0, "127.0.0.1", () => r()));
  const base = `http://127.0.0.1:${(app.server.address() as { port: number }).port}`;
  const L = async (m: string, ruta: string, t?: string, body?: unknown) => {
    const r = await fetch(base + ruta, { method: m, headers: { "content-type": "application/json", ...(t ? { authorization: `Bearer ${t}` } : {}) }, body: body === undefined ? undefined : JSON.stringify(body) });
    return { s: r.status, j: await r.json() as any };
  };
  const persona = async (nombre: string) => {
    const alta = (await L("POST", "/api/alta", undefined, { apple_user: `demo-${nombre}`, nombre, email: `${nombre.split(" ")[0].toLowerCase()}@example.com`, disponibilidad: ["lab-tarde", "fin-manana"] })).j;
    await L("POST", "/api/perfil", alta.token, { busca: ["socios para mi startup"], ofrece: ["producto y ventas"] });
    return { id: alta.usuario.id as string, t: alta.token as string };
  };
  try {
    const an = await persona("antonio1");
    const al = await persona("Alvaro1"); // el teclado puede poner la mayúscula
    const p = (await L("GET", "/api/propuestas", al.t)).j.propuestas[0];
    assert.ok(p?.porque_para_ti, "la primera carta de Álvaro es Antonio, con su porqué");
    assert.equal((await L("GET", "/api/propuestas", an.t)).j.propuestas[0].id, p.id, "y la de Antonio es Álvaro");
    assert.ok(!JSON.stringify(p.otro).toLowerCase().includes("antonio"), "a ciegas: sin el nombre");
    await L("POST", `/api/propuestas/${p.id}/responder`, al.t, { acepta: true });
    const m = (await L("POST", `/api/propuestas/${p.id}/responder`, an.t, { acepta: true })).j;
    const qid = m.quedada_id; assert.ok(qid);
    await L("POST", `/api/quedadas/${qid}/confirmar`, al.t);
    const qc = (await L("POST", `/api/quedadas/${qid}/confirmar`, an.t)).j; assert.equal(qc.estado, "confirmada");
    await L("POST", `/api/quedadas/${qid}/llegado`, al.t, {});
    const ql = (await L("POST", `/api/quedadas/${qid}/llegado`, an.t, {})).j;
    assert.ok(ql.otro_llegado && ql.yo_llegado, "los dos han llegado");
    assert.equal((await L("GET", "/api/tap/puedo", al.t)).j.puede, true);
    assert.equal((await L("POST", "/api/tap", al.t, { con: an.id })).j.estado, "esperando");
    const t2 = (await L("POST", "/api/tap", an.t, { con: al.id })).j;
    assert.equal(t2.estado, "conectados");
    assert.equal(t2.conexion.otra.nombre, "Alvaro1", "revelado con el tap");
    assert.ok((await L("GET", "/api/red", al.t)).j.some((c: any) => c.otra.nombre === "antonio1"), "Antonio en Tus kith de Álvaro");
    const ev = (await L("GET", "/api/eventos/actual", al.t)).j; assert.ok(ev?.id, "hay evento");
    // Con los atajos, el check-in no mira dónde estás: el evento funciona en cualquier sitio de la demo.
    assert.equal((await L("POST", `/api/eventos/${ev.id}/checkin`, al.t, { lat: 40.4, lon: -3.6, precision: 10 })).s, 200);
    assert.equal((await L("POST", `/api/eventos/${ev.id}/checkin`, an.t, { lat: 40.4, lon: -3.6, precision: 10 })).s, 200);
    assert.equal((await L("GET", `/api/eventos/${ev.id}/sala`, al.t)).s, 200);
    const en = new Date().toISOString();
    const [g1, g2] = await Promise.all([L("POST", `/api/eventos/${ev.id}/agitar`, al.t, { en }), L("POST", `/api/eventos/${ev.id}/agitar`, an.t, { en })]);
    assert.ok(g1.j.otro && g2.j.otro, "agitando a la vez se encuentran");
  } finally { await app.cerrar(); }
});

test("angel1, antonio1 y alvaro1: a cada uno le salen los otros dos como primeras cartas", async () => {
  delete process.env.DEMO; process.env.ATAJOS_DEMO = "1"; process.env.KITH_MOTOR = "stub";
  const { crearApp } = await import("./app.ts");
  const app = await crearApp({ demo: false, retrasoKitMs: 20, kitAgita: false });
  await new Promise<void>((r) => app.server.listen(0, "127.0.0.1", () => r()));
  const base = `http://127.0.0.1:${(app.server.address() as { port: number }).port}`;
  const L = async (m: string, ruta: string, t?: string, body?: unknown) => {
    const r = await fetch(base + ruta, { method: m, headers: { "content-type": "application/json", ...(t ? { authorization: `Bearer ${t}` } : {}) }, body: body === undefined ? undefined : JSON.stringify(body) });
    return { s: r.status, j: await r.json() as any };
  };
  const persona = async (nombre: string) => {
    const alta = (await L("POST", "/api/alta", undefined, { apple_user: `demo-${nombre}`, nombre, disponibilidad: ["lab-tarde"] })).j;
    await L("POST", "/api/perfil", alta.token, { busca: ["socios para mi startup"], ofrece: ["producto y ventas"] });
    return { id: alta.usuario.id as string, t: alta.token as string };
  };
  try {
    const gente = [await persona("angel1"), await persona("antonio1"), await persona("alvaro1")];
    const otro = await persona("Otra Persona 1");
    const parecido = await persona("alvaro2");
    const pares = new Map<string, string>(); // propuesta → par
    for (const yo of gente) {
      const ps = (await L("GET", "/api/propuestas", yo.t)).j.propuestas as any[];
      const primeras = ps.slice(0, 2).map((p) => p.id);
      for (const id of primeras) pares.set(id, (pares.get(id) ?? "") + yo.id);
      assert.equal(new Set(primeras).size, 2, "dos cartas distintas al principio");
    }
    // Tres pares (Ángel-Antonio, Ángel-Álvaro, Antonio-Álvaro), cada uno visto por sus dos personas.
    assert.equal(pares.size, 3);
    for (const v of pares.values()) assert.equal(v.length, gente[0].id.length * 2);
    const deOtro = (await L("GET", "/api/propuestas", otro.t)).j.propuestas as any[];
    assert.ok(!deOtro.some((p) => pares.has(p.id)), "un nombre acabado en « 1» ya no entra en el equipo");
    const deParecido = (await L("GET", "/api/propuestas", parecido.t)).j.propuestas as any[];
    assert.ok(!deParecido.some((p) => pares.has(p.id)), "ni otro nombre parecido");
  } finally { await app.cerrar(); }
});

test("equipo por correo (DEMO_EQUIPO): se reciben entre sí y «Empezar la demo otra vez» lo deja como nuevo", async () => {
  delete process.env.DEMO; process.env.ATAJOS_DEMO = "1"; process.env.KITH_MOTOR = "stub";
  const { crearApp } = await import("./app.ts");
  const app = await crearApp({ demo: false, retrasoKitMs: 20, kitAgita: false, equipoDemo: "uno@equipo.test, Dos@Equipo.test" });
  await new Promise<void>((r) => app.server.listen(0, "127.0.0.1", () => r()));
  const base = `http://127.0.0.1:${(app.server.address() as { port: number }).port}`;
  const L = async (m: string, ruta: string, t?: string, body?: unknown) => {
    const r = await fetch(base + ruta, { method: m, headers: { "content-type": "application/json", ...(t ? { authorization: `Bearer ${t}` } : {}) }, body: body === undefined ? undefined : JSON.stringify(body) });
    return { s: r.status, j: await r.json() as any };
  };
  const persona = async (nombre: string, email: string) => {
    const alta = (await L("POST", "/api/alta", undefined, { apple_user: `demo-${nombre}`, nombre, email, disponibilidad: ["lab-tarde"] })).j;
    await L("POST", "/api/perfil", alta.token, { busca: ["socios para mi startup"], ofrece: ["producto y ventas"] });
    return { id: alta.usuario.id as string, t: alta.token as string, demoEquipo: !!alta.usuario.demo_equipo };
  };
  try {
    const uno = await persona("Álvaro", "uno@equipo.test");
    const dos = await persona("Antonio", "dos@equipo.test");
    const fuera = await persona("alvaro1", "otra@persona.test"); // con correo, el nombre ya no cuenta
    assert.ok(uno.demoEquipo && dos.demoEquipo && !fuera.demoEquipo, "demo_equipo solo para los correos del equipo");
    const primera = async (t: string) => (await L("GET", "/api/propuestas", t)).j.propuestas[0];
    const p = await primera(uno.t);
    assert.equal((await primera(dos.t)).id, p.id, "carta común");
    assert.ok(!(((await L("GET", "/api/propuestas", fuera.t)).j.propuestas) as any[]).some((x) => x.id === p.id));

    // Hasta el tap.
    await L("POST", `/api/propuestas/${p.id}/responder`, uno.t, { acepta: true });
    const qid = (await L("POST", `/api/propuestas/${p.id}/responder`, dos.t, { acepta: true })).j.quedada_id;
    await L("POST", `/api/quedadas/${qid}/confirmar`, uno.t); await L("POST", `/api/quedadas/${qid}/confirmar`, dos.t);
    await L("POST", `/api/quedadas/${qid}/llegado`, uno.t, {}); await L("POST", `/api/quedadas/${qid}/llegado`, dos.t, {});
    await L("POST", "/api/tap", uno.t, { con: qid });
    assert.equal((await L("POST", "/api/tap", dos.t, { con: qid })).j.estado, "conectados");
    assert.equal((await L("GET", "/api/red", uno.t)).j.length, 1);

    // Alguien de fuera no puede reiniciar.
    assert.equal((await L("POST", "/api/demo/equipo/reiniciar", fuera.t)).s, 403);
    // Reiniciar: sin conexión ni quedada, y una carta nueva y común, la primera para los dos.
    const r = (await L("POST", "/api/demo/equipo/reiniciar", dos.t)).j;
    assert.deepEqual(r, { ok: true, companeros: 1 });
    assert.equal((await L("GET", "/api/red", uno.t)).j.length, 0, "ya no estáis en Tus kith");
    assert.equal(((await L("GET", "/api/quedadas", uno.t)).j as any[]).length, 0);
    const nueva = await primera(uno.t);
    assert.notEqual(nueva.id, p.id);
    assert.equal(nueva.estado, "pendiente");
    assert.equal((await primera(dos.t)).id, nueva.id);
    // Y se puede repetir el tap.
    await L("POST", `/api/propuestas/${nueva.id}/responder`, uno.t, { acepta: true });
    const q2 = (await L("POST", `/api/propuestas/${nueva.id}/responder`, dos.t, { acepta: true })).j.quedada_id;
    await L("POST", `/api/quedadas/${q2}/confirmar`, uno.t); await L("POST", `/api/quedadas/${q2}/confirmar`, dos.t);
    await L("POST", `/api/quedadas/${q2}/llegado`, uno.t, {}); await L("POST", `/api/quedadas/${q2}/llegado`, dos.t, {});
    await L("POST", "/api/tap", uno.t, { con: q2 });
    assert.equal((await L("POST", "/api/tap", dos.t, { con: q2 })).j.estado, "conectados", "segunda vuelta");
  } finally { await app.cerrar(); }
});
