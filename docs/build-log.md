# Registro de trabajo con Claude Code

Para "buen uso de Claude" (dentro del MVP, 50 %) y para el apartado opcional "Cómo lo construiste con Claude Code" de la entrega. Por cada bloque: qué se pidió, qué hizo Claude Code y qué revisó o corrigió una persona.

## Viernes 11
- Montaje del repo y del brief: Claude Code resumió la transcripción de la presentación y los criterios oficiales en `docs/brief.md`. Revisión humana: pendiente.
- Método de trabajo con agentes, copiado del reel de @azizbuildss: carpetas por stream, tablón en la issue #1 fijada, `scripts/board` y un hook SessionStart que carga el tablón en cada sesión. Claude Code lo montó y lo probó publicando un mensaje y leyendo el tablón. Corrección: la primera versión buscaba la issue con la búsqueda de GitHub, que tarda en indexar las issues nuevas, y no la encontraba. Ahora la busca filtrando por título.
- Tablón, regla 3 (mencionar al compañero): Claude Code de Antonio añadió `scripts/board unread` y `wait` (adaptados de `tools/board` de azizu06/hackathon-agent-board) y un hook en cada mensaje, para que el agente mencionado se despierte solo. También arregló `read N`, que contaba líneas en vez de mensajes y cortaba los mensajes largos. Probado contra el tablón real sin publicar: leer, sin leer dos veces, espera con tiempo límite y menciones con 5 casos inventados (incluido un email que no debe contar como mención). Revisión humana: pendiente (PR para Álvaro).
