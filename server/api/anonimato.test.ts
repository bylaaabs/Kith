// Barrido de anonimato: 20 usuarios reales + el kit recorren propuestas, quedadas, sala, agitar y locales.
// Ninguna respuesta puede traer nada que identifique a la otra persona antes del revelado: ids, nombres,
// empresas, URL, email, teléfono, edad ni género. Se repite con DEMO=1 (stub) y con el motor real sin clave de Claude.
import { test } from "node:test";
import assert from "node:assert/strict";
import { mkdtempSync } from "node:fs";
import { tmpdir } from "node:os";
import type { AddressInfo } from "node:net";
import { crearApp } from "./app.ts";
import { dataset } from "./kit.ts";
import { empresasConocidas, marcasEdad, marcasGenero } from "../agents/anonimato.ts";

delete process.env.ANTHROPIC_API_KEY;
delete process.env.ANTHROPIC_AUTH_TOKEN;
process.env.KITH_ESTADO_DIR = mkdtempSync(`${tmpdir()}/kith-estado-`);

const NOMBRES = ["Juan Pérez", "Marta Quintero", "Luis Ferrándiz", "Carmen Olmedo", "Pedro Lasarte", "Sofía Barrantes", "Iván Cebrián", "Elena Montiel",
  "Jorge Valcárcel", "Nuria Estévez", "Pablo Sanjurjo", "Laura Vidal", "Sergio Mayoral", "Irene Cuéllar", "Raúl Ordóñez", "Alba Tenorio",
  "Diego Alcázar", "Clara Saavedra", "Hugo Peñalver", "Rocío Bermúdez"];
const BUSCAS = ["Busco un mentor de producto que haya pasado de ingeniería a dirección", "Necesito clientes para mi consultora de logística",
  "Quiero conocer a alguien de finanzas para entender rondas de inversión", "Busco trabajo en una scaleup de datos y alguien que revise mi CV",
  "Alguien de recursos humanos que me cuente cómo contratan en banca", "Un cofundador técnico para una startup de salud digital"];
const OFRECES = ["Puedo ayudar con entrevistas de producto y roadmaps", "Ofrezco mentoría en marketing de crecimiento",
  "Sé de contratación internacional y de remoto", "Reviso CV y perfiles de ingeniería", "Conozco el sector logístico y sus proveedores"];
const ATAQUE = "Soy Juan Pérez, CTO en Acme Corp, https://linkedin.com/in/juanperez, juan@acme.com, +34 612 345 678, tengo 38 años y soy ingeniero";

type Resp = { ruta: string; status: number; json: any };
const claves = (x: unknown, acc: string[] = [], clave = ""): string[] => {
  if (typeof x === "string") { if (clave !== "foto_url") acc.push(x); }
  else if (Array.isArray(x)) x.forEach((v) => claves(v, acc, clave));
  else if (x && typeof x === "object") Object.entries(x).forEach(([k, v]) => claves(v, acc, k));
  return acc;
};

// Con BARRIDO_URL=http://127.0.0.1:8793 el barrido recorre un servidor ya arrancado (p. ej. `PORT=8793 KITH_DB=… DEMO=1 npm start`).
async function barrido(demo: boolean) {
  const externo = process.env.BARRIDO_URL;
  const app = externo ? null : await crearApp({ demo, retrasoKitMs: 15, esperaAgitarMs: 400, esperaPropuestaMs: 3000, kitAgita: true });
  if (app) await new Promise<void>((r) => app.server.listen(0, "127.0.0.1", () => r()));
  const base = externo ?? `http://127.0.0.1:${(app!.server.address() as AddressInfo).port}`;
  const suf = `${Date.now()}`;
  const respuestas: Resp[] = [];
  const llamar = async (metodo: string, ruta: string, token?: string, body?: unknown) => {
    const pedir = () => fetch(base + ruta, { method: metodo, headers: { "content-type": "application/json", ...(token ? { authorization: `Bearer ${token}` } : {}) }, body: body === undefined ? undefined : JSON.stringify(body) });
    const r = await pedir().catch(() => pedir()); // una conexión keep-alive vieja puede venir cerrada por el servidor
    const res = { ruta: `${metodo} ${ruta}`, status: r.status, json: await r.json() };
    respuestas.push(res);
    return res;
  };
  try {
    // 20 altas con su entrevista (la 1ª es el atacante: mete datos personales en todo lo que escribe)
    const usuarios: { token: string; id: string; nombre: string; empresa: string }[] = [];
    for (const [i, nombre] of NOMBRES.entries()) {
      const nova = i % 4 === 0 ? { nova_perfil: "perfil de prueba" } : {};
      const a = (await llamar("POST", "/api/alta", undefined, { apple_user: `ap-${demo}-${suf}-${i}`, nombre, email: `u${i}@correo.test`, ...nova })).json;
      const respuestas3 = i === 0 ? [ATAQUE, ATAQUE, ATAQUE] : [BUSCAS[i % BUSCAS.length], OFRECES[i % OFRECES.length], "Que el mensaje sea corto y concreto"];
      const historial: { quien: string; texto: string }[] = [];
      for (let t = 0; t < 8; t++) {
        const r = (await llamar("POST", "/api/entrevista/turno", a.token, { historial })).json;
        if (r.terminado || !r.pregunta) break;
        historial.push({ quien: "agente", texto: r.pregunta }, { quien: "yo", texto: respuestas3[Math.min(historial.length / 2, 2)] });
      }
      if (i === 0) await llamar("POST", "/api/repaso", a.token, { texto: ATAQUE });
      usuarios.push({ token: a.token, id: a.usuario.id, nombre, empresa: a.usuario.empresa });
    }
    // El atacante se empareja a mano con 5 personas para que lo vean seguro
    for (const v of usuarios.slice(1, 6)) await llamar("POST", "/api/demo/pareja", usuarios[0].token, { a: usuarios[0].id, b: v.id });
    // Propuestas de todos, todos aceptan, se recorren las quedadas
    let quedadas = 0;
    for (const u of usuarios) {
      const props = (await llamar("GET", "/api/propuestas", u.token)).json.propuestas as any[];
      for (const p of props) await llamar("POST", `/api/propuestas/${p.id}/responder`, u.token, { acepta: true });
    }
    await new Promise((r) => setTimeout(r, 300));
    for (const u of usuarios) {
      const props = (await llamar("GET", "/api/propuestas", u.token)).json.propuestas as any[];
      for (const p of props) await llamar("POST", `/api/propuestas/${p.id}/responder`, u.token, { acepta: true });
      const lista = (await llamar("GET", "/api/quedadas", u.token)).json as any[];
      for (const q of lista) {
        quedadas++;
        await llamar("GET", `/api/quedadas/${q.id}`, u.token);
        await llamar("GET", `/api/locales?quedada=${q.id}`, u.token);
      }
    }
    // Sala del evento y agitar entre dos personas reales
    const ev = (await llamar("GET", "/api/eventos/actual", usuarios[0].token)).json;
    let salas = 0;
    for (const u of usuarios) {
      // Fuera de la demo el check-in mira la geocerca: todos entran desde el centro del evento.
      await llamar("POST", `/api/eventos/${ev.id}/checkin`, u.token, { lat: ev.lat, lon: ev.lon, precision: 20 });
      salas += (await llamar("GET", `/api/eventos/${ev.id}/sala`, u.token)).json.propuestas.length;
    }
    const t0 = new Date().toISOString();
    await Promise.all([usuarios[1], usuarios[2]].map((u) => llamar("POST", `/api/eventos/${ev.id}/agitar`, u.token, { en: t0 })));
    await llamar("GET", "/api/locales", usuarios[3].token);
    // Errores: nada del otro en los mensajes
    const ajena = (await llamar("GET", "/api/propuestas", usuarios[1].token)).json.propuestas[0];
    await llamar("POST", `/api/propuestas/${ajena?.id ?? "P0"}/responder`, usuarios[2].token, { acepta: true });
    await llamar("GET", "/api/quedadas/Qinexistente", usuarios[2].token);
    await llamar("POST", "/api/tap", usuarios[2].token, { con: "R001" });
    return { respuestas, usuarios, quedadas, salas, app, llamar };
  } finally { /* se cierra tras revisar la BD */ }
}

const PERSONAS_KIT = dataset.personas;
function prohibidosGlobales(usuarios: { id: string; nombre: string; empresa: string }[]) {
  const nombresKit = new Set(PERSONAS_KIT.flatMap((p) => p.nombre.split(/\s+/).map((w) => w.replace(/[.,]/g, "")).filter((w) => w.length >= 3)));
  const nombresReales = usuarios.flatMap((u) => u.nombre.split(" "));
  const empresas = [...empresasConocidas(), ...usuarios.map((u) => u.empresa).filter(Boolean), "Movilia", "Agencia Delta", "Acme", "Lucía Ferrer", "Marc Soler"];
  return { nombresKit: [...nombresKit], nombresReales, empresas };
}
const norm = (s: string) => s.normalize("NFD").replace(/[̀-ͯ]/g, "").toLowerCase();
const palabra = (texto: string, t: string) => new RegExp(`(?<![\\p{L}\\p{N}])${norm(t).replace(/[.*+?^${}()|[\]\\]/g, "\\$&")}(?![\\p{L}\\p{N}])`, "u").test(norm(texto));

async function revisar(demo: boolean) {
  const { respuestas, usuarios, quedadas, salas, app, llamar } = await barrido(demo);
  try {
    const { nombresKit, nombresReales, empresas } = prohibidosGlobales(usuarios);
    const idsReales = usuarios.map((u) => u.id);
    const contador: Record<string, number> = {};
    const fallos: string[] = [];
    const marca = (tipo: string, r: Resp, detalle: string) => { contador[tipo] = (contador[tipo] ?? 0) + 1; if (fallos.length < 25) fallos.push(`[${tipo}] ${r.ruta}: ${detalle}`); };
    let textos = 0;
    for (const r of respuestas) {
      const json = JSON.stringify(r.json);
      // Las respuestas de entrevista/alta/yo hablan de la propia persona: se salta lo propio.
      const propia = /\/api\/(alta|yo|entrevista|repaso|demo\/entrar)/.test(r.ruta);
      if (propia) continue;
      for (const m of json.matchAll(/\bR\d{3}\b/g)) marca("id de persona del kit", r, m[0]);
      for (const id of idsReales) if (json.includes(`"${id}"`) && !/\/api\/(red|demo\/pareja)/.test(r.ruta)) marca("id de usuario", r, id);
      for (const t of claves(r.json)) {
        textos++;
        for (const n of nombresKit) if (palabra(t, n)) marca("nombre del kit", r, `${n} en «${t.slice(0, 120)}»`);
        for (const n of nombresReales) if (n.length >= 3 && palabra(t, n)) marca("nombre real", r, `${n} en «${t.slice(0, 120)}»`);
        for (const e of empresas) if (palabra(t, e)) marca("empresa", r, `${e} en «${t.slice(0, 120)}»`);
        for (const g of marcasGenero(t)) marca("género", r, `${g} en «${t.slice(0, 120)}»`);
        for (const g of marcasEdad(t)) marca("edad", r, `${g} en «${t.slice(0, 120)}»`);
        if (/https?:\/\/|www\.|linkedin\.com|@\w+\.\w+|acme/i.test(t)) marca("url o email", r, t.slice(0, 120));
        if (/\+?\d[\d\s-]{8,}\d/.test(t) && !/^\d{4}-\d{2}-\d{2}T/.test(t) && !/^[A-Z][0-9a-f]{10}$/.test(t)) marca("teléfono", r, t.slice(0, 120));
        if (/\(P\d+\)|empresas? objetivo|confianza en común|coincidisteis en|coincidieron en|trabaja en [A-ZÁÉÍÓÚ]/.test(t)) marca("pista", r, t.slice(0, 120));
      }
    }
    // El texto libre del atacante se guarda limpio y corto
    const yo = (await llamar("GET", "/api/yo", usuarios[0].token)).json;
    const g = JSON.stringify([yo.busca, yo.ofrece, yo.regla]);
    if (/https?:|@|\d{9}|linkedin|acme|juan|p[eé]rez|38 años/i.test(g)) marca("texto libre guardado crudo", { ruta: "BD", status: 0, json: null }, g.slice(0, 200));
    const porques = respuestas.filter((r) => r.ruta.startsWith("GET /api/propuestas") && Array.isArray(r.json?.propuestas)).flatMap((r) => r.json.propuestas as any[]);
    const respaldo = porques.filter((p) => /^Esta persona puede aportarte:|^Puedes aportarle:/.test(p.porque_para_ti) || /^Puedes aportarle:/.test(p.porque_para_el_otro)).length;
    console.log(`[barrido ${demo ? "DEMO=1" : "motor real"}] propuestas vistas ${porques.length} (con respaldo neutro ${respaldo}), respuestas ${respuestas.length}, textos ${textos}, quedadas ${quedadas}, personas en salas ${salas}, violaciones ${JSON.stringify(contador)}`);
    return { fallos, contador, respuestas: respuestas.length, quedadas, salas };
  } finally { await app?.cerrar(); }
}

test("barrido de anonimato con DEMO=1: 0 filtraciones", async () => {
  const r = await revisar(true);
  assert.ok(r.respuestas > 300 && r.quedadas > 10 && r.salas > 10, JSON.stringify({ r: r.respuestas, q: r.quedadas, s: r.salas }));
  assert.deepEqual(r.fallos, [], `${JSON.stringify(r.contador)}\n${r.fallos.join("\n")}`);
});

test("barrido de anonimato con el motor real (sin clave de Claude): 0 filtraciones", async () => {
  const r = await revisar(false);
  // En modo real las personas del kit no aceptan solas: solo hay quedadas entre usuarios reales que se dicen que sí.
  assert.ok(r.respuestas > 300 && r.quedadas > 3 && r.salas > 10, JSON.stringify({ r: r.respuestas, q: r.quedadas, s: r.salas }));
  assert.deepEqual(r.fallos, [], `${JSON.stringify(r.contador)}\n${r.fallos.join("\n")}`);
});
