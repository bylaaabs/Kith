// Claude elige el top 3 entre los preseleccionados, con un porqué citado y una primera pregunta.
// Después, un verificador sin IA comprueba que cada cita existe de verdad en la ficha que dice.
import Anthropic from "@anthropic-ai/sdk";
import { zodOutputFormat } from "@anthropic-ai/sdk/helpers/zod";
import { z } from "zod";
import { CAMPOS_CITABLES, type Persona } from "./personas.ts";
import type { Candidato } from "./preseleccion.ts";

export const MODELO = "claude-opus-5-5";

const Cita = z.object({
  persona_id: z.string(),
  campo: z.enum(CAMPOS_CITABLES),
  texto: z.string(),
});
const Recomendacion = z.object({
  persona_id: z.string(),
  porque: z.string(),
  citas: z.array(Cita),
  primera_pregunta: z.string(),
  como_respeta_su_regla: z.string(),
});
const Respuesta = z.object({ recomendaciones: z.array(Recomendacion) });

export type CitaVerificada = z.infer<typeof Cita> & { valida: boolean };
export type Match = Omit<z.infer<typeof Recomendacion>, "citas"> & { citas: CitaVerificada[]; verificada: boolean };

const SISTEMA = `Eres el motor de emparejamiento de un evento de networking profesional.
Recibes a una persona que busca algo y una lista corta de candidatos. Elige como mucho 3 con los que más le merece la pena hablar hoy.
Reglas:
- Solo personas de la lista. Si ninguna encaja de verdad, devuelve menos (o ninguna).
- El porqué en 1-2 frases, concreto, sin adjetivos vacíos.
- Cada recomendación lleva citas LITERALES copiadas carácter a carácter de las fichas (de 4 a 25 palabras cada una): al menos una de quien busca y una del candidato. Indica persona_id y campo exactos. Nunca parafrasees dentro de una cita.
- primera_pregunta: lo que quien busca puede decir al acercarse, en una frase, específica de los dos (nada de "¿a qué te dedicas?").
- como_respeta_su_regla: el candidato tiene una regla para contestar a desconocidos (p25_que_te_hace_contestar). Explica en una frase por qué esta primera pregunta la cumple.
- Escribe en español neutro.`;

function ficha(p: Persona, pistas: string[] = []): string {
  const campos = CAMPOS_CITABLES.filter((c) => p.campos[c]).map((c) => `  ${c}: ${p.campos[c]}`).join("\n");
  const extra = pistas.length ? `\n  pistas_de_la_preseleccion: ${pistas.join(" | ")}` : "";
  return `[${p.id}] ${p.nombre} · ${p.ciudad} · ${p.area} · ${p.seniority}\n${campos}${extra}`;
}

const normalizar = (s: string) =>
  s.toLowerCase().replace(/[“”«»"']/g, "").replace(/\s+/g, " ").trim().replace(/[.,;:]+$/, "");

export function verificar(recs: z.infer<typeof Recomendacion>[], porId: Map<string, Persona>, idsValidos: Set<string>): Match[] {
  return recs
    .filter((r) => idsValidos.has(r.persona_id))
    .map((r) => {
      const citas = r.citas.map((c) => {
        const fuente = porId.get(c.persona_id)?.campos[c.campo] ?? "";
        return { ...c, valida: c.texto.trim().length > 0 && normalizar(fuente).includes(normalizar(c.texto)) };
      });
      // Verificada = al menos una cita real del candidato y ninguna inventada.
      const verificada = citas.some((c) => c.valida && c.persona_id === r.persona_id) && citas.every((c) => c.valida);
      return { ...r, citas, verificada };
    });
}

export async function emparejar(quien: Persona, candidatos: Candidato[], cliente = new Anthropic()): Promise<Match[]> {
  if (candidatos.length === 0) return [];
  const usuario = `QUIEN BUSCA:\n${ficha(quien)}\n\nCANDIDATOS:\n${candidatos.map((c) => ficha(c.persona, c.pistas)).join("\n\n")}`;

  const respuesta = await cliente.messages.parse({
    model: MODELO,
    max_tokens: 16000,
    output_config: { effort: "medium", format: zodOutputFormat(Respuesta) },
    system: SISTEMA,
    messages: [{ role: "user", content: usuario }],
  });

  if (respuesta.stop_reason === "refusal") throw new Error(`Claude rechazó la petición (${respuesta.stop_details?.category ?? "sin categoría"})`);
  if (!respuesta.parsed_output) throw new Error(`Respuesta sin JSON válido (stop_reason: ${respuesta.stop_reason})`);

  const porId = new Map([quien, ...candidatos.map((c) => c.persona)].map((p) => [p.id, p]));
  return verificar(respuesta.parsed_output.recomendaciones, porId, new Set(candidatos.map((c) => c.persona.id)));
}
