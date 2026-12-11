# Recursos del hackathon

Los archivos están en `resources/`, que no se sube a git: el PDF de créditos lleva un enlace personal que no hay que compartir. El kit descomprimido está en `resources/kit/kit_hackathon_networking/`.

| Archivo | Qué es |
|---|---|
| `kit_hackathon_networking.zip` | El dataset (Excel, CSV y JSON), `LEEME.md` y `prompt_entrevista.txt` |
| `Nova_Hackathon_The_Challenge.pdf` | Las diapositivas del reto (10 páginas) |
| `Claude API Credits - ….pdf` | Cómo reclamar los 100 $ de créditos de la API |

## Dataset: encuesta de networking (200 personas)
Trayectorias reales de profesionales en España, anonimizadas: los nombres y las empresas son inventados y se han movido fechas. Las respuestas están **simuladas** a partir de los problemas que Nova ve en sus miembros. Para Nova es "un punto de partida para descubrir problemas, no una validación".

| Tabla | Filas | Clave |
|---|---|---|
| `respuestas` | 200 | `id` (R001…). Una fila por persona: perfil, trayectoria y P1-P26 |
| `historial_laboral` | 788 | `persona_id`, `empresa_id`, puesto, fechas inicio/fin |
| `empresas` | 655 | `empresa_id`: área, tamaño, ciudad, tipo (todas inventadas) |
| `relaciones` | 415 | `persona_a`/`persona_b`: tipo, contexto, desde, último contacto, cercanía, **confianza para pedir ayuda** (Sí/Quizá/No) |
| `cuestionario` | 72 | El significado de cada columna |

Preguntas clave:
- **Abiertas (las más ricas):** P2 situación · P4 con quién se ha conectado · P7-P8 comunidades y sus problemas · P9 reto profesional · P11 a quién quiere conocer · P12 mayor frustración · P13 qué ha probado · P17 herramienta ideal · P20-P21 uso de IA y mensajes escritos con IA · P22 en qué puede ayudar · P25 qué le hace contestar a un desconocido.
- **Lado de la oferta:** P22 y P22b, en qué puede ayudar o mentorizar (todos pueden mentorizar en algo). P23, si está contratando. P24, cuántos mensajes de desconocidos recibe al mes. Hay 8 recruiters (columna `rol_actual`).
- **Negocio:** P18, si pagaría y cuánto: No / hasta 10 €/mes / de 10 a 30 € / más de 30 € / solo si…
- **P26:** empresas donde le gustaría tener a alguien conocido dentro (con su `empresa_id`).
- **P19:** 80 personas aceptan una entrevista. Se las puede "entrevistar" con Claude usando `prompt_entrevista.txt` y su fila. Lo que digan es una hipótesis, no una prueba.

Reglas de Nova para el pitch: decir siempre de cuántas personas sale una cifra ("80 de 200"), y con menos de 20 contar casos en vez de dar porcentajes. Hay respuestas en inglés y en catalán, y algunas vacías.

Ejemplos que propone Nova:
- "Agrupa las frustraciones de P12 en 5 problemas, con cuántas personas menciona cada uno."
- "¿Quién de la red de R007 conoce a alguien dentro de las empresas objetivo de su P26?"
- "Haz de R129 con prompt_entrevista.txt: te voy a entrevistar."

## Nova Recruiter (MCP)
Es la plataforma de sourcing de Nova: busca entre más de 800 millones de perfiles públicos. Su MCP permite a Claude buscar candidatos y montar listas. La cuenta va en **staging** y el pago con **Stripe en modo test**, así que no se cobra nada.

Para tener acceso (diapositiva 6):
1. Crear cuenta en `recruiter-staging.novatalent.com/login`.
2. Ir a Settings › MCP.
3. Suscribirse al plan Growth.
4. En el checkout de Stripe, pagar con la tarjeta de prueba 4242 4242 4242 4242, cualquier caducidad futura y cualquier CVC.
5. Copiar la MCP Server URL, añadirla a Claude como conector y autorizar.

En Claude Code: `claude mcp add --transport http nova-recruiter <MCP Server URL>`, y luego `/mcp` para iniciar sesión.

## Créditos de la API de Claude
100 $ por participante, que se reclaman una sola vez con el **Org ID de la Console** (no el UUID de claude.ai) en el enlace del PDF. Si se reclama desde más de un perfil, bloquean. Los créditos solo sirven para la API.

## Diapositivas del reto: lo que no estaba en el brief
- **Problemas reales (citas):** "En arquitectura no hay ofertas, hay 'conocer a alguien'" (arquitecta, Sevilla) · "escribo mensajes de LinkedIn cuidados y nadie contesta" (product manager, Barcelona) · "allí tenía una red de 15 años; aquí nadie sabe quién soy" (diseñadora UX/UI, Málaga) · "no sé qué decir ni a quién escribir sin ser pesado" (ingeniero de procesos, Vigo) · "en los meetups siempre son los mismos hablando entre ellos" (account executive, Madrid) · "cambiar de trabajo sin que se entere mi empresa" (ingeniero solar, Zaragoza).
- **Áreas sugeridas:** redes sociales con IA porque LinkedIn está roto · nuevos tipos de eventos con IA · nuevas comunidades · agentes que conectan, aconsejan o gestionan · mentoría · redes dentro de empresas · otras formas de buscar trabajo (becarios, trabajos manuales) · idea propia. "We also value creativity."
- **Entrega:** el producto funcionando con enlace al repo, **un máximo de 5 diapositivas** (problema, usuario, producto, negocio y siguientes pasos) y un **vídeo de 1 minuto** de respaldo.
- **Jurado:** Javier Vadillo (Karumi), Ramón (Nova), Eduardo (Claude Community Madrid) y Cristian (Nova, que es quien resuelve dudas sobre los datos).
- **Agenda:** sábado a las 12:00 charla de Karumi y a las 15:30 charla de Cristian. Domingo a las 12:00 charla de Eduardo, a las 15:30 fin del build y entrega, y justo después las demos.
