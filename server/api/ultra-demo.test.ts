// Modo ultra demo (ATAJOS_DEMO=1, equipo angel1/antonio1/alvaro1): solo se emparejan entre ellos (cartas, sala del evento
// y agitar, nunca con el kit) y, al conectar dos, a cada uno le sale el grafo de caminos de la otra persona.
import { test } from "node:test";
import assert from "node:assert/strict";

test("ultra demo: el equipo solo se ve entre sí y al conectar sale el grafo", async () => {
  delete process.env.DEMO; process.env.ATAJOS_DEMO = "1"; process.env.KITH_MOTOR = "stub";
  const { crearApp } = await import("./app.ts");
  const app = await crearApp({ demo: false, retrasoKitMs: 20, kitAgita: true, aceptaCarlaMs: 30 });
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
    assert.equal(sala.asistentes, 2, "el equipo solo cuenta a los suyos (Álvaro y Antonio), no a la gente del kit");
    assert.ok(sala.propuestas.length <= 1, "en la sala solo Antonio");
    // Agitar solo (sin Antonio): en la demo agitar siempre acaba en match, así que alguien del kit le devuelve el agitado.
    const solo = (await L("POST", `/api/eventos/${ev.id}/agitar`, al.t, { en: new Date().toISOString() })).j;
    assert.ok(solo.otro, "agitando solo, alguien del kit le devuelve el agitado");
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
    // Presentaciones al momento entre los del equipo: Antonio puede presentar a Álvaro alguien de su red (prestada del kit).
    const deAntonio = (await L("GET", "/api/presentaciones", an.t)).j as any[];
    const paraAlvaro = deAntonio.find((p) => p.papel === "presentas");
    assert.ok(paraAlvaro, "Antonio tiene a quién presentar a Álvaro, sin esperar 24 h");
    const delAlvaro = (await L("GET", "/api/presentaciones", al.t)).j as any[];
    const mia = delAlvaro.find((p) => p.id === paraAlvaro.id);
    assert.equal(mia.papel, "recibes");
    assert.equal(mia.otra, undefined, "Álvaro no sabe quién es");
    // Antonio la presenta con café; la persona del kit acepta sola y nace un café a ciegas entre Álvaro y ella.
    assert.equal((await L("POST", `/api/presentaciones/${paraAlvaro.id}/presentar`, an.t, { con_cafe: true })).s, 200);
    await new Promise((r) => setTimeout(r, 120));
    const aceptada = ((await L("GET", "/api/presentaciones", al.t)).j as any[]).find((p) => p.id === paraAlvaro.id);
    assert.equal(aceptada.estado, "aceptada");
    assert.equal(aceptada.otra, undefined, "a ciegas hasta el tap");
    const cafe = (await L("GET", `/api/quedadas/${aceptada.quedada_id}`, al.t)).j;
    assert.equal(cafe.a_ciegas, true);
    assert.notEqual(cafe.estado, "conectados", "no dice «ya sois kith» antes del café");
    assert.equal(cafe.otro.nombre, undefined);

    // El reinicio de la demo lo deja a cero también en el grafo.
    await L("POST", "/api/demo/equipo/reiniciar", al.t);
    assert.deepEqual((await L("GET", "/api/grafo", al.t)).j.kith, []);
    assert.ok(equipo.size === 2);
  } finally { await app.cerrar(); }
});
