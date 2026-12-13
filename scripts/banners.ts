// Renders the README graphics with the Kith brand.
//
// Template: brand/banner/fuente/plantilla.html. Each view is saved as a PNG at 2x with headless Chrome, offline
// (fonts and images come from the repository). Then each PNG is reduced to a 256-colour palette so it weighs less.
//
//   node scripts/banners.ts              # all
//   node scripts/banners.ts hero pie     # only those
//
// Needs Google Chrome (CHROME=/path/to/chrome to use another one).
import { execFileSync } from "node:child_process";
import { mkdirSync, mkdtempSync, readFileSync, statSync, writeFileSync, existsSync } from "node:fs";
import { tmpdir } from "node:os";
import { dirname, join, resolve } from "node:path";
import { fileURLToPath, pathToFileURL } from "node:url";
import { deflateSync, inflateSync } from "node:zlib";

const RAIZ = resolve(dirname(fileURLToPath(import.meta.url)), "..");
const PLANTILLA = join(RAIZ, "brand/banner/fuente/plantilla.html");
const CHROME = process.env.CHROME ?? "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome";

// name: [output file, view parameters, height in CSS px (the width is always 1280), scale (2 unless said)]
const GRAFICOS: Record<string, [string, Record<string, string>, number, number?]> = {
  hero: ["brand/banner/readme.png", { v: "hero" }, 640],
  pie: ["brand/banner/pie.png", { v: "pie" }, 420],
  social: ["brand/banner/social-preview.png", { v: "social" }, 640, 1],
  flujo: ["docs/img/como-funciona.png", { v: "flujo" }, 880],
  pantallas: ["docs/img/pantallas.png", { v: "pantallas" }, 860],
  arquitectura: ["docs/img/arquitectura.png", { v: "arquitectura" }, 900],
  instalar: ["docs/img/instalar.png", { v: "instalar" }, 660],
};
// header of each folder README: folder, title, second line
const CABECERAS: [string, string, string][] = [
  ["ios", "iOS app", "Native SwiftUI. The tap is the only way to connect."],
  ["server/agents", "Engine", "Both sides win, or there is no match."],
  ["server/nova", "Nova Recruiter", "The person who is missing."],
  ["web/landing", "Landing", "kithbynova.com and the waitlist."],
];
CABECERAS.forEach(([carpeta, t, s], i) => {
  const nombre = carpeta.replace("/", "-");
  GRAFICOS["cab-" + nombre] = [`brand/banner/cabeceras/${nombre}.png`, { v: "cabecera", t, s, n: String(i * 3) }, 300];
});

// ---- PNG: decode (8-bit RGB/RGBA, not interlaced), reduce to a palette, encode ----
const CRC = new Int32Array(256).map((_, n) => {
  let c = n;
  for (let k = 0; k < 8; k++) c = c & 1 ? 0xedb88320 ^ (c >>> 1) : c >>> 1;
  return c;
});
const crc32 = (b: Uint8Array) => {
  let c = -1;
  for (const x of b) c = CRC[(c ^ x) & 0xff] ^ (c >>> 8);
  return (c ^ -1) >>> 0;
};
function trozo(tipo: string, datos: Uint8Array): Buffer {
  const t = Buffer.from(tipo, "latin1");
  const len = Buffer.alloc(4); len.writeUInt32BE(datos.length);
  const crc = Buffer.alloc(4); crc.writeUInt32BE(crc32(Buffer.concat([t, datos])));
  return Buffer.concat([len, t, datos, crc]);
}

function leerPng(archivo: string) {
  const b = readFileSync(archivo);
  let p = 8, w = 0, h = 0, tipo = 0;
  const idat: Buffer[] = [];
  while (p < b.length) {
    const len = b.readUInt32BE(p), t = b.toString("latin1", p + 4, p + 8), d = b.subarray(p + 8, p + 8 + len);
    if (t === "IHDR") {
      w = d.readUInt32BE(0); h = d.readUInt32BE(4); tipo = d[9];
      if (d[8] !== 8 || d[12] !== 0 || (tipo !== 6 && tipo !== 2)) throw new Error(`PNG no soportado: ${archivo}`);
    }
    if (t === "IDAT") idat.push(d);
    p += 12 + len;
  }
  const bpp = tipo === 6 ? 4 : 3, fila = w * bpp, raw = inflateSync(Buffer.concat(idat));
  const px = new Uint8Array(w * h * 4);
  const ant = new Uint8Array(fila), act = new Uint8Array(fila);
  for (let y = 0; y < h; y++) {
    const f = raw[y * (fila + 1)], o = y * (fila + 1) + 1;
    for (let i = 0; i < fila; i++) {
      const x = raw[o + i], a = i >= bpp ? act[i - bpp] : 0, u = ant[i], c = i >= bpp ? ant[i - bpp] : 0;
      let v = x;
      if (f === 1) v = x + a;
      else if (f === 2) v = x + u;
      else if (f === 3) v = x + ((a + u) >> 1);
      else if (f === 4) {
        const pp = a + u - c, pa = Math.abs(pp - a), pb = Math.abs(pp - u), pc = Math.abs(pp - c);
        v = x + (pa <= pb && pa <= pc ? a : pb <= pc ? u : c);
      }
      act[i] = v & 0xff;
    }
    for (let x = 0; x < w; x++) {
      const d = (y * w + x) * 4;
      px[d] = act[x * bpp]; px[d + 1] = act[x * bpp + 1]; px[d + 2] = act[x * bpp + 2];
      px[d + 3] = bpp === 4 ? act[x * bpp + 3] : 255;
    }
    ant.set(act);
  }
  return { w, h, px };
}

/** Median cut over a 6-bit-per-channel histogram, 255 colours plus one fully transparent entry.
 *  Alpha is cut at 50 % (like the Priv8 banners): the edges stay clean on GitHub light and dark. */
function paleta(archivo: string) {
  const { w, h, px } = leerPng(archivo);
  const N = 64 * 64 * 64, cuenta = new Float64Array(N), sr = new Float64Array(N), sg = new Float64Array(N), sb = new Float64Array(N);
  const bin = new Int32Array(w * h);
  for (let i = 0; i < w * h; i++) {
    const r = px[i * 4], g = px[i * 4 + 1], b = px[i * 4 + 2];
    if (px[i * 4 + 3] < 128) { bin[i] = -1; continue; }
    const k = ((r >> 2) << 12) | ((g >> 2) << 6) | (b >> 2);
    bin[i] = k; cuenta[k]++; sr[k] += r; sg[k] += g; sb[k] += b;
  }
  type Caja = number[];
  let cajas: Caja[] = [[...Array(N).keys()].filter((k) => cuenta[k] > 0)];
  const canal = (k: number, c: number) => (k >> (12 - 6 * c)) & 63;
  const peso = (c: Caja) => c.reduce((s, k) => s + cuenta[k], 0);
  while (cajas.length < 255) {
    // split the box with the largest (count × range) on its widest channel, at the weighted median
    let mejor = -1, mejorV = 0, mejorC = 0;
    cajas.forEach((caja, i) => {
      if (caja.length < 2) return;
      for (let c = 0; c < 3; c++) {
        let lo = 63, hi = 0;
        for (const k of caja) { const v = canal(k, c); if (v < lo) lo = v; if (v > hi) hi = v; }
        const v = (hi - lo) * Math.sqrt(peso(caja));
        if (v > mejorV) { mejorV = v; mejor = i; mejorC = c; }
      }
    });
    if (mejor < 0) break;
    const caja = cajas[mejor].sort((a, b) => canal(a, mejorC) - canal(b, mejorC));
    const total = peso(caja);
    let acum = 0, corte = 1;
    for (let i = 0; i < caja.length - 1; i++) { acum += cuenta[caja[i]]; if (acum >= total / 2) { corte = i + 1; break; } }
    cajas.splice(mejor, 1, caja.slice(0, corte), caja.slice(corte));
  }
  // entry 255 is the transparent one: white, so a viewer that ignores alpha shows white edges, not black
  const pal = Buffer.alloc(256 * 3); pal.fill(255, 255 * 3);
  cajas.forEach((caja, i) => {
    let n = 0, r = 0, g = 0, b = 0;
    for (const k of caja) { n += cuenta[k]; r += sr[k]; g += sg[k]; b += sb[k]; }
    pal[i * 3] = Math.round(r / n); pal[i * 3 + 1] = Math.round(g / n); pal[i * 3 + 2] = Math.round(b / n);
  });
  // Floyd–Steinberg towards the nearest palette colour, so the glass logo and the gradients do not band.
  const n = cajas.length, cache = new Int16Array(N).fill(-1);
  const cercano = (r: number, g: number, b: number) => {
    const k = ((r >> 2) << 12) | ((g >> 2) << 6) | (b >> 2);
    if (cache[k] >= 0) return cache[k];
    let mejor = 0, d = Infinity;
    for (let i = 0; i < n; i++) {
      const dr = pal[i * 3] - r, dg = pal[i * 3 + 1] - g, db = pal[i * 3 + 2] - b, e = 2 * dr * dr + 4 * dg * dg + 3 * db * db;
      if (e < d) { d = e; mejor = i; }
    }
    return (cache[k] = mejor);
  };
  const err = [new Float32Array((w + 2) * 3), new Float32Array((w + 2) * 3)];
  const filas = Buffer.alloc(h * (w + 1));
  for (let y = 0; y < h; y++) {
    const [eA, eB] = [err[y & 1], err[(y + 1) & 1]];
    eB.fill(0);
    for (let x = 0; x < w; x++) {
      const i = y * w + x;
      if (bin[i] < 0) { filas[y * (w + 1) + 1 + x] = 255; continue; }
      const c = [0, 1, 2].map((ch) => Math.min(255, Math.max(0, Math.round(px[i * 4 + ch] + eA[(x + 1) * 3 + ch]))));
      const p = cercano(c[0], c[1], c[2]);
      filas[y * (w + 1) + 1 + x] = p;
      for (let ch = 0; ch < 3; ch++) {
        const e = (c[ch] - pal[p * 3 + ch]) * 0.75; // a softer dither: less noise, smaller files
        eA[(x + 2) * 3 + ch] += (e * 7) / 16; eB[x * 3 + ch] += (e * 3) / 16;
        eB[(x + 1) * 3 + ch] += (e * 5) / 16; eB[(x + 2) * 3 + ch] += e / 16;
      }
    }
  }
  const ihdr = Buffer.alloc(13);
  ihdr.writeUInt32BE(w, 0); ihdr.writeUInt32BE(h, 4); ihdr[8] = 8; ihdr[9] = 3;
  const trns = Buffer.alloc(256, 255); trns[255] = 0;
  writeFileSync(archivo, Buffer.concat([
    Buffer.from([0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a]),
    trozo("IHDR", ihdr), trozo("PLTE", pal), trozo("tRNS", trns),
    trozo("IDAT", deflateSync(filas, { level: 9 })), trozo("IEND", new Uint8Array()),
  ]));
}

// ---- render ----
if (!existsSync(CHROME)) { console.error(`No encuentro Chrome en ${CHROME} (usa CHROME=...)`); process.exit(1); }
const pedidos = process.argv.slice(2).length ? process.argv.slice(2) : Object.keys(GRAFICOS);
const desconocidos = pedidos.filter((n) => !GRAFICOS[n]);
if (desconocidos.length) { console.error(`No existe: ${desconocidos.join(", ")}\nHay: ${Object.keys(GRAFICOS).join(", ")}`); process.exit(1); }

const perfil = mkdtempSync(join(tmpdir(), "kith-banners-"));
for (const nombre of pedidos) {
  const [salida, params, alto, escala = 2] = GRAFICOS[nombre];
  const destino = join(RAIZ, salida);
  mkdirSync(dirname(destino), { recursive: true });
  const url = pathToFileURL(PLANTILLA).href + "?" + new URLSearchParams(params).toString();
  execFileSync(CHROME, [
    "--headless=new", "--disable-gpu", "--hide-scrollbars", "--no-first-run", "--no-default-browser-check",
    "--allow-file-access-from-files", `--user-data-dir=${perfil}`, `--force-device-scale-factor=${escala}`,
    "--default-background-color=00000000", `--window-size=1280,${alto}`, "--virtual-time-budget=20000",
    `--screenshot=${destino}`, url,
  ], { stdio: "ignore", timeout: 120_000 });
  paleta(destino);
  console.log(`${salida}  ${Math.round(statSync(destino).size / 1024)} KB`);
}
