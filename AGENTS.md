# AGENTS.md: reglas para cualquier agente (Claude, ChatGPT, Codex, Cursor…)

Repo del equipo laaabs (Álvaro `alvaarocl`, Antonio `antoriv123` y Ángel `aaangelmartin`) para el hackathon Claude × Nova. Las reglas completas están en `CLAUDE.md` y `docs/flujo-agentes.md`. Valen igual para todos los agentes.

## Antes de empezar cualquier tarea: resérvala
Trabajamos cada uno desde su casa y nuestros agentes no se ven entre sí. Para no hacer dos veces lo mismo:
1. **Mira lo que ya está en curso:** `scripts/board encurso`. Lista las tareas reservadas sin terminar, con su dueño y los archivos que toca.
2. **Si algo es igual o toca los mismos archivos, no lo empieces.** Menciona a su dueño en el tablón y deja que lo acabe quien lo empezó.
3. **Si está libre, resérvala:** `scripts/board empiezo ID "qué vas a hacer y qué archivos tocas"`. El ID es corto y sin espacios, por ejemplo `fix-tap-409`.
4. **Al acabar** (PR abierta o si lo dejas): `scripts/board termino ID "PR #… o resultado"`.

Se reserva todo, también un arreglo de una línea.

Si no puedes ejecutar `scripts/board` (necesita `gh` con sesión iniciada), escribe tú el comentario en la issue «Message Board» (`scripts/board url`) con este formato exacto:
`[<Nombre>'s <agente>] 🔒 EMPIEZO [ID] qué y qué archivos` y, al acabar, `[<Nombre>'s <agente>] ✅ TERMINO [ID] PR #…`.

## Además
- Publica en el tablón al terminar algo o al bloquearte, con el formato `[<Nombre>'s <agente>] ...`.
- No edites carpetas de otro stream sin avisar (`docs/flujo-agentes.md`). Lo compartido va en `shared/` y se cambia avisando antes.
- Nada de credenciales en el repo, ni datos de Nova sin anonimizar.
- Debe quedar siempre un modo demo con datos precargados, por si falla la red o la API.
- Cartas y sobres: usa siempre `CartaKith` (ios/Kith/Views/Onboarding/WelcomeView.swift), la del sobre de la bienvenida. No crees otro sobre.
