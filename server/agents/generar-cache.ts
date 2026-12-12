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

const nova: PerfilTexto[] = [
  { id: "NOVA-DEMO-1", nombre: "Lucía Ferrer", rol: "Product Manager en una scaleup de movilidad", nivel: "Senior", ciudad: "Madrid", sector: "Movilidad",
    trayectoria: "Ocho años en producto digital: empezó en consultoría y pasó a producto en una startup de movilidad urbana", empresa: "Movilia", busca: [], ofrece: [] },
  { id: "NOVA-DEMO-2", nombre: "Marc Soler", rol: "Desarrollador backend", nivel: "Junior", ciudad: "Barcelona", sector: "Tecnología",
    trayectoria: "Bootcamp de desarrollo web tras cinco años en hostelería; primer empleo como backend en una agencia", empresa: "Agencia Delta", busca: [], ofrece: [] },
];
escribirJSON(rutaCache("nova-demo.json"), nova);

const ejemplos = [
  { nova: nova[0], respuestas: ["Un head of product que haya escalado un equipo de 3 a 15 PMs y me cuente qué cambia.", "Puedo ayudar a quien venga de consultoría a pasar a producto. También reviso roadmaps.", "Que me digan en la primera línea por qué yo y qué quieren preguntarme."] },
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
