# Plan de ejecución (cerrado el viernes 11, noche)

La visión completa está en `docs/vision.md`. Aquí están las **decisiones tomadas** y el **trabajo**, con un issue por tarea en GitHub (milestones M0-M3). Para cambiar una decisión hay que avisar en el tablón: no se cambia en silencio.

## Decisiones de producto
| Tema | Decisión |
|---|---|
| Nombre | **De parte de** (eslogan: *"Solo conoces a alguien cuando lo has visto"*) |
| Qué es | Match **a ciegas por valor** → quedada en **local asociado** → os **encontráis** (faro) → **tap** = conexión verificada → seguimiento y "De parte de" |
| Ciego | Antes del tap se ve: sector, seniority, ciudad, **el porqué para ti y para el otro** y la primera pregunta. **Nombre y foto, solo al hacer tap** |
| Ganan los dos | El motor solo propone si justifica el valor **en las dos direcciones**. Si no, no hay propuesta |
| Límite | **3 propuestas por semana** por persona (en modo evento, 3 por evento) |
| Comunidad | Las 200 del dataset de Nova (la semilla) + los usuarios reales que se den de alta. **Nova Recruiter** solo cuando la comunidad no tiene a nadie que encaje |
| Locales | Una lista de locales asociados. Pagar te mete en la lista y, dentro de ella, se elige por **cercanía y horario**, no por quién paga más |
| Modo evento | La sala del evento hace de "local". Es lo que usamos este fin de semana en la Nova House |
| Encontrarse | **El faro** (las dos pantallas del mismo color, parpadeando, con vibración) en cualquier móvil. La flecha con UWB en iOS queda **fuera** (stretch) |
| Tap | **QR** de móvil a móvil para todos y **NFC** (tag con URL `/t/<id>`) en eventos. Los dos llevan a la misma URL |

## Decisiones técnicas
| Tema | Decisión |
|---|---|
| Stack | Node 26 + TypeScript sin compilar, sin framework. Web **PWA** estática servida por el mismo servidor |
| Arranque | **Un comando:** `node server/main.ts` (lee `.env`: `ANTHROPIC_API_KEY`, `NOVA_*`) |
| Datos | **SQLite** con `node:sqlite` (sin dependencias). Al arrancar se cargan las 200 del kit si la BD está vacía |
| IA | `claude-opus-5-5` con salida JSON por esquema más un verificador de citas sin IA (motor de Antonio) |
| Nova | El cliente MCP con OAuth de `server/nova/`. Resultados guardados en caché para el modo demo |
| Despliegue | **Cloudflare Tunnel** desde un portátil del equipo a una URL pública fija, el fin de semana. El portátil no se suspende y queda enchufado |
| Contrato | `shared/types.ts`: `Persona`, `Intencion`, `Propuesta` (el Match de Antonio más `porque_para_el_otro`), `Quedada`, `Local`, `Conexion`, `Valoracion` |
| Ramas | `<stream>/<issue>-<tarea>`, PR corto a `main`. Cada PR cierra su issue (`Closes #N`) |

## Modelo de negocio (hipótesis que validamos este fin de semana)
| Quién paga | Precio inicial | Cómo lo validamos |
|---|---|---|
| **Locales** | **1,50 € por persona que llega** (verificado por check-in; si no llega, 0 €). Referencia: NoChat cobra 2 € por quedada en citas | 5 bares de la zona de Nova House: precio aceptable y carta de intención |
| **Usuarios Pro** | **9 €/mes**: más propuestas, "De parte de" ilimitado, prioridad en micro-encuentros | P18: 81 de 200 pagarían algo y 41 más de 10 €. Lo preguntamos al darse de alta |
| **Comunidades y eventos** | **250 € por evento** (hasta 100 asistentes) o licencia para Nova | Se lo preguntamos a Nova (Ramón y Cristian) en el pitch y el sábado |
| Empresas (más adelante) | Por intro aceptada con candidatos pasivos | Fuera del fin de semana |

Por qué ahora: la IA ha convertido el contacto online en ruido. Verse en persona es lo único que no se puede falsificar.

## Salida al mercado
1. **Este fin de semana:** los participantes del hackathon (unas 40 personas) con QR y tags. La sala hace de local, y además 1 o 2 bares cerca. **Objetivo: 25 altas, 10 quedadas cumplidas y 5 bares contactados con 2 cartas de intención.**
2. **Mes 1:** eventos de Nova y de comunidades de Madrid (Claude Community, hackathons). Modo evento gratis a cambio de datos. Primeros 20 locales en Tetuán, Chamberí y Malasaña.
3. **Mes 2-6:** de los eventos a la ciudad. Los asistentes siguen quedando entre eventos en locales asociados, y los locales sirven de canal (QR en las mesas). Integración con Nova.

## Hitos
| Milestone | Cuándo | Qué funciona |
|---|---|---|
| **M0 · En el aire** | Sáb 10:00 | URL pública, alta (formulario simple) y QR en la sala. Ya se capta gente |
| **M1 · Flujo con datos** | Sáb 13:00 | Alta → 3 propuestas a ciegas (motor real) → aceptar, con las 200 y los usuarios reales |
| **M2 · De principio a fin real** | Sáb 18:00 | Quedada en local o sala → faro → tap → conexión. Nova Recruiter dentro. **Congelamos funcionalidades a las 22:00** |
| **M3 · Entrega** | Dom 12:00 | Pulido, modo demo, README de un comando probado en limpio, vídeo de 1 min, deck. Entrega a las 15:30 |

## Pitch (máx. 5 diapositivas, 5 min con demo en directo)
1. **Problema:** citas de la sala, más 91 de 200 que reciben mensajes con IA, más 1.000 contactos frente a 50 reales.
2. **Usuario:** profesional que busca, senior saturado y local. Qué gana cada uno.
3. **Producto:** demo en directo con el jurado (propuesta a ciegas → faro → tap).
4. **Negocio:** los locales pagan por persona que llega, Pro y eventos. Tracción del fin de semana. Cartas de intención de bares.
5. **Siguientes pasos:** eventos de Nova → ciudad. Competencia: Timeleft (social), Boardy (online) y NoChat (citas).
