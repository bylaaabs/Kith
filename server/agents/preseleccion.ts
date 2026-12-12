// Preselección sin IA: de toda la sala, los candidatos con más señales para quien busca.
// Barata y explicable: cada punto lleva su "pista" para que Claude (y el jurado) vean de dónde sale.
import type { Persona, Relacion, Etapa } from "./personas.ts";

export type Candidato = { persona: Persona; puntos: number; pistas: string[] };

const VACIAS = new Set(("de la que el en y a los las del se por un una para con no mi me es lo como más mas o al sus su ya " +
  "pero si sí le muy sin sobre este esta ese eso hay ser han he ha qué que cómo alguien gente persona personas algo " +
  "empresa empresas anos pais trabajo trabajar mismo misma otros otras otro otra sector cosas tiempo donde cuando quiero busco " +
  "the and of to in for with my i also").split(/\s+/));

export function palabras(texto: string): Set<string> {
  return new Set(
    texto.toLowerCase().normalize("NFD").replace(/[̀-ͯ]/g, "")
      .split(/[^a-z0-9]+/).filter((w) => w.length > 3 && !VACIAS.has(w)),
  );
}

function solapan(a: Etapa, b: Etapa): boolean {
  if (a.empresa_id !== b.empresa_id) return false;
  const fin = (e: Etapa) => e.fin ?? "9999-12";
  return a.inicio <= fin(b) && b.inicio <= fin(a);
}

// Solo gente con una comunidad en común. Simétrico: si cualquiera de los dos no tiene comunidades, no se filtra.
export function compartenComunidad(a: Persona, b: Persona): boolean {
  if (!a.comunidades?.length || !b.comunidades?.length) return true;
  return b.comunidades.some((c) => a.comunidades!.includes(c));
}

export function preseleccionar(quien: Persona, sala: Persona[], relaciones: Relacion[], max = 12): Candidato[] {
  const ciudad = palabras(quien.ciudad);
  const busca = new Set([...palabras(`${quien.campos.p09_reto_profesional} ${quien.campos.p11_conexiones_que_buscas}`)].filter((w) => !ciudad.has(w)));
  const quiereMentor = /mentor/i.test(quien.campos.p10_objetivos);

  const resultado = sala.filter((p) => p.id !== quien.id && compartenComunidad(quien, p)).map((p): Candidato => {
    const pistas: string[] = [];
    let puntos = 0;

    const ofrece = palabras(`${p.campos.rol_actual} ${p.campos.trayectoria} ${p.campos.p22_tema_mentoria} ${p.area}`);
    const comunes = [...busca].filter((w) => ofrece.has(w));
    if (comunes.length) { puntos += comunes.length; pistas.push(`lo que busca encaja con su perfil: ${comunes.slice(0, 6).join(", ")}`); }

    if (p.empresaActual && quien.empresasObjetivo.includes(p.empresaActual.empresa_id)) {
      puntos += 5; pistas.push(`trabaja en ${p.empresaActual.empresa}, una de sus empresas objetivo (P26)`);
    }
    if (p.ciudad && p.ciudad === quien.ciudad) { puntos += 2; pistas.push(`los dos en ${p.ciudad}`); }
    if (quiereMentor && /mentor/i.test(p.campos.p22_puede_ayudar)) { puntos += 2; pistas.push("busca mentor y esta persona ofrece mentoría"); }

    const coincidencia = quien.historial.flatMap((a) => p.historial.filter((b) => solapan(a, b)).map(() => a))[0];
    if (coincidencia) { puntos += 2; pistas.push(`coincidieron en ${coincidencia.empresa}`); }

    const rel = relaciones.find((r) => (r.a === quien.id && r.b === p.id) || (r.b === quien.id && r.a === p.id));
    if (rel) pistas.push(`ya se conocen (${rel.tipo}, cercanía ${rel.cercania}, se atrevería a pedir ayuda: ${rel.confianza})`);

    return { persona: p, puntos, pistas };
  });

  return resultado.filter((c) => c.puntos > 0).sort((x, y) => y.puntos - x.puntos).slice(0, max);
}
