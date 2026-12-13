// SQLite (node:sqlite). Se crea y se siembra al arrancar: personas del kit, locales y el evento de hoy.
import { DatabaseSync } from "node:sqlite";
import { dataset, sectorDe } from "./kit.ts";
import { LOCALES, NOVA_HOUSE } from "./locales.ts";

export type DB = DatabaseSync;

const ESQUEMA = `
CREATE TABLE IF NOT EXISTS usuarios (
  id TEXT PRIMARY KEY, kit INTEGER NOT NULL DEFAULT 0, apple_user TEXT UNIQUE, email TEXT,
  nombre TEXT NOT NULL, puesto TEXT NOT NULL DEFAULT '', empresa TEXT NOT NULL DEFAULT '', ciudad TEXT NOT NULL DEFAULT '',
  sector TEXT NOT NULL DEFAULT '', nivel TEXT NOT NULL DEFAULT '', foto_url TEXT,
  busca TEXT NOT NULL DEFAULT '[]', ofrece TEXT NOT NULL DEFAULT '[]', regla TEXT, nova_importado INTEGER NOT NULL DEFAULT 0,
  disponibilidad TEXT, contacto TEXT
);
CREATE TABLE IF NOT EXISTS tokens (token TEXT PRIMARY KEY, usuario TEXT NOT NULL, creado INTEGER NOT NULL);
CREATE TABLE IF NOT EXISTS propuestas (
  id TEXT PRIMARY KEY, a TEXT NOT NULL, b TEXT NOT NULL, semana TEXT NOT NULL, evento TEXT,
  puntuacion REAL NOT NULL DEFAULT 0, porque_a TEXT NOT NULL, porque_b TEXT NOT NULL, pregunta TEXT NOT NULL,
  citas TEXT NOT NULL DEFAULT '[]', verificada INTEGER NOT NULL DEFAULT 1,
  resp_a INTEGER, resp_b INTEGER, quedada_id TEXT, creada INTEGER NOT NULL,
  encaje_a INTEGER, encaje_b INTEGER
);
CREATE TABLE IF NOT EXISTS quedadas (
  id TEXT PRIMARY KEY, propuesta_id TEXT NOT NULL, a TEXT NOT NULL, b TEXT NOT NULL,
  estado TEXT NOT NULL DEFAULT 'eligiendo', local TEXT, hora TEXT, propuesta_por TEXT,
  llegado_a INTEGER NOT NULL DEFAULT 0, llegado_b INTEGER NOT NULL DEFAULT 0, ni_a TEXT, ni_b TEXT, creada INTEGER NOT NULL,
  acepta_a INTEGER NOT NULL DEFAULT 0, acepta_b INTEGER NOT NULL DEFAULT 0
);
CREATE TABLE IF NOT EXISTS conexiones (
  id TEXT PRIMARY KEY, a TEXT NOT NULL, b TEXT NOT NULL, donde TEXT NOT NULL, cuando TEXT NOT NULL,
  pregunta TEXT, origen TEXT NOT NULL, quedada_id TEXT, servido_a INTEGER, servido_b INTEGER, comunidad TEXT
);
CREATE TABLE IF NOT EXISTS taps (de TEXT NOT NULL, a TEXT NOT NULL, en INTEGER NOT NULL, PRIMARY KEY (de, a));
CREATE TABLE IF NOT EXISTS locales (
  id TEXT PRIMARY KEY, nombre TEXT NOT NULL, barrio TEXT NOT NULL, lat REAL NOT NULL, lon REAL NOT NULL,
  patrocinado INTEGER NOT NULL DEFAULT 0, puja REAL NOT NULL DEFAULT 0, oferta TEXT, foto_url TEXT
);
CREATE TABLE IF NOT EXISTS eventos (id TEXT PRIMARY KEY, nombre TEXT NOT NULL, lugar TEXT NOT NULL, lat REAL, lon REAL, actual INTEGER NOT NULL DEFAULT 0);
CREATE TABLE IF NOT EXISTS inscritos (evento TEXT NOT NULL, usuario TEXT NOT NULL, PRIMARY KEY (evento, usuario));
CREATE TABLE IF NOT EXISTS checkins (evento TEXT NOT NULL, usuario TEXT NOT NULL, en INTEGER NOT NULL, PRIMARY KEY (evento, usuario));
CREATE TABLE IF NOT EXISTS registros (
  email TEXT PRIMARY KEY, nombre TEXT NOT NULL, comunidad TEXT NOT NULL, usuario TEXT NOT NULL, en INTEGER NOT NULL
);
CREATE TABLE IF NOT EXISTS presentaciones (
  id TEXT PRIMARY KEY, conexion_id TEXT NOT NULL, presenta TEXT NOT NULL, a_quien TEXT NOT NULL, presentado TEXT NOT NULL,
  porque TEXT NOT NULL, cita TEXT NOT NULL DEFAULT '{}', estado TEXT NOT NULL DEFAULT 'sugerida',
  con_cafe INTEGER NOT NULL DEFAULT 0, pedida INTEGER NOT NULL DEFAULT 0, quedada_id TEXT, creada INTEGER NOT NULL
);
CREATE TABLE IF NOT EXISTS presentaciones_hechas (conexion_id TEXT PRIMARY KEY);
CREATE TABLE IF NOT EXISTS bloqueos (
  usuario TEXT NOT NULL, bloqueado TEXT NOT NULL, presentacion_id TEXT, denuncia INTEGER NOT NULL DEFAULT 1, en INTEGER NOT NULL,
  PRIMARY KEY (usuario, bloqueado)
);
CREATE TABLE IF NOT EXISTS gracias (
  id TEXT PRIMARY KEY, conexion_id TEXT NOT NULL, de TEXT NOT NULL, a TEXT NOT NULL, rasgos TEXT NOT NULL,
  texto TEXT, reaccion TEXT, creada INTEGER NOT NULL, UNIQUE(conexion_id, de)
);
CREATE TABLE IF NOT EXISTS gasto_usuario (usuario TEXT NOT NULL, dia TEXT NOT NULL, usd REAL NOT NULL DEFAULT 0, PRIMARY KEY (usuario, dia));
CREATE TABLE IF NOT EXISTS agitados (
  id INTEGER PRIMARY KEY AUTOINCREMENT, evento TEXT NOT NULL, usuario TEXT NOT NULL, en INTEGER NOT NULL,
  recibido INTEGER NOT NULL, con TEXT, propuesta_id TEXT
);
`;

// Personas del kit que ya están en el evento (para que la sala no salga vacía).
const ASISTENTES_KIT = 40;

export function abrirDB(ruta: string): DB {
  const db = new DatabaseSync(ruta);
  db.exec("PRAGMA journal_mode = WAL; PRAGMA foreign_keys = OFF;");
  db.exec(ESQUEMA);
  // BD de antes de los encajes: añade las columnas.
  for (const c of ["encaje_a", "encaje_b"]) {
    try { db.exec(`ALTER TABLE propuestas ADD COLUMN ${c} INTEGER`); } catch { /* ya existe */ }
  }
  // BD de antes del evento con geocerca.
  for (const c of ["lat", "lon"]) {
    try { db.exec(`ALTER TABLE eventos ADD COLUMN ${c} REAL`); } catch { /* ya existe */ }
  }
  // BD de antes de la hora de los eventos (ms epoch) y de su comunidad.
  for (const c of ["empieza INTEGER", "termina INTEGER", "comunidad TEXT"]) {
    try { db.exec(`ALTER TABLE eventos ADD COLUMN ${c}`); } catch { /* ya existe */ }
  }
  // BD de antes de la disponibilidad y de las quedadas que propone Kith.
  let comunidadesNueva = false;
  for (const [t, c] of [["usuarios", "disponibilidad TEXT"], ["quedadas", "acepta_a INTEGER NOT NULL DEFAULT 0"], ["quedadas", "acepta_b INTEGER NOT NULL DEFAULT 0"],
    ["usuarios", `comunidades TEXT NOT NULL DEFAULT '["nova"]'`], ["usuarios", "contacto TEXT"], ["conexiones", "comunidad TEXT"],
    // Zona (~200 m) que manda la app para los minutos andando; nunca la posición exacta.
    ["usuarios", "zona_lat REAL"], ["usuarios", "zona_lon REAL"], ["usuarios", "zona_en INTEGER"],
    // Agitar fuera de un evento: dónde se agitó, solo mientras se busca pareja (se borra al cerrar la fila).
    ["agitados", "lat REAL"], ["agitados", "lon REAL"], ["agitados", "precision REAL"]]) {
    try {
      db.exec(`ALTER TABLE ${t} ADD COLUMN ${c}`);
      if (c.startsWith("comunidades")) comunidadesNueva = true;
    } catch { /* ya existe */ }
  }
  // Los reales que ya estaban dados de alta vinieron por la sala (Claude Community Madrid); el kit es de Nova.
  if (comunidadesNueva) db.exec(`UPDATE usuarios SET comunidades = '["claude-community-madrid"]' WHERE kit = 0`);
  sembrar(db);
  // Fuera de sembrar(): una BD sembrada antes del modo evento también lo tiene.
  db.prepare("INSERT OR IGNORE INTO eventos (id, nombre, lugar, lat, lon, actual) VALUES ('E001', 'Hackathon Claude × Nova', 'Nova House, C/ de Aranjuez, Madrid', ?, ?, 1)").run(NOVA_HOUSE.lat, NOVA_HOUSE.lon);
  // BD sembrada con las coordenadas aproximadas: el evento y los locales pasan a las comprobadas (la ruta lleva a la puerta).
  db.prepare("UPDATE eventos SET lat = ?, lon = ? WHERE id = 'E001' AND lat = 40.459 AND lon = -3.7").run(NOVA_HOUSE.lat, NOVA_HOUSE.lon);
  const fijaL = db.prepare("UPDATE locales SET nombre = ?, barrio = ?, lat = ?, lon = ?, oferta = ? WHERE id = ?");
  for (const l of LOCALES) fijaL.run(l.nombre, l.barrio, l.lat, l.lon, l.oferta ?? null, l.id);
  if (!db.prepare("SELECT 1 FROM checkins WHERE evento = 'E001' LIMIT 1").get()) {
    const insC = db.prepare("INSERT OR IGNORE INTO checkins VALUES ('E001', ?, ?)");
    for (const p of dataset.personas.slice(0, ASISTENTES_KIT)) insC.run(p.id, Date.now());
  }
  sembrarEventos(db);
  // El evento E001 es de Claude Community Madrid: sus asistentes del kit están también en esa comunidad.
  const enEvento = db.prepare("UPDATE usuarios SET comunidades = ? WHERE id = ? AND kit = 1");
  for (const p of dataset.personas.slice(0, ASISTENTES_KIT)) enEvento.run(JSON.stringify(["nova", "claude-community-madrid"]), p.id);
  return db;
}

// Eventos con hora (ms epoch) y comunidad. E001 está en curso durante la demo; E002 y E003 son futuros y traen inscritos del kit.
const EVENTOS = [
  { id: "E001", empieza: "2026-12-11T18:00:00+01:00", termina: "2026-12-13T20:00:00+01:00", comunidad: "claude-community-madrid" },
  { id: "E002", nombre: "Claude Community Madrid · Encuentro de enero", empieza: "2027-01-14T19:00:00+01:00", termina: "2027-01-14T21:30:00+01:00", comunidad: "claude-community-madrid", inscritos: [0, 30] },
  { id: "E003", nombre: "Nova · Noche de talento", empieza: "2027-01-28T19:30:00+01:00", termina: "2027-01-28T22:00:00+01:00", comunidad: "nova", inscritos: [20, 50] },
] as const;

function sembrarEventos(db: DB) {
  const lugar = "Nova House, C/ de Aranjuez, Madrid";
  for (const e of EVENTOS) {
    if ("nombre" in e) db.prepare("INSERT OR IGNORE INTO eventos (id, nombre, lugar, lat, lon, actual) VALUES (?, ?, ?, ?, ?, 0)").run(e.id, e.nombre, lugar, NOVA_HOUSE.lat, NOVA_HOUSE.lon);
    db.prepare("UPDATE eventos SET empieza = ?, termina = ?, comunidad = ? WHERE id = ? AND empieza IS NULL").run(Date.parse(e.empieza), Date.parse(e.termina), e.comunidad, e.id);
    if ("inscritos" in e) {
      const ins = db.prepare("INSERT OR IGNORE INTO inscritos VALUES (?, ?)");
      for (const p of dataset.personas.slice(e.inscritos[0], e.inscritos[1])) ins.run(e.id, p.id);
    }
  }
}

function sembrar(db: DB) {
  const hay = db.prepare("SELECT COUNT(*) AS n FROM usuarios WHERE kit = 1").get() as { n: number };
  if (hay.n > 0) return;
  db.exec("BEGIN");
  const ins = db.prepare(`INSERT OR IGNORE INTO usuarios (id, kit, nombre, puesto, empresa, ciudad, sector, nivel, busca, ofrece, regla)
    VALUES (?, 1, ?, ?, ?, ?, ?, ?, ?, ?, ?)`);
  for (const p of dataset.personas) {
    const busca = [p.campos.p11_conexiones_que_buscas, p.campos.p09_reto_profesional].filter(Boolean);
    const ofrece = p.campos.p22_puede_ayudar.split(";").map((s) => s.trim()).filter(Boolean);
    ins.run(p.id, p.nombre, p.campos.rol_actual, p.empresaActual?.empresa ?? "", p.ciudad, sectorDe.get(p.id) || p.area,
      p.seniority, JSON.stringify(busca), JSON.stringify(ofrece), p.campos.p25_que_te_hace_contestar || null);
  }
  const insL = db.prepare("INSERT OR IGNORE INTO locales VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)");
  for (const l of LOCALES) insL.run(l.id, l.nombre, l.barrio, l.lat, l.lon, l.patrocinado ? 1 : 0, l.puja, l.oferta ?? null, l.foto_url ?? null);
  db.exec("COMMIT");
}
