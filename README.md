# Claude × Nova: reinventar el networking

Proyecto del equipo **laaabs** (Álvaro, Antonio, Ángel) para el hackathon de la comunidad de Claude y Nova (Madrid, 11-13 de diciembre de 2026).

## Arrancar el servidor (un solo comando)

Requisitos: **Node 26** (ejecuta TypeScript sin compilar y trae `node:sqlite`). Sin `npm install`: el servidor no tiene dependencias.

```bash
npm start            # servidor en http://localhost:8787 (crea y siembra server/data/kith.db)
DEMO=1 npm start     # modo demo: sin red ni Claude, todo con el motor stub y los datos del kit
npm run tunel        # servidor + quick tunnel de Cloudflare: imprime la URL pública (necesita cloudflared)
npm test             # recorrido completo por HTTP, tap que caduca y agitar
npm run reset        # borra la base de datos (se vuelve a sembrar al arrancar)
```

- **Desplegar en un servidor** (Docker, https con túnel de Cloudflare): `docs/despliegue.md`.
- `GET /api/salud` dice si está en demo (`demo: true`) y qué motor usa (`real` o `stub`).
- **Apuntar la app**: pega en la app la URL que imprime `npm run tunel` (`https://….trycloudflare.com`; tarda ~20 s en responder la primera vez). Con el iPhone en la misma wifi también vale `http://<IP del Mac>:8787`.
- **Demo con un iPhone**: `POST /api/demo/entrar {"persona_id":"R007"}` da un token. Las personas del kit contestan solas (aceptan, proponen sitio y hora, llegan y hacen tap) a los `KIT_RETRASO_MS` (4000 por defecto). Sin Multipeer, el tap con una persona del kit se hace con `{"con": "<id de la quedada>"}`.
- **Demo con dos iPhone**: cada uno entra con una persona distinta y `POST /api/demo/pareja {"a":"R007","b":"R012","match":true}` les crea una propuesta mutua (con `match` ya queda la quedada creada) para probar Buscar y el tap entre dos móviles.
- Variables: `PORT`, `DEMO=1`, `KIT_RETRASO_MS`, `KIT_AGITA=0` (no emparejar con el kit al agitar solo), `MOTOR_TIMEOUT_MS`, `KITH_DB`.
- Motor: el servidor usa `server/agents/index.ts` si existe y exporta la interfaz de `shared/api.md`; si no, o si falla, usa `server/api/motor-stub.ts` y pasa a demo. La conmutación está solo en `server/api/motor.ts`.

## Para empezar (equipo)
**Si te incorporas ahora, sigue `docs/onboarding.md`.** Resumen:
1. Clona el repo y abre Claude Code en la raíz. El hook de inicio te enseña los últimos mensajes del tablón.
2. Lee `CLAUDE.md` y `docs/flujo-agentes.md`: quién es dueño de cada carpeta y cómo usar el tablón (`scripts/board`).
3. Pon el kit de datos en `resources/kit/` (descárgalo de BuilderBase › Recursos y descomprímelo; no se versiona). El esquema está en `docs/recursos.md`.
4. Requisitos: `gh` con sesión iniciada (`gh auth login`), con acceso a `bylaaabs`.

## Documentación
- `docs/brief.md`: el reto, los criterios (MVP 50 %, negocio 25 %, pitch 25 %) y qué hay que entregar.
- `docs/recursos.md`: el dataset, cómo acceder a Nova Recruiter (MCP) y los créditos.
- `docs/ideas.md`: las ideas que tenemos.
- `docs/build-log.md`: cómo lo hemos construido con Claude Code.
