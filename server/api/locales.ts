// Locales DE EJEMPLO cerca de Nova House (C/ de Aranjuez, Tetuán): nombres inventados, ningún bar real ha aceptado nada.
// No poner aquí negocios reales como "patrocinados" sin su acuerdo (brand/BRIEF.md). Coordenadas aproximadas.
// Negocio: los patrocinados pujan por salir primero, pero solo dentro de DISTANCIA_MAX_KM (si no, el usuario deja de fiarse).

export type Punto = { lat: number; lon: number };
export type LocalFila = {
  id: string; nombre: string; barrio: string; lat: number; lon: number;
  patrocinado: boolean; puja: number; oferta?: string; foto_url?: string;
};
export type Local = {
  id: string; nombre: string; barrio: string; minutos_a: number; minutos_b: number;
  patrocinado: boolean; oferta?: string; foto_url?: string; lat: number; lon: number;
};

export const NOVA_HOUSE: Punto = { lat: 40.459, lon: -3.7 };
export const DISTANCIA_MAX_KM = 1.8;

export const LOCALES: LocalFila[] = [
  { id: "L001", nombre: "Café Tilde", barrio: "Cuzco", lat: 40.458, lon: -3.6915, patrocinado: true, puja: 80, oferta: "Segundo café gratis enseñando Kith" },
  { id: "L002", nombre: "La Taza Lenta", barrio: "Castellana", lat: 40.459, lon: -3.6905, patrocinado: true, puja: 50, oferta: "Café + sándwich 4,50 €" },
  { id: "L003", nombre: "Obrador Brote", barrio: "Tetuán", lat: 40.4605, lon: -3.6985, patrocinado: true, puja: 30 },
  { id: "L004", nombre: "Bar Tres Sillas", barrio: "Tetuán", lat: 40.463, lon: -3.699, patrocinado: false, puja: 0 },
  { id: "L005", nombre: "Café Remanso", barrio: "Cuatro Caminos", lat: 40.4497, lon: -3.703, patrocinado: false, puja: 0 },
  { id: "L006", nombre: "Barra Cuarzo", barrio: "Cuzco", lat: 40.459, lon: -3.6865, patrocinado: false, puja: 0 },
  { id: "L007", nombre: "Café Andén", barrio: "Azca", lat: 40.4505, lon: -3.6945, patrocinado: false, puja: 0 },
  { id: "L008", nombre: "Tostadero Ámbar", barrio: "Castellana", lat: 40.464, lon: -3.689, patrocinado: false, puja: 0 },
  { id: "L009", nombre: "Café Mirlo", barrio: "Azca", lat: 40.447, lon: -3.693, patrocinado: false, puja: 0 },
  // Puja más alta, pero lejos: nunca sale (demuestra la distancia máxima).
  { id: "L010", nombre: "Café Lejano", barrio: "Palacio", lat: 40.4182, lon: -3.7128, patrocinado: true, puja: 200 },
];

// Sitio de las quedadas que nacen al agitar en el evento. No sale en las sugerencias.
export const LOCAL_EVENTO: LocalFila = { id: "L000", nombre: "Nova House", barrio: "Tetuán", lat: NOVA_HOUSE.lat, lon: NOVA_HOUSE.lon, patrocinado: false, puja: 0 };

export function km(a: Punto, b: Punto): number {
  const r = (g: number) => (g * Math.PI) / 180;
  const dLat = r(b.lat - a.lat), dLon = r(b.lon - a.lon);
  const h = Math.sin(dLat / 2) ** 2 + Math.cos(r(a.lat)) * Math.cos(r(b.lat)) * Math.sin(dLon / 2) ** 2;
  return 2 * 6371 * Math.asin(Math.sqrt(h));
}

// Andando, con un 30 % extra por las calles.
export const minutosAndando = (d: number) => Math.max(1, Math.round((d * 1.3 * 60) / 4.8));

// Sin GPS en la demo: cada persona "vive" a 0,3-1,2 km de Nova House, fijo por su id.
export function ubicacionDe(id: string): Punto {
  let h = 2166136261;
  for (const c of id) h = Math.imul(h ^ c.charCodeAt(0), 16777619) >>> 0;
  const ang = ((h % 360) * Math.PI) / 180;
  const dist = 0.3 + ((h >>> 9) % 900) / 1000;
  return {
    lat: NOVA_HOUSE.lat + (dist / 111.32) * Math.sin(ang),
    lon: NOVA_HOUSE.lon + (dist / (111.32 * Math.cos((NOVA_HOUSE.lat * Math.PI) / 180))) * Math.cos(ang),
  };
}

// minutos_a: andando desde a (quien mira); minutos_b: desde b (el otro).
export function aLocal(l: LocalFila, a: Punto, b: Punto): Local {
  return {
    id: l.id, nombre: l.nombre, barrio: l.barrio, lat: l.lat, lon: l.lon, patrocinado: l.patrocinado,
    minutos_a: minutosAndando(km(a, l)), minutos_b: minutosAndando(km(b, l)),
    ...(l.oferta ? { oferta: l.oferta } : {}), ...(l.foto_url ? { foto_url: l.foto_url } : {}),
  };
}

export function ordenarLocales(a: Punto, b: Punto, filas = LOCALES, max = 5): Local[] {
  const medio = { lat: (a.lat + b.lat) / 2, lon: (a.lon + b.lon) / 2 };
  return filas
    .map((l) => ({ l, d: km(medio, l) }))
    .filter((x) => x.d <= DISTANCIA_MAX_KM)
    .sort((x, y) => Number(y.l.patrocinado) - Number(x.l.patrocinado) || (y.l.patrocinado ? y.l.puja - x.l.puja : 0) || x.d - y.d)
    .slice(0, max)
    .map(({ l }) => aLocal(l, a, b));
}
