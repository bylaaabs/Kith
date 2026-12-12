# web/landing — Landing con alta

Un solo Cloudflare Worker: sirve `public/` como estáticos y guarda las altas en D1.

| Ruta | Qué es |
|---|---|
| `/` | Índice temporal con los conceptos en prueba |
| `/conoce/` · `/faro/` · `/manifiesto/` | Tres conceptos de marca (el que conoce a todos, faro de colores, manifiesto anti-ruido) |
| `/v0/` | Versión sobria de referencia |
| `POST /api/alta` | Crea o actualiza un alta (por email). Campos: `nombre, email, rol, ciudad, busca, ofrece, pro, origen, acepto` |
| `GET /api/stats` | Recuentos agregados (altas, por rol, cuántos pagarían Pro). Sin datos personales |

`?src=qr-mesa3` (o `tag`, `pitch`…) en la URL se guarda como origen del alta, para medir de dónde llega la gente.
Formulario, contador y nombre de marca están en `public/shared/` (`alta.js`, `alta.css`): el nombre se cambia en una línea (`BRAND`).

## Local
```bash
npm install
npm run db:local   # crea la tabla en la BD local
npm run dev        # http://127.0.0.1:8787
```

## Producción
```bash
npm run db:create  # una vez: copia el database_id en wrangler.jsonc
npm run db:remote  # crea la tabla
npm run deploy
npm run altas      # lista de altas (solo desde la terminal; no hay endpoint público)
```
