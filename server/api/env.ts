// Carga el .env de la raíz si existe (no versionado): ANTHROPIC_API_KEY, NOVA_API_KEY…
import { existsSync } from "node:fs";
const ruta = new URL("../../.env", import.meta.url);
if (existsSync(ruta)) process.loadEnvFile(ruta);
