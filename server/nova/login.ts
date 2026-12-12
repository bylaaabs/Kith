// Una sola vez por máquina: node server/nova/login.ts
import { conectar, llamar } from "./cliente.ts";

try {
  const cliente = await conectar({ interactivo: true });
  const { tools } = await cliente.listTools();
  const { credits } = await llamar<{ credits: number }>(cliente, "credits_get", {});
  console.log(`Conectado a Nova Recruiter: ${tools.length} herramientas, ${credits} créditos.`);
  await cliente.close();
} catch (e) {
  console.error(`No se pudo conectar: ${(e as Error).message}`);
  process.exit(1);
}
