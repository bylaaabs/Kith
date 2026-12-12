// Se ejecuta antes de npm start, demo y test: instala las dependencias del motor si faltan.
// En un ordenador limpio basta con un comando. Sin red, el servidor arranca igual con el motor stub.
import { existsSync } from "node:fs";
import { execSync } from "node:child_process";

for (const dir of ["server/agents"]) {
  if (existsSync(`${dir}/node_modules`)) continue;
  console.log(`Instalando las dependencias de ${dir} (solo la primera vez)...`);
  try {
    execSync(`npm --prefix ${dir} install --silent --no-audit --no-fund`, { stdio: "inherit" });
  } catch {
    console.warn(`No se pudieron instalar las de ${dir}: el servidor arranca con el motor stub.`);
  }
}
