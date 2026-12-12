// Se ejecuta antes de npm start, demo y test: instala las dependencias del motor si faltan.
// En un ordenador limpio basta con un comando. Con DEMO=1 no hacen falta: el motor carga el SDK de
// Claude solo al llamarlo y la demo sale de server/agents/cache/, así que arranca en segundos sin red.
// Sin DEMO, si no hay red, se rinde rápido (sin esperar minutos a npm) y el servidor arranca igual.
import { existsSync } from "node:fs";
import { execSync } from "node:child_process";

// `npm run demo` pone DEMO=1 en el propio script, no en "predemo": se mira también el evento.
const demo = process.env.DEMO === "1" || process.env.npm_lifecycle_event === "predemo";

for (const dir of ["server/agents"]) {
  if (existsSync(`${dir}/node_modules`)) continue;
  if (demo) {
    console.log(`Modo demo: sin instalar las dependencias de ${dir} (no se llama a Claude).`);
    continue;
  }
  console.log(`Instalando las dependencias de ${dir} (solo la primera vez)...`);
  try {
    execSync(`npm --prefix ${dir} install --silent --no-audit --no-fund --fetch-timeout=8000 --fetch-retries=0`, { stdio: "inherit", timeout: 120_000 });
  } catch {
    console.warn(`No se pudieron instalar las de ${dir}: sin Claude, el motor usa la caché y las reglas.`);
  }
}
