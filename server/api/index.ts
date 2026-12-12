// Arranque: npm start (DEMO=1 para no usar red ni Claude). Puerto 8787 (PORT para cambiarlo).
import "./env.ts";
import { fileURLToPath } from "node:url";
import { crearApp } from "./app.ts";

const PUERTO = Number(process.env.PORT ?? 8787);
const db = process.env.KITH_DB ?? fileURLToPath(new URL("../data/kith.db", import.meta.url));

// Límites de ritmo encendidos (valores en limites.ts, cambiables con KITH_LIMITE_*); KITH_LIMITES=0 los apaga.
// Fuera de la demo, el alta con Apple exige identity_token (KITH_APPLE_VERIFICAR=0 lo apaga; =1 lo fuerza también en demo).
const verificar = process.env.KITH_APPLE_VERIFICAR;
const appleVerificar = verificar === undefined || verificar === "" ? process.env.DEMO !== "1" : verificar === "1";
const app = await crearApp({ db, limites: process.env.KITH_LIMITES === "0" ? undefined : {}, appleVerificar });
app.server.listen(PUERTO, () => {
  console.log(`Kith escuchando en http://localhost:${PUERTO} (${app.cfg.demo ? "DEMO=1" : "normal"}, motor: ${app.motor.origen})`);
});
const parar = () => { app.cerrar().finally(() => process.exit(0)); };
process.on("SIGINT", parar);
process.on("SIGTERM", parar);
