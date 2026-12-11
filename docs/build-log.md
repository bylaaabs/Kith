# Registro de trabajo con Claude Code

Para el criterio "Claude Code workflow" (15 %). Por cada bloque: qué se pidió, qué hizo Claude Code y qué revisó o corrigió una persona.

## Viernes 11
- Montaje del repo y del brief: Claude Code resumió la transcripción de la presentación y los criterios oficiales en `docs/brief.md`. Revisión humana: pendiente.
- Método de trabajo con agentes, copiado del reel de @azizbuildss: carpetas por stream, tablón en la issue #1 fijada, `scripts/board` y un hook SessionStart que carga el tablón en cada sesión. Claude Code lo montó y lo probó publicando un mensaje y leyendo el tablón. Corrección: la primera versión buscaba la issue con la búsqueda de GitHub, que tarda en indexar las issues nuevas, y no la encontraba. Ahora la busca filtrando por título.
