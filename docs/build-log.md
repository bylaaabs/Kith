# Registro de trabajo con Claude Code

Para "buen uso de Claude" (dentro del MVP, 50 %) y para el apartado opcional "Cómo lo construiste con Claude Code" de la entrega. Por cada bloque: qué se pidió, qué hizo Claude Code y qué revisó o corrigió una persona.

## Viernes 11
- Montaje del repo y del brief: Claude Code resumió la transcripción de la presentación y los criterios oficiales en `docs/brief.md`. Revisión humana: pendiente.
- Método de trabajo con agentes, copiado del reel de @azizbuildss: carpetas por stream, tablón en la issue #1 fijada, `scripts/board` y un hook SessionStart que carga el tablón en cada sesión. Claude Code lo montó y lo probó publicando un mensaje y leyendo el tablón. Corrección: la primera versión buscaba la issue con la búsqueda de GitHub, que tarda en indexar las issues nuevas, y no la encontraba. Ahora la busca filtrando por título.
- Tablón, regla 3 (mencionar al compañero): Claude Code de Antonio añadió `scripts/board unread` y `wait` (adaptados de `tools/board` de azizu06/hackathon-agent-board) y un hook en cada mensaje, para que el agente mencionado se despierte solo. También arregló `read N`, que contaba líneas en vez de mensajes y cortaba los mensajes largos. Probado contra el tablón real sin publicar: leer, sin leer dos veces, espera con tiempo límite y menciones con 5 casos inventados (incluido un email que no debe contar como mención). Revisión humana: pendiente (PR para Álvaro).

## Sábado 12
- Diseño en Pencil (MCP de pen.dev): Claude Code dibujó las 12 pantallas por código con la marca de Nova y comprobó cada una con capturas y con el detector de texto recortado de Pencil. Corrección humana: Álvaro pidió que todo fuera nativo de Apple y que nada se pisara; se pasó a la paleta oscura de iOS, botones de 50 pt, objetivos de 44 pt y márgenes de 20, y se arreglaron 4 textos recortados que encontró el detector.
- Investigación del algoritmo: un subagente de investigación (Opus) leyó cómo emparejan Tinder, Hinge, OkCupid, Boardy, Lunchclub y los recomendadores recíprocos de la academia, y escribió `docs/investigacion-matching.md`, con cada dato marcado como fuente o como inferencia. Hallazgo que cambió el diseño: Gale-Shapley (Hinge) solo vale con dos grupos separados; en networking cualquiera queda con cualquiera, así que se empareja por rondas de puntuación conjunta.
- Contrato primero: Claude Code escribió `shared/api.md` (tipos, endpoints e interfaz del motor) antes de repartir el trabajo, para que tres agentes pudieran construir en paralelo sin pisarse.
- Construcción en paralelo: tres agentes `builder` (Opus), cada uno en su worktree y su carpeta: motor (`server/agents/`), servidor (`server/api/`, `server/data/`) y app iOS (`ios/`). La sesión principal revisa y une las ramas.
