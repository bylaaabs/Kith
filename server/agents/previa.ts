// Lee la respuesta a "¿a qué te dedicas y desde qué ciudad?" y saca puesto, empresa y ciudad (guion sin IA).
const CIUDADES = ["Madrid", "Barcelona", "Valencia", "Sevilla", "Bilbao", "Málaga", "Zaragoza", "Granada", "Alicante", "Murcia", "Cádiz", "Córdoba", "Gijón", "Oviedo", "Salamanca", "Tarragona", "Girona", "Almería", "Valladolid", "Vigo", "A Coruña", "Santander", "Pamplona", "San Sebastián", "Palma", "Las Palmas", "Tenerife", "Gran Canaria", "Lisboa", "Londres", "París", "Berlín", "Ámsterdam", "Rotterdam", "Ciudad de México", "Bogotá", "Buenos Aires", "Santiago"];
const CAP = "[A-ZÁÉÍÓÚÑ][\\p{L}.-]*(?:\\s+(?:de\\s+)?[A-ZÁÉÍÓÚÑ][\\p{L}.-]*){0,2}";
const norm = (s: string) => s.normalize("NFD").replace(/\p{M}/gu, "").toLowerCase();

export type Previa = { rol: string; empresa: string; ciudad: string };

export function parsearPrevia(texto: string): Previa {
  let t = texto.trim().replace(/[.!\s]+$/, "").replace(/^(hola[,.]?\s*)?(yo\s+)?(soy|trabajo\s+(?:como|de)|me dedico a(?: ser)?|estoy\s+(?:como|de))\s+/i, "");
  let ciudad = "";

  const conocida = CIUDADES.map((c) => c.replace(/[.*+?^${}()|[\]\\]/g, "\\$&")).join("|");
  const m1 = t.match(new RegExp(`(?:,|\\s)\\s*(?:(?:y\\s+)?(?:vivo\\s+)?(?:desde|en|de)\\s+)?(${conocida})$`, "iu"));
  if (m1) {
    ciudad = CIUDADES.find((c) => norm(c) === norm(m1[1])) ?? m1[1];
    t = t.slice(0, m1.index).replace(/[,\s]+$/, "");
  } else {
    // "... desde Cádiz" o "... en Glovo, Cádiz": sin estar en la lista, solo con esas pistas.
    const m2 = t.match(new RegExp(`\\s+desde\\s+(${CAP})$`, "u"));
    const m3 = t.match(new RegExp(`,\\s*(${CAP})$`, "u"));
    const m = m2 ?? m3;
    if (m) {
      ciudad = m[1].trim();
      t = t.slice(0, m.index).replace(/[,\s]+$/, "");
    }
  }

  const m = t.match(/^(.*?)\s+(?:en|de|para|@)\s+([A-ZÁÉÍÓÚÑ0-9][^,]*)$/u);
  const rol = (m ? m[1] : t).replace(/[,\s]+$/, "").replace(/\s+y$/i, "");
  return { rol, empresa: m ? m[2].trim() : "", ciudad };
}
