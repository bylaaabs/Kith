// Paso 5: reparto semanal. Rondas de emparejamiento voraz por peso conjunto, con capacidad por persona
// y penalización a los más demandados.
//
// Por qué no Gale-Shapley: el grafo no es bipartito (cualquiera puede emparejarse con cualquiera), y en el
// problema de "compañeros de piso" puede no existir un emparejamiento estable. Además no buscamos estabilidad
// sino valor conjunto y reparto justo. El voraz por peso es una 1/2-aproximación del emparejamiento de peso
// máximo, es instantáneo con 200 personas y cada decisión se explica con una línea.
//
// Sobre log(w): en un voraz ordenar por w o por log(w) da el mismo orden, así que el log no cambia nada aquí
// (sí lo haría en un emparejamiento de peso máximo exacto, donde aproxima Nash). La justicia sale de otro sitio:
// (1) cada ronda da como mucho 1 propuesta por persona, así que nadie llega a 2 hasta que la ronda acaba;
// (2) w' = w / (1 + λ·log(1 + demanda)) baja a quien está en el top de muchos; (3) a esos, capacidad 2.
import { CONFIG, type Config, type Par } from "./puntuacion.ts";

export type Reparto = {
  porPersona: Map<string, Par[]>;
  demanda: Map<string, number>;
  capacidad: Map<string, number>;
};

// Demanda de B = cuántas personas tienen a B entre sus topK.
export function calcularDemanda(pares: Par[], cfg: Config = CONFIG): Map<string, number> {
  const porPersona = new Map<string, Par[]>();
  for (const p of pares) for (const id of [p.a, p.b]) {
    if (!porPersona.has(id)) porPersona.set(id, []);
    porPersona.get(id)!.push(p);
  }
  const demanda = new Map<string, number>();
  for (const [id, lista] of porPersona) {
    for (const p of lista.sort((x, y) => y.h - x.h).slice(0, cfg.topK)) {
      const otro = p.a === id ? p.b : p.a;
      demanda.set(otro, (demanda.get(otro) ?? 0) + 1);
    }
  }
  return demanda;
}

export function pesoAjustado(p: Par, demanda: Map<string, number>, cfg: Config = CONFIG) {
  const d = Math.max(demanda.get(p.a) ?? 0, demanda.get(p.b) ?? 0);
  return p.h / (1 + cfg.lambda * Math.log(1 + d));
}

export function repartir(pares: Par[], ids: string[], cfg: Config = CONFIG, capacidades: Record<string, number> = {}): Reparto {
  const validos = pares.filter((p) => p.pasa && Math.min(p.sa, p.sb) >= cfg.tau);
  const demanda = calcularDemanda(validos, cfg);

  // Los más demandados (5 % de arriba, y al menos el doble de topK) bajan a capEstrella.
  const orden = [...demanda.values()].sort((a, b) => b - a);
  const corte = Math.max(orden[Math.floor(orden.length * 0.05)] ?? Infinity, cfg.topK * 2);
  const capacidad = new Map(ids.map((id) => {
    const base = capacidades[id] ?? cfg.capacidad;
    return [id, (demanda.get(id) ?? 0) >= corte ? Math.min(base, cfg.capEstrella) : base];
  }));

  const ordenados = validos.map((p) => ({ p, w: pesoAjustado(p, demanda, cfg) })).sort((x, y) => y.w - x.w);
  const porPersona = new Map<string, Par[]>(ids.map((id) => [id, []]));
  const usados = new Set<Par>();
  const rondas = Math.max(...capacidad.values(), 0);
  for (let r = 0; r < rondas; r++) {
    const ocupados = new Set<string>();
    for (const { p } of ordenados) {
      if (usados.has(p) || ocupados.has(p.a) || ocupados.has(p.b)) continue;
      const la = porPersona.get(p.a), lb = porPersona.get(p.b);
      if (!la || !lb) continue;
      if (la.length >= (capacidad.get(p.a) ?? 0) || lb.length >= (capacidad.get(p.b) ?? 0)) continue;
      la.push(p); lb.push(p);
      usados.add(p); ocupados.add(p.a); ocupados.add(p.b);
    }
  }
  return { porPersona, demanda, capacidad };
}
