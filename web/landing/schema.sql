-- Altas de la landing. Se aplica con: npm run db:local / npm run db:remote
CREATE TABLE IF NOT EXISTS altas (
  id          INTEGER PRIMARY KEY AUTOINCREMENT,
  email       TEXT NOT NULL UNIQUE,
  nombre      TEXT NOT NULL,
  rol         TEXT NOT NULL,          -- profesional | local | eventos
  ciudad      TEXT,
  busca       TEXT,                   -- qué busca ahora (como P9-P11 del dataset)
  ofrece      TEXT,                   -- qué puede ofrecer (como P22)
  pro         TEXT,                   -- si | quiza | no  (¿pagaría 9 €/mes?)
  origen      TEXT,                   -- ?src= del QR, tag o enlace
  creado      TEXT NOT NULL DEFAULT (datetime('now')),
  actualizado TEXT NOT NULL DEFAULT (datetime('now'))
);

-- Contadores anónimos de la landing para el embudo del panel (visita → formulario abierto → alta).
-- Sin IP, sin cookies, sin identificadores: solo cuántas veces por día, tipo y origen.
CREATE TABLE IF NOT EXISTS eventos (
  dia    TEXT NOT NULL,                -- YYYY-MM-DD (UTC)
  tipo   TEXT NOT NULL,                -- visita | formulario
  origen TEXT NOT NULL DEFAULT '',     -- ?src= / utm_* normalizado
  n      INTEGER NOT NULL DEFAULT 0,
  PRIMARY KEY (dia, tipo, origen)
);

-- Los mismos contadores por hora (UTC), para poder dar las últimas 24 h. tipo: visita | formulario | unico (primer
-- visitante del día por origen) | unico_total (primer visitante del día). Sin IP ni identificadores.
CREATE TABLE IF NOT EXISTS eventos_hora (
  hora   TEXT NOT NULL,                -- YYYY-MM-DD HH (UTC)
  tipo   TEXT NOT NULL,
  origen TEXT NOT NULL DEFAULT '',
  n      INTEGER NOT NULL DEFAULT 0,
  PRIMARY KEY (hora, tipo, origen)
);
