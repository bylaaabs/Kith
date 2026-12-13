// Locales cerca de Nova House (C/ de Aranjuez, Tetuán). Coordenadas comprobadas con Apple Maps (MKLocalSearch, dic 2026):
// la ruta y la brújula de la app llevan a este punto y "He llegado" se comprueba a ~35 m, así que tienen que ser las de la puerta.
// Negocio: los patrocinados pujan por salir primero, pero solo dentro de DISTANCIA_MAX_KM (si no, el usuario deja de fiarse).

export type Punto = { lat: number; lon: number };
export type LocalFila = {
  id: string; nombre: string; barrio: string; lat: number; lon: number;
  patrocinado: boolean; puja: number; oferta?: string; foto_url?: string;
};
// minutos_a/minutos_b solo salen si el servidor sabe por dónde anda cada uno (zona que manda la app, o DEMO=1).
export type Local = {
  id: string; nombre: string; barrio: string; minutos_a?: number; minutos_b?: number;
  patrocinado: boolean; oferta?: string; foto_url?: string; lat: number; lon: number;
};

// C/ de Aranjuez, 28039 Madrid (la calle va de 40,4494 a 40,4502; el centro cae dentro del radio del evento).
export const NOVA_HOUSE: Punto = { lat: 40.4498, lon: -3.7085 };
export const DISTANCIA_MAX_KM = 2.5;

export const LOCALES: LocalFila[] = [
  { id: "L001", nombre: "Hotel Meliá Castilla (bar)", barrio: "Cuzco", lat: 40.4614, lon: -3.6919, patrocinado: true, puja: 80, oferta: "Segundo café gratis enseñando Kith" },
  { id: "L002", nombre: "Rodilla Cuzco", barrio: "Castellana", lat: 40.45825, lon: -3.69061, patrocinado: true, puja: 50, oferta: "Segundo café gratis enseñando Kith" },
  { id: "L003", nombre: "Panaria Bravo Murillo", barrio: "Tetuán", lat: 40.45759, lon: -3.70115, patrocinado: true, puja: 30, oferta: "Segundo café gratis enseñando Kith" },
  { id: "L004", nombre: "Mercado de Tetuán", barrio: "Tetuán", lat: 40.46113, lon: -3.69909, patrocinado: false, puja: 0 },
  { id: "L005", nombre: "Mercado de Maravillas", barrio: "Cuatro Caminos", lat: 40.44909, lon: -3.70348, patrocinado: false, puja: 0 },
  { id: "L006", nombre: "NH Collection Eurobuilding (bar)", barrio: "Cuzco", lat: 40.45866, lon: -3.68611, patrocinado: false, puja: 0 },
  { id: "L007", nombre: "VIPS Orense", barrio: "Azca", lat: 40.44968, lon: -3.69508, patrocinado: false, puja: 0 },
  { id: "L008", nombre: "Starbucks Castellana", barrio: "Azca", lat: 40.44771, lon: -3.69327, patrocinado: false, puja: 0 },
  { id: "L009", nombre: "Cafetería El Corte Inglés Castellana", barrio: "Azca", lat: 40.4467, lon: -3.69434, patrocinado: false, puja: 0 },
  // Puja más alta, pero lejos: nunca sale (demuestra la distancia máxima).
  { id: "L010", nombre: "Café de Oriente", barrio: "Palacio", lat: 40.41774, lon: -3.71149, patrocinado: true, puja: 200, oferta: "Segundo café gratis enseñando Kith" },
];

// Sitio de las quedadas que nacen al agitar en el evento. No sale en las sugerencias.
export const LOCAL_EVENTO: LocalFila = { id: "L000", nombre: "Nova House", barrio: "Tetuán", lat: NOVA_HOUSE.lat, lon: NOVA_HOUSE.lon, patrocinado: false, puja: 0 };

// Sitio de las quedadas que nacen al agitar fuera de un evento: estáis juntos, no hay que ir a ningún sitio.
export const LOCAL_CERCA: LocalFila = { id: "L00C", nombre: "Donde agitasteis", barrio: "Aquí mismo", lat: NOVA_HOUSE.lat, lon: NOVA_HOUSE.lon, patrocinado: false, puja: 0 };

export function km(a: Punto, b: Punto): number {
  const r = (g: number) => (g * Math.PI) / 180;
  const dLat = r(b.lat - a.lat), dLon = r(b.lon - a.lon);
  const h = Math.sin(dLat / 2) ** 2 + Math.cos(r(a.lat)) * Math.cos(r(b.lat)) * Math.sin(dLon / 2) ** 2;
  return 2 * 6371 * Math.asin(Math.sqrt(h));
}

// Andando, con un 30 % extra por las calles.
export const minutosAndando = (d: number) => Math.max(1, Math.round((d * 1.3 * 60) / 4.8));

// Solo DEMO=1 (personas del kit, sin GPS): cada una "vive" a 0,3-1,2 km de Nova House, fijo por su id.
// Fuera de la demo nunca se inventa: sin zona real no hay minutos.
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

// Zona de una persona: su posición redondeada a una rejilla de ~200 m (0,002° de latitud y 0,0025° de longitud en Madrid).
// Es lo único que se guarda: basta para los minutos andando y no dice en qué portal está nadie.
export function zona(lat: number, lon: number): Punto {
  const r = (v: number, paso: number) => Math.round(Math.round(v / paso) * paso * 1e5) / 1e5;
  return { lat: r(lat, 0.002), lon: r(lon, 0.0025) };
}

// minutos_a: andando desde a (quien mira); minutos_b: desde b (el otro). Sin punto, sin minutos.
export function aLocal(l: LocalFila, a: Punto | null, b: Punto | null): Local {
  return {
    id: l.id, nombre: l.nombre, barrio: l.barrio, lat: l.lat, lon: l.lon, patrocinado: l.patrocinado,
    ...(a ? { minutos_a: minutosAndando(km(a, l)) } : {}), ...(b ? { minutos_b: minutosAndando(km(b, l)) } : {}),
    ...(l.oferta ? { oferta: l.oferta } : {}), ...(l.foto_url ? { foto_url: l.foto_url } : {}),
  };
}

// Se ordena desde el punto medio de los dos; con uno solo, desde ese; sin ninguno, desde Nova House.
export function ordenarLocales(a: Punto | null, b: Punto | null, filas = LOCALES, max = 5): Local[] {
  const medio = a && b ? { lat: (a.lat + b.lat) / 2, lon: (a.lon + b.lon) / 2 } : a ?? b ?? NOVA_HOUSE;
  return filas
    .map((l) => ({ l, d: km(medio, l) }))
    .filter((x) => x.d <= DISTANCIA_MAX_KM)
    .sort((x, y) => Number(y.l.patrocinado) - Number(x.l.patrocinado) || (y.l.patrocinado ? y.l.puja - x.l.puja : 0) || x.d - y.d)
    .slice(0, max)
    .map(({ l }) => aLocal(l, a, b));
}
