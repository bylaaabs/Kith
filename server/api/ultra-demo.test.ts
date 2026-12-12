// Modo ultra demo (ATAJOS_DEMO=1, equipo angel1/antonio1/alvaro1): solo se emparejan entre ellos (cartas, sala del evento
// y agitar, nunca con el kit) y, al conectar dos, a cada uno le sale el grafo de caminos de la otra persona.
import { test } from "node:test";
import assert from "node:assert/strict";

test("ultra demo: el equipo solo se ve entre sí y al conectar sale el grafo", async () => {
  delete process.env.DEMO; process.env.ATAJOS_DEMO = "1"; process.env.KITH_MOTOR = "stub";
  const { crearApp } = await import("./app.ts");
  const app = await crearApp({ demo: false, retrasoKitMs: 20, kitAgita: true });
  await new Promise<void>((r) => app.server.listen(0, "127.0.0.1", () => r()));
  const base = `http://127.0.0.1:${(app.server.address() as { port: number }).port}`;
  const L = async (m: string, ruta: string, t?: string, body?: unknown) => {
    const r = await fetch(base + ruta, { method: m, headers: { "content-type": "application/json", ...(t ? { authorization: `Bearer ${t}` } : {}) }, body: body === undefined ? undefined : JSON.stringify(body) });
    return { s: r.status, j: await r.json() as any };
  };
  const persona = async (nombre: string) => {
    const alta = (await L("POST", "/api/alta", undefined, { apple_user: `demo-${nombre}`, nombre, disponibilidad: ["lab-tarde"] })).j;
    await L("POST", "/api/perfil", alta.token, { busca: ["un cofundador técnico", "inversión para mi proyecto"], ofrece: ["producto y diseño", "ventas y primeros clientes"] });
    return { id: alta.usuario.id as string, t: alta.token as string };
  };
  try {
    const an = await persona("antonio1");
    const al = await persona("alvaro1");
    const equipo = new Set([an.id, al.id]);

    // Cartas: solo la del otro, sin relleno del kit.
    const ps = (await L("GET", "/api/propuestas", al.t)).j.propuestas as any[];
    assert.equal(ps.length, 1, "Álvaro solo tiene la carta de Antonio");

    // Evento: la sala no propone a nadie del kit (aunque haya 40 dentro) y agitar solo empareja con el equipo.
    const ev = (await L("GET", "/api/eventos/actual", al.t)).j;
    for (const yo of [al, an]) assert.equal((await L("POST", `/api/eventos/${ev.id}/checkin`, yo.t, { lat: 40.4, lon: -3.6, precision: 10 })).s, 200);
    const sala = (await L("GET", `/api/eventos/${ev.id}/sala`, al.t)).j;
    assert.ok(sala.asistentes > 2, "hay gente del kit en el evento");
    assert.ok(sala.propuestas.length <= 1, "en la sala solo Antonio");
    // Agitar solo (sin Antonio): con kitAgita no le cae nadie del kit.
    const solo = (await L("POST", `/api/eventos/${ev.id}/agitar`, al.t, { en: new Date().toISOString() })).j;
    assert.equal(solo.otro, undefined, "agitando solo no sale nadie del kit");
    assert.equal((await L("POST", "/api/tap", al.t, { con: "cerca" })).s, 400, "ni con el tap de alguien cerca");
    const en = new Date().toISOString();
    const [g1, g2] = await Promise.all([L("POST", `/api/eventos/${ev.id}/agitar`, al.t, { en }), L("POST", `/api/eventos/${ev.id}/agitar`, an.t, { en })]);
    assert.ok(g1.j.otro && g2.j.otro, "agitando a la vez se encuentran");

    // Sin conexión, grafo vacío; tras el tap de la quedada del agitar, el árbol de la otra persona.
    assert.deepEqual((await L("GET", "/api/grafo", al.t)).j.kith, []);
    const qid = g1.j.propuesta.quedada_id;
    await L("POST", "/api/tap", al.t, { con: qid });
    assert.equal((await L("POST", "/api/tap", an.t, { con: qid })).j.estado, "conectados");
    for (const [yo, otro] of [[al, an], [an, al]]) {
      const g = (await L("GET", "/api/grafo", yo.t)).j; if (process.env.VER) console.log(JSON.stringify(g, null, 1));
      assert.equal(g.kith.length, 1);
      assert.equal(g.kith[0].id, otro.id);
      assert.ok(g.kith[0].ocultos.length >= 1, "la otra persona trae caminos por desbloquear");
      for (const o of g.kith[0].ocultos) {
        assert.ok(o.cita && o.porque && typeof o.caminos === "number");
        assert.ok(!("nombre" in o) && !("empresa" in o), "ocultos: sin nombre ni empresa");
      }
    }
    // El reinicio de la demo lo deja a cero también en el grafo.
    await L("POST", "/api/demo/equipo/reiniciar", al.t);
    assert.deepEqual((await L("GET", "/api/grafo", al.t)).j.kith, []);
    assert.ok(equipo.size === 2);
  } finally { await app.cerrar(); }
});
