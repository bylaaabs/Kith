// npm run tunel: arranca el servidor y un quick tunnel de Cloudflare, e imprime la URL para pegar en la app.
import { spawn } from "node:child_process";

const PUERTO = process.env.PORT ?? "8787";
const servidor = spawn(process.execPath, ["server/api/index.ts"], { stdio: "inherit", env: process.env });

let tunel: ReturnType<typeof spawn> | undefined;
setTimeout(() => {
  tunel = spawn("cloudflared", ["tunnel", "--url", `http://localhost:${PUERTO}`], { stdio: ["ignore", "pipe", "pipe"] });
  tunel.on("error", () => console.error("No encuentro cloudflared. Instálalo con: brew install cloudflared"));
  let dicha = false;
  const leer = (b: Buffer) => {
    const url = b.toString().match(/https:\/\/[a-z0-9-]+\.trycloudflare\.com/)?.[0];
    if (url && !dicha) {
      dicha = true;
      console.log(`\n  URL pública para la app:  ${url}\n  (tarda ~20 s en responder la primera vez)  Prueba:  curl ${url}/api/salud\n`);
    }
  };
  tunel.stdout?.on("data", leer);
  tunel.stderr?.on("data", leer);
}, 800);

const parar = () => { tunel?.kill(); servidor.kill(); process.exit(0); };
process.on("SIGINT", parar);
process.on("SIGTERM", parar);
servidor.on("exit", (c) => { tunel?.kill(); process.exit(c ?? 0); });
