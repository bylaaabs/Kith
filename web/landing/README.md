<img alt="Kith landing" src="../../brand/banner/cabeceras/web-landing.png" width="100%">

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

La marca de cristal del pie es un solo archivo: `public/kith/kith-cristal.png` (1200×471, fondo transparente). Para cambiarla basta con reemplazarlo; el efecto de agua (WebGL) la usa tal cual.

`?src=qr-mesa3` (o `tag`, `pitch`…) en la URL se guarda como origen del alta, para medir de dónde llega la gente.
Formulario, contador y nombre de marca están en `public/shared/` (`alta.js`, `alta.css`): el nombre se cambia en una línea (`BRAND`).

## Local
```bash
node web/landing/server.ts     # http://localhost:8788 (altas en web/landing/altas.db)
```

## Ver las altas

`https://kithbynova.com/admin/altas`: tabla con todas las altas (la más nueva arriba), recuentos por tipo, origen y comunidad, y botón para descargar el CSV (`/admin/altas.csv`, se abre en Excel con tildes). El navegador pide usuario y contraseña: usuario cualquiera, contraseña la de `LANDING_ADMIN_CLAVE` en `~/kith/.env` de laaabs-2. Si esa variable está vacía, la página no existe (404). Tras 10 intentos fallidos desde la misma IP corta 15 minutos. Código en `admin.ts`, pruebas con `npm run test:landing`.

`https://kithbynova.com/panel/`: gráficas de la waitlist con la misma contraseña (altas por día, embudo visita → formulario → alta, origen, qué buscan, comunidad). Solo agregados, sin nombres ni correos; se refresca cada 30 s. Datos de `GET /api/panel`; las visitas y aperturas del formulario las cuenta `POST /api/evento` sin cookies ni IP guardada (tabla `eventos`).

Desde el servidor, sin la página:
```bash
docker compose exec landing node -e "const {DatabaseSync}=require('node:sqlite');console.table(new DatabaseSync('/datos/altas.db').prepare('SELECT nombre,email,comunidad,busca,origen,creado FROM altas ORDER BY id DESC').all())"
```
