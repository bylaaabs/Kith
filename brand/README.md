# Kith brand

The repository graphics and where every brand asset lives. The app and the landing are the source of truth: this folder only collects them.

## Colours

| Name | Hex | Use |
|---|---|---|
| Kith blue | `#1193FF` | The brand. Backgrounds, buttons, "you" |
| Sky | `#4FB0FF` | Top of the blue gradient |
| Deep blue | `#066ABD` | Bottom of the gradient, text on light blue |
| Night | `#050B14` | Dark backgrounds, terminals |
| Navy ink | `#03192E` | Text on white |
| Mist | `#E4F0FB` | Soft cards, secondary text on blue |
| White | `#FFFFFF` | "The other person", text on blue |

Only blue and white: no coral, amber or red. No monospace font anywhere. The separator is always "·".

## Type

**Allo** by Josh Puckett (SIL OFL 1.1): `ios/Kith/Fonts/` (all weights) and `web/landing/public/kith/` (variable, plus the licence). The iOS app uses the system font for body text.

## Logo

| Asset | Where |
|---|---|
| Crystal wordmark "kith" (liquid glass, the i is a drop) | `web/landing/public/kith/kith-cristal.png`, `ios/Kith/Assets.xcassets/KithCristal.imageset/` |
| White wordmark (SVG) | `web/landing/public/kith/kith-blanco.svg`, `ios/Kith/Assets.xcassets/KithLogoClaro.imageset/` |
| Blue wordmark (SVG) | `web/landing/public/kith/kith.svg` |
| Drop symbol | `web/landing/public/kith/cristal.png`, `ios/Kith/Assets.xcassets/SimboloCristal.imageset/` |
| App icon (light, dark, tinted) | `ios/Kith/Assets.xcassets/AppIcon.appiconset/` |
| Open Graph image | `web/landing/public/kith/og.jpg` |

## README graphics

Made from one HTML template, [`banner/fuente/plantilla.html`](banner/fuente/plantilla.html), rendered offline with headless Chrome at 2x and reduced to a 256-colour palette:

```bash
node scripts/banners.ts              # all of them
node scripts/banners.ts hero pie     # only those
```

| File | What |
|---|---|
| `banner/readme.png` | Hero at the top of the README |
| `banner/pie.png` | Footer |
| `banner/social-preview.png` | GitHub social preview, 1280×640 (Settings › General › Social preview: upload it by hand) |
| `banner/cabeceras/*.png` | Header of each folder README |
| `../docs/img/*.png` | How it works, the app, architecture and install |

The top and bottom edges melt into drops (the "drops merge" idea of the logo) and stay transparent, so the images work on GitHub light and dark.
