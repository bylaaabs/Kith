# ClaudeHack: hackathon Nova × Claude (11-13 dic 2026)

Prototipo para reinventar el networking en la era de la IA. Entrega el domingo 13 a las 15:30 en Builderbase: repo, presentación y vídeo de demo. Se puntúa así: pitch 25 %, MVP 50 % y negocio 25 % (quién paga, por qué y por qué ahora). Contexto en `docs/brief.md` y propuestas en `docs/ideas.md`.

## Reglas
- La API o MCP de Nova Recruiter debe hacer el matching central, no ser un adorno (cuenta dentro del MVP, que vale el 50 %).
- El README tiene que arrancar con un solo comando en un ordenador limpio (la demo debe funcionar en directo: el vídeo de respaldo no puntúa).
- Registrar en `docs/build-log.md` cómo se usa Claude Code: agentes, herramientas, qué se corrigió a mano y por qué (es un campo opcional de la entrega y suma en "buen uso de Claude"). Hay que ser honesto y concreto.
- Siempre debe haber un modo demo con datos precargados por si falla la red o la API.
- No guardar en el repo credenciales ni datos de Nova sin anonimizar.

## Cómo trabajamos (léelo antes de cada tarea)
- Reparto de carpetas por stream y tablón de mensajes: `docs/flujo-agentes.md`. No edites carpetas de otro stream; si necesitas algo, pídelo en la issue "Message Board" mencionando al dueño.
- Publica en el tablón al terminar algo o al bloquearte, con el formato `[<Nombre>'s Claude] ...`.
- **Antes de empezar cualquier tarea** (arreglo, pulido o feature), mira `scripts/board encurso`. Si alguien ya tiene algo igual o que toca los mismos archivos, no lo empieces: díselo en el tablón mencionándole y deja que lo acabe quien lo empezó. Si está libre, resérvalo con `scripts/board empiezo ID "qué y qué archivos"` y, al acabar (PR abierta o descartado), libéralo con `scripts/board termino ID "resultado o PR"`.
- Datos: `resources/kit/kit_hackathon_networking/` (no versionado). Esquema y preguntas en `docs/recursos.md`. Las claves son `id`/`persona_id` (R001…) y `empresa_id`.
