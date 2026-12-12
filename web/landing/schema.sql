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
