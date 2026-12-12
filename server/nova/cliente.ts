// Cliente de Nova Recruiter (MCP por HTTP con OAuth).
// La primera vez: `node login.ts` abre el navegador para dar permiso. El token se guarda en
// .nova-auth.json (ignorado por git) y el SDK lo renueva solo.
import { Client } from "@modelcontextprotocol/sdk/client/index.js";
import { StreamableHTTPClientTransport } from "@modelcontextprotocol/sdk/client/streamableHttp.js";
import { UnauthorizedError, type OAuthClientProvider } from "@modelcontextprotocol/sdk/client/auth.js";
import { InvalidGrantError } from "@modelcontextprotocol/sdk/server/auth/errors.js";
import { readFileSync, writeFileSync, existsSync, chmodSync } from "node:fs";
import { createServer } from "node:http";
import { execFile } from "node:child_process";
import { rutaAuth } from "./sesion.ts";

export const NOVA_MCP_URL = process.env.NOVA_MCP_URL ?? "https://staging-parallax.preview.novatalent.com/recruiter/mcp";
const PUERTO = 8765;
const REDIRECT = `http://127.0.0.1:${PUERTO}/callback`;

type Guardado = { client?: unknown; tokens?: unknown; verifier?: string };
const leer = (): Guardado => (existsSync(rutaAuth()) ? JSON.parse(readFileSync(rutaAuth(), "utf8")) : {});
function guardar(cambio: Guardado) {
  writeFileSync(rutaAuth(), JSON.stringify({ ...leer(), ...cambio }, null, 2));
  chmodSync(rutaAuth(), 0o600);
}

class ProveedorArchivo implements OAuthClientProvider {
  private interactivo: boolean;
  constructor(interactivo: boolean) { this.interactivo = interactivo; }
  get redirectUrl() { return REDIRECT; }
  get clientMetadata() {
    return { client_name: "laaabs networking", redirect_uris: [REDIRECT], grant_types: ["authorization_code", "refresh_token"], response_types: ["code"], token_endpoint_auth_method: "none" };
  }
  clientInformation() { return leer().client as never; }
  saveClientInformation(info: unknown) { guardar({ client: info }); }
  tokens() { return leer().tokens as never; }
  saveTokens(tokens: unknown) { guardar({ tokens }); }
  saveCodeVerifier(verifier: string) { guardar({ verifier }); }
  codeVerifier() {
    const v = leer().verifier;
    if (!v) throw new Error("Falta el code verifier de OAuth: repite node login.ts");
    return v;
  }
  redirectToAuthorization(url: URL) {
    if (!this.interactivo) throw new UnauthorizedError(SIN_SESION);
    console.log(`\nAbriendo el navegador para dar permiso a Nova Recruiter...\n${url.href}\n`);
    execFile("open", [url.href], () => {});
  }
}

function esperarCodigo(): Promise<string> {
  return new Promise((resolve, reject) => {
    const servidor = createServer((req, res) => {
      const u = new URL(req.url ?? "/", REDIRECT);
      const code = u.searchParams.get("code");
      const error = u.searchParams.get("error");
      res.writeHead(200, { "content-type": "text/html; charset=utf-8" });
      res.end(code ? "Listo, ya puedes cerrar esta pestaña." : `Error: ${error ?? "sin código"}`);
      servidor.close();
      if (code) resolve(code); else reject(new Error(`Nova no dio permiso: ${error ?? "sin código"}`));
    });
    servidor.listen(PUERTO, "127.0.0.1");
    setTimeout(() => { servidor.close(); reject(new Error("Sin respuesta del navegador en 3 minutos")); }, 180_000).unref();
  });
}

const SIN_SESION = "Nova Recruiter sin sesión: ejecuta `node server/nova/login.ts` una vez";

// El refresh token de Nova es de un solo uso: dos conexiones a la vez que lo renueven se pisan y la
// segunda recibe invalid_grant. Las conexiones de este proceso se hacen de una en una.
let cola: Promise<unknown> = Promise.resolve();

export function conectar(opts: { interactivo?: boolean } = {}): Promise<Client> {
  const hecho = cola.then(() => conectarSinCola(opts));
  cola = hecho.catch(() => {});
  return hecho;
}

async function conectarSinCola({ interactivo = false } = {}): Promise<Client> {
  const proveedor = new ProveedorArchivo(interactivo);
  const nuevo = () => new StreamableHTTPClientTransport(new URL(NOVA_MCP_URL), { authProvider: proveedor });
  const cliente = new Client({ name: "laaabs-networking", version: "0.1.0" });
  const transporte = nuevo();
  try {
    await cliente.connect(transporte);
    return cliente;
  } catch (e) {
    // Refresh token revocado o ya usado: no se arregla solo, hay que volver a dar permiso.
    if (e instanceof InvalidGrantError) throw new UnauthorizedError(SIN_SESION);
    if (!(e instanceof UnauthorizedError) || !interactivo) throw e;
    const code = await esperarCodigo();
    await transporte.finishAuth(code);
    const otro = new Client({ name: "laaabs-networking", version: "0.1.0" });
    await otro.connect(nuevo());
    return otro;
  }
}

// Llama a una herramienta y devuelve su JSON (las de Nova responden con un bloque de texto JSON).
// `reintentos`: el agente de Nova a veces corta una llamada ("aborted") y la repetición suele ir.
export async function llamar<T>(cliente: Client, name: string, args: Record<string, unknown>, { timeoutMs = 180_000, reintentos = 0, signal }: { timeoutMs?: number; reintentos?: number; signal?: AbortSignal } = {}): Promise<T> {
  let ultimo: unknown;
  for (let intento = 0; intento <= reintentos; intento++) {
    try {
      const r = await cliente.callTool({ name, arguments: args }, undefined, { timeout: timeoutMs, signal });
      const texto = (r.content as { type: string; text?: string }[]).find((b) => b.type === "text")?.text ?? "";
      if (r.isError) throw new Error(`Nova ${name}: ${texto.slice(0, 300)}`);
      try { return JSON.parse(texto) as T; } catch { throw new Error(`Nova ${name} no devolvió JSON: ${texto.slice(0, 200)}`); }
    } catch (e) {
      ultimo = e;
      if (signal?.aborted) break;
      if (intento < reintentos) await new Promise((r) => setTimeout(r, 800 * (intento + 1)));
    }
  }
  throw ultimo;
}
