// Genera la caché versionada del modo demo (cache/): etiquetas de las 200, propuestas de la semana,
// entrevistas de ejemplo y perfiles de Nova inventados. Con clave de Claude usa Claude; sin ella, el camino sin IA.
// Uso: node generar-cache.ts
import { dataset } from "./personas.ts";
import { etiquetar } from "./etiquetas.ts";
import { proponerSemana, turnoEntrevista, semanaISO, type PerfilTexto, type PropuestaMotor } from "./index.ts";
import { escribirJSON, rutaCache, hayClaude } from "./comun.ts";

const usarClaude = hayClaude();
console.log(`Generando caché ${usarClaude ? "CON Claude" : "SIN IA (reglas y plantillas)"}...`);
const { personas } = dataset();
for (const p of personas) await etiquetar(p, { usarClaude, forzar: !usarClaude || process.argv.includes("--forzar") });
console.log(`Etiquetas: ${personas.length}`);

const semana = await proponerSemana(undefined, { usarClaude, sinCache: true });
const propuestas: Record<string, PropuestaMotor[]> = Object.fromEntries(semana);
const todas = [...semana.values()].flat();
escribirJSON(rutaCache("semana.json"), {
  semana: semanaISO(), generado: new Date().toISOString(), fuente: usarClaude ? "claude" : "plantilla", propuestas,
});
const sin = [...semana.values()].filter((l) => l.length === 0).length;
console.log(`Semana: ${todas.length / 2} parejas, ${sin} personas sin propuesta, verificadas ${todas.filter((p) => p.verificada).length}/${todas.length}`);

const ejemplos = [
  { nova: null, respuestas: ["Soy desarrolladora junior en Sevilla", "Alguien senior de backend que me revise proyectos y me diga si estoy lista.", "Tengo mirada fresca y tiempo: puedo probar productos y dar feedback honesto.", "Mensajes cortos y concretos, sin plantillas."] },
];
const entrevistas = [];
for (const ej of ejemplos) {
  const historial: { quien: "agente" | "yo"; texto: string }[] = [];
  let r = await turnoEntrevista(historial, ej.nova);
  for (const resp of ej.respuestas) {
    if (r.terminado || !r.pregunta) break;
    historial.push({ quien: "agente", texto: r.pregunta }, { quien: "yo", texto: resp });
    r = await turnoEntrevista(historial, ej.nova);
  }
  entrevistas.push({ nova: ej.nova?.id ?? null, historial, resultado: r });
}
escribirJSON(rutaCache("entrevistas.json"), entrevistas);
console.log(`Entrevistas de ejemplo: ${entrevistas.length} (${entrevistas.filter((e) => e.resultado.terminado).length} terminadas)`);
