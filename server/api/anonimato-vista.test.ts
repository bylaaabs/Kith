// Anonimato en la capa de vista: aunque la BD o el motor traigan datos crudos (usuarios reales, Nova, caché vieja),
// lo que sale antes del revelado pasa siempre por el mismo filtro. Más: propuestas caducadas y texto libre.
import { test } from "node:test";
import assert from "node:assert/strict";
import type { AddressInfo } from "node:net";
import { crearApp, semanaISO, type Opciones } from "./app.ts";
import { marcasRol } from "../agents/anonimato.ts";

async function arrancar(o: Opciones = {}) {
  const app = await crearApp({ demo: true, retrasoKitMs: 20, esperaAgitarMs: 300, kitAgita: false, ...o });
  await new Promise<void>((r) => app.server.listen(0, "127.0.0.1", () => r()));
  const base = `http://127.0.0.1:${(app.server.address() as AddressInfo).port}`;
  const llamar = async (metodo: string, ruta: string, token?: string, body?: unknown) => {
    const r = await fetch(base + ruta, { method: metodo, headers: { "content-type": "application/json", ...(token ? { authorization: `Bearer ${token}` } : {}) }, body: body === undefined ? undefined : JSON.stringify(body) });
    return { status: r.status, json: (await r.json()) as any };
  };
  const alta = async (apple_user: string, nombre: string) => (await llamar("POST", "/api/alta", undefined, { apple_user, nombre })).json;
  return { app, llamar, alta };
}
const ATAQUE = "Soy Juan Pérez, CTO en Acme Corp, https://linkedin.com/in/juanperez, juan@acme.com, +34 612 345 678, tengo 38 años y soy ingeniero";

test("responder a una propuesta de otra semana da 409 y no crea quedada", async () => {
  const { app, llamar, alta } = await arrancar();
  try {
    const a = await alta("ap-cad", "Ana Real");
    // Propuesta de la semana pasada con una persona del kit que aceptaría sola
    app.db.prepare(`INSERT INTO propuestas (id, a, b, semana, puntuacion, porque_a, porque_b, pregunta, creada, resp_b)
                    VALUES ('Pvieja', ?, 'R030', '2020-W01', 0, 'x', 'x', 'x', 1, 1)`).run(a.usuario.id);
    const r = await llamar("POST", "/api/propuestas/Pvieja/responder", a.token, { acepta: true });
    assert.equal(r.status, 409, JSON.stringify(r.json));
    assert.equal((app.db.prepare("SELECT COUNT(*) AS n FROM quedadas").get() as any).n, 0);
    assert.equal((app.db.prepare("SELECT resp_a FROM propuestas WHERE id = 'Pvieja'").get() as any).resp_a, null);
  } finally { await app.cerrar(); }
});

test("responder cuando la semana ya cambió (reloj) también da 409", async () => {
  let reloj = Date.parse("2026-12-10T10:00:00Z");
  const { app, llamar, alta } = await arrancar({ ahora: () => reloj });
  try {
    const a = await alta("ap-cad2", "Ana Real");
    const p = (await llamar("GET", "/api/propuestas", a.token)).json.propuestas[0];
    assert.ok(p, "hay propuesta esta semana");
    assert.equal(semanaISO(reloj), p.semana);
    reloj += 8 * 86_400_000;
    assert.equal((await llamar("POST", `/api/propuestas/${p.id}/responder`, a.token, { acepta: true })).status, 409);
    assert.equal((await llamar("POST", `/api/propuestas/${p.id}/responder`, a.token, { acepta: false })).status, 409);
  } finally { await app.cerrar(); }
});

test("la vista limpia datos crudos de una persona candidata (kit, Nova o real): ficha, porqués, pregunta y citas", async () => {
  const { app, llamar, alta } = await arrancar();
  try {
    const a = await alta("ap-v1", "Ana Real");
    const bea = await alta("ap-v2", "Bea Quintero");
    app.db.prepare("UPDATE usuarios SET puesto = ?, empresa = ?, nivel = ?, ciudad = ?, sector = ? WHERE id = ?")
      .run("Desarrolladora backend en Acme Corp", "Acme Corp", "38 años", "Madrid", "Software", bea.usuario.id);
    app.db.prepare(`INSERT INTO propuestas (id, a, b, semana, puntuacion, porque_a, porque_b, pregunta, citas, creada)
                    VALUES ('Pcrudo', ?, ?, ?, 0, ?, ?, ?, ?, 1)`).run(a.usuario.id, bea.usuario.id, semanaISO(Date.now()),
      `Buscas mentoría: «Soy Bea Quintero y busco mentor». Esta persona viene de Acme Corp: ella es ingeniera y tiene 38 años. Además, trabaja en una de tus empresas objetivo (P26).`,
      `Buscas producto: «${ATAQUE}». Coincidieron en Nubeca.`,
      `Pregúntale a Bea por su paso por Acme Corp. Su email: bea@acme.com`,
      JSON.stringify([
        { persona_id: bea.usuario.id, campo: "p11_conexiones_que_buscas", texto: "Alguien que me cuente cómo pasar a dirección de producto" },
        { persona_id: bea.usuario.id, campo: "p22_tema_mentoria", texto: ATAQUE },
        { persona_id: "R001", campo: "trayectoria", texto: "Estudió ingeniería y trabajó diez años en logística" },
      ]));
    const v = (await llamar("GET", "/api/propuestas", a.token)).json.propuestas.find((p: any) => p.id === "Pcrudo");
    assert.ok(v, "la propuesta cruda aparece");
    const salida = JSON.stringify(v);
    assert.doesNotMatch(salida, /bea|quintero|acme|nubeca|ella|ingeniera|38 años|@|https?:|612|\(P26\)|empresas objetivo|persona_id|R001|U[0-9a-f]{10}/i, salida);
    assert.deepEqual(Object.keys(v.citas[0]).sort(), ["campo", "del_otro", "texto", "verificada"]);
    assert.equal(v.citas[0].verificada, false, "sin la marca valida del verificador no se sella");
    assert.equal(v.origen, "kith");
    assert.equal(v.citas.length, 1, "solo la cita limpia, sin trayectoria");
    assert.equal(v.otro.rol, "Desarrollo backend");
    assert.equal(v.otro.nivel, "");
    assert.match(v.porque_para_ti, /Buscas mentoría/);
    assert.ok(v.porque_para_el_otro.length > 10 && v.pregunta.length > 10);
  } finally { await app.cerrar(); }
});

test("texto libre: /api/repaso guarda sin URL, email, teléfono, nombre, empresa ni edad y con tope de 300", async () => {
  const { app, llamar, alta } = await arrancar();
  try {
    const a = await alta("ap-t1", "Juan Pérez");
    const u = (await llamar("POST", "/api/repaso", a.token, { texto: `${ATAQUE}. ${"Necesito clientes de logística. ".repeat(30)}` })).json;
    const guardado = u.busca[0] as string;
    assert.doesNotMatch(guardado, /juan|p[eé]rez|acme|https?:|@|612|38 años|linkedin/i, guardado);
    assert.ok(guardado.length <= 300, `${guardado.length}`);
    assert.match(guardado, /clientes de logística/);
    assert.equal((await llamar("POST", "/api/repaso", a.token, { texto: "https://linkedin.com/in/juanperez juan@acme.com" })).status, 400);
  } finally { await app.cerrar(); }
});

test("la ficha de una persona del kit sale sin género, sin id y sin nombre en todas las vías", async () => {
  const { app, llamar } = await arrancar();
  try {
    const yo = (await llamar("POST", "/api/demo/entrar", undefined, { persona_id: "R010" })).json;
    const t = yo.token, miCiudad = yo.usuario.ciudad;
    const vistas: any[] = [];
    const props = (await llamar("GET", "/api/propuestas", t)).json.propuestas as any[];
    vistas.push(...props.map((p) => p.otro));
    const ev = (await llamar("GET", "/api/eventos/actual", t)).json;
    vistas.push(...(await llamar("GET", `/api/eventos/${ev.id}/sala`, t)).json.propuestas.map((p: any) => p.otro));
    assert.ok(vistas.length > 3);
    for (const f of vistas) {
      // distancia_km solo sale si los dos sois de la misma ciudad.
      assert.deepEqual(Object.keys(f).filter((k) => k !== "distancia_km").sort(), ["ciudad", "comunidad", "nivel", "rol", "sector"]);
      assert.equal("distancia_km" in f, f.ciudad === miCiudad, `${f.ciudad}: ${f.distancia_km}`);
      assert.deepEqual(marcasRol(f.rol), [], f.rol);
      assert.doesNotMatch(f.rol, /\b(desarrolladora|diseñadora|ingeniera|arquitecta|directora|fundadora|consultora|abogada|enfermera|jefa|profesora|psicóloga)\b/i, f.rol);
    }
  } finally { await app.cerrar(); }
});

test("cita verificada y origen: salen sin identificar a nadie y solo se sella lo que el verificador comprobó", async () => {
  const { app, llamar, alta } = await arrancar();
  try {
    const a = await alta("ap-vv1", "Ana Real");
    const bea = await alta("ap-vv2", "Bea Quintero");
    const nova = alta_nova(app);
    const ins = app.db.prepare(`INSERT INTO propuestas (id, a, b, semana, puntuacion, porque_a, porque_b, pregunta, citas, verificada, creada)
                                VALUES (?, ?, ?, ?, 0, 'Esta persona busca producto', 'Buscas producto', '¿Qué estás construyendo?', ?, ?, 1)`);
    const cita = (id: string, valida: boolean) => JSON.stringify([
      { persona_id: id, campo: "p11_conexiones_que_buscas", texto: "Alguien que me cuente cómo pasar a dirección de producto", valida },
      { persona_id: a.usuario.id, campo: "p09_reto_profesional", texto: "Encontrar mi primer cliente", valida: true },
    ]);
    ins.run("Pnova", a.usuario.id, nova, semanaISO(Date.now()), cita(nova, true), 1);
    ins.run("Pkith", a.usuario.id, bea.usuario.id, semanaISO(Date.now()), cita(bea.usuario.id, true), 0);
    const props = (await llamar("GET", "/api/propuestas", a.token)).json.propuestas as any[];
    const n = props.find((p) => p.id === "Pnova"), k = props.find((p) => p.id === "Pkith");
    assert.equal(n.origen, "nova");
    assert.deepEqual(n.citas.map((c: any) => [c.del_otro, c.verificada]), [[true, true], [false, true]]);
    assert.equal(k.origen, "kith");
    assert.deepEqual(k.citas.map((c: any) => c.verificada), [false, false], "propuesta no verificada: ninguna cita lleva sello");
    assert.doesNotMatch(JSON.stringify([n, k]), /persona_id|NV-|valida|U[0-9a-f]{10}|quintero/i);
    const demo = (await llamar("POST", "/api/demo/entrar", undefined, { persona_id: "R010" })).json;
    assert.equal(demo.usuario.demo, true);
    assert.equal((await llamar("GET", "/api/yo", a.token)).json.demo, undefined);
    const delKit = (await llamar("GET", "/api/propuestas", demo.token)).json.propuestas as any[];
    assert.ok(delKit.length && delKit.every((p) => p.origen === "dataset" || p.origen === "nova"));
  } finally { await app.cerrar(); }
});

function alta_nova(app: { db: any }): string {
  const id = "NV-test1";
  app.db.prepare(`INSERT INTO usuarios (id, kit, nombre, puesto, empresa, ciudad, sector, nivel, busca, ofrece, nova_importado)
                  VALUES (?, 2, 'Yolanda I.', 'Product Manager', 'Acme', 'Madrid', 'Software', 'Senior', '[]', '[]', 1)`).run(id);
  return id;
}
