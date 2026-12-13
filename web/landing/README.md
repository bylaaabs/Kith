# web/landing — Landing con alta

Un servidor Node sin dependencias (`server.ts`): sirve `public/` y guarda las altas en SQLite. En producción corre en laaabs-2 como el servicio `landing` de `compose.yaml` (guía: `docs/despliegue.md`).

| Ruta | Qué es |
|---|---|
| `/` | La landing: sobre, recorrido de la demo y waitlist de Madrid (assets en `/kith/`) |
| `/mezcla/` | Redirige (301) a `/` conservando `?src=` y `utm_*` · `/legal`: términos y privacidad |
| `/conoce/` · `/faro/` · `/manifiesto/` | Tres conceptos de marca (el que conoce a todos, faro de colores, manifiesto anti-ruido) |
| `/v0/` | Versión sobria de referencia |
| `POST /api/alta` | Crea o actualiza un alta (por email). Campos: `nombre, email, rol, ciudad, busca, ofrece, pro, origen, comunidad, acepto` |
| `GET /api/stats` | Recuentos agregados (altas, por rol, cuántos pagarían Pro). Sin datos personales |

`?src=qr-mesa3` (o `tag`, `pitch`…) en la URL se guarda como origen del alta, para medir de dónde llega la gente.
Formulario, contador y nombre de marca están en `public/shared/` (`alta.js`, `alta.css`): el nombre se cambia en una línea (`BRAND`).

## Local
```bash
node web/landing/server.ts     # http://localhost:8788 (altas en web/landing/altas.db)
```

## Ver las altas (en laaabs-2)
No hay endpoint público con datos personales. Desde el servidor:
```bash
docker compose exec landing node -e "const {DatabaseSync}=require('node:sqlite');console.table(new DatabaseSync('/datos/altas.db').prepare('SELECT nombre,email,comunidad,busca,origen,creado FROM altas ORDER BY id DESC').all())"
```
