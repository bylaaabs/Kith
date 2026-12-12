# Claude × Nova: reinventar el networking

Proyecto del equipo **laaabs** (Álvaro, Antonio, Ángel) para el hackathon de la comunidad de Claude y Nova (Madrid, 11-13 de diciembre de 2026).

**Kith** son cafés a ciegas entre los miembros de una comunidad. El motor de matching combina los criterios de **Nova Recruiter** (MCP) con etiquetas y porqués escritos por **Claude**. El café se verifica con un toque entre los dos iPhone, y 24 h después tu red te presenta a alguien nuevo.

## Arrancar el servidor (un solo comando)

Requisito: **Node 26** (ejecuta TypeScript sin compilar y trae `node:sqlite`).

```bash
npm run demo         # modo demo en http://localhost:8787: sin red ni claves, con los datos ya calculados
npm start            # modo real: usa ANTHROPIC_API_KEY y Nova si están en .env (si no, cae al respaldo)
npm test             # tests del servidor por HTTP;  npm run test:motor: tests del motor
npm run bench        # banco de pruebas del motor frente a 3 alternativas
npm run reset        # borra la base de datos (se vuelve a sembrar al arrancar)
npm run tunel        # servidor + quick tunnel de Cloudflare: imprime la URL pública (necesita cloudflared)
```

La primera vez, `npm start`, `npm run demo` y `npm test` instalan solos las dependencias del motor (`server/agents`, con red). No hace falta `npm install`.

- **Modo demo (`DEMO=1`)**: empareja el **motor real**, no un simulacro, con datos ya calculados en `server/agents/cache/`:
  - los criterios de Nova Recruiter de las 200 personas del kit;
  - las etiquetas de Claude;
  - los porqués de Claude de las parejas que se enseñan.
  
  Responde en menos de un segundo y no gasta créditos. `KITH_MOTOR=stub` fuerza el motor de respaldo.
- `GET /api/salud` dice si está en demo (`demo: true`) y qué motor usa (`real` o `stub`).
- **Demo con un iPhone**: `POST /api/demo/entrar {"persona_id":"R031"}` da un token (solo con `DEMO=1` o `ATAJOS_DEMO=1`). Las personas del kit contestan solas a los `KIT_RETRASO_MS` (4000 por defecto): aceptan, proponen sitio y hora, llegan y hacen tap. Solo con `DEMO=1` o `ATAJOS_DEMO=1`: en modo real nadie del kit contesta solo.
- **Presentaciones**: Ana es R031 y Bruno es R038; los dos tienen sembrado un café de ayer. `POST /api/demo/adelantar` mueve 24 h atrás sus conexiones recientes, y Carla (R037) aparece presentada.
- **Demo con dos iPhone**: cada uno entra con una persona distinta. `POST /api/demo/pareja {"a":"R031","b":"R038","match":true}` les crea la quedada para probar Buscar y el tap entre los dos móviles. Sin `DEMO=1` ni `ATAJOS_DEMO=1` solo crea la propuesta: la otra persona tiene que aceptarla.
- **Desplegar en un servidor** (Docker, https con túnel de Cloudflare): `docs/despliegue.md`.
- **Apuntar la app**: pega la URL de `npm run tunel` (`https://….trycloudflare.com`; la primera vez tarda ~20 s en responder). Con el iPhone en la misma wifi también vale `http://<IP del Mac>:8787`.
- **Variables**: `PORT`, `DEMO=1`, `ATAJOS_DEMO=1`, `KITH_MOTOR=stub`, `KITH_PRESUPUESTO_USD` (tope de gasto de Claude, 25 por defecto), `KIT_RETRASO_MS`, `KIT_AGITA=0`, `CARLA_ACEPTA_MS` (cuánto tarda Carla en aceptar sola una presentación, 3000 por defecto; si alguien está en "Ver como Carla", no acepta sola), `KITH_LIMITES` (límites de ritmo: encendidos salvo con `DEMO=1`; `KITH_LIMITES=0` los apaga y `KITH_LIMITES=1` los enciende también en demo; están en memoria, reiniciar el servidor los pone a cero), `MOTOR_TIMEOUT_MS`, `KITH_DB`.
- **Motor** (`server/agents`, ver su README): si falla o tarda, el servidor usa `server/api/motor-stub.ts` y lo marca como degradado. La conmutación está solo en `server/api/motor.ts`.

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
