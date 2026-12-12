// Kit de Nova versionado en server/data/kit/. El motor (server/agents/personas.ts) lo lee por NOVA_KIT_DIR.
import { readFileSync } from "node:fs";
import { fileURLToPath } from "node:url";
import path from "node:path";

const here = path.dirname(fileURLToPath(import.meta.url));
export const KIT_DIR = path.join(here, "../data/kit");
process.env.NOVA_KIT_DIR ??= KIT_DIR;

const { cargarDataset } = await import("../agents/personas.ts");
export type { Persona, Relacion } from "../agents/personas.ts";

type Fila = Record<string, string | null>;
const respuestas = JSON.parse(readFileSync(path.join(process.env.NOVA_KIT_DIR, "respuestas.json"), "utf8")) as Fila[];

export const dataset = cargarDataset();
export const sectorDe = new Map(respuestas.map((r) => [r.id ?? "", r.sector ?? ""]));
