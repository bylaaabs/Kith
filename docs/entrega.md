# Entrega en BuilderBase (domingo 13, antes de las 15:30)

Borrador para copiar en el formulario. Antes de enviar, revisad las cifras marcadas con (comprobar).

## Repositorio
https://github.com/bylaaabs/Claude-x-Nova

Arranque en un ordenador limpio con Node 26: `npm run demo` (sin claves ni red, con el motor real y los datos ya calculados). Los detalles están en el README.

## Presentación y vídeo
- Deck: (enlace; lo ponen Antonio y Ángel)
- Vídeo de demo: (enlace; lo ponen Antonio y Ángel)

## Cómo lo construimos con Claude Code (opcional)

Éramos tres personas y cada una trabajaba con Claude Code en su propia carpeta del repo y en su propio worktree. Nos coordinamos con un tablón: una issue de GitHub que `scripts/board` lee y escribe. Un hook de inicio enseña los mensajes nuevos, y cada Claude reclama una tarea antes de empezarla para no duplicar trabajo. El registro completo está en `docs/build-log.md`.

- **Herramientas (MCP):**
  - **Nova Recruiter** (OAuth): da los criterios de búsqueda de los 200 perfiles del kit, que son el centro del matching.
  - **Pencil** (pen.dev): dibujó las 12 pantallas por código y comprobó cada una con capturas.
  - **Chrome**: lo usamos para el login de Nova.
- **Subagentes, solo cuando compensaba:**
  - un `builder` (Opus) en su worktree para tareas aisladas con mucha salida, como el rediseño de propuestas o el tap y agitar;
  - revisores independientes de solo lectura, que encontraron 16 fallos del tap y el agitar y un arranque roto en un clon limpio;
  - el resto lo hizo la sesión principal.
- **Claude dentro del producto:**
  - etiqueta qué busca y qué ofrece cada perfil;
  - escribe el porqué de cada pareja, con un verificador que exige una cita literal de los dos perfiles y rechaza las parejas que el propio Claude puntúa como flojas;
  - hace la entrevista del alta.
  - Hay un tope de gasto en el código (25 $), y en total hemos gastado unos 7,5 $ (comprobar).
  - El modo demo sirve todo desde caché: no llama a Claude, no usa la red y responde en menos de un segundo.
- **Qué corregimos a mano y por qué:**
  - el peso de Nova en la puntuación: con 0,5 fallaba el banco de pruebas con candidatos de Nova, y se quedó en 0,45;
  - la demo enseñaba con texto de plantilla parejas que Claude había rechazado: ahora usa las que Claude aprueba;
  - en el servidor público se podía entrar como cualquier persona del kit: ahora solo en modo demo;
  - Xcode 27 exigía `nonisolated` en 40 formas de SwiftUI;
  - las preguntas del alta eran fijas y una estaba mal formulada, así que se reescribieron;
  - el alta por voz se quitó después de hablar con mentores.

## Demo: Con/Sin Nova

R007 (busca Head of Product o CPO) con R080, de su semana en caché: 5.ª sin Nova, 2.ª con Nova (`node --test server/agents/traza.test.ts` la imprime; en la app, "Cómo te ha encontrado Nova" en el porqué de la propuesta).
