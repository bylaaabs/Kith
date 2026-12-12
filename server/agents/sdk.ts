// El SDK de Anthropic y zod se cargan solo cuando de verdad se llama a Claude.
// Con DEMO=1 todo sale de cache/ y el motor real arranca aunque falte node_modules
// (un ordenador limpio sin red): Nova y las etiquetas cacheadas siguen decidiendo el matching.
import type Anthropic from "@anthropic-ai/sdk";
import type { zodOutputFormat } from "@anthropic-ai/sdk/helpers/zod";
import type { z } from "zod";

export type { Anthropic };

type Sdk = { Anthropic: typeof Anthropic; zodOutputFormat: typeof zodOutputFormat; z: typeof z };

let cargado: Promise<Sdk> | undefined;

export function sdk(): Promise<Sdk> {
  cargado ??= Promise.all([import("@anthropic-ai/sdk"), import("@anthropic-ai/sdk/helpers/zod"), import("zod")])
    .then(([a, h, zod]) => ({ Anthropic: a.default, zodOutputFormat: h.zodOutputFormat, z: zod.z }));
  // Si falla (sin dependencias), el siguiente intento vuelve a probar en vez de quedarse con el error.
  cargado.catch(() => { cargado = undefined; });
  return cargado;
}
