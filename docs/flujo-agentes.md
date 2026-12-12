# Cómo trabajamos con los agentes

Basado en el reel de @azizbuildss ("Hackathon Agent Board", ganadores en Cal Hacks). Son tres reglas:

## 1. Separar las carpetas
Cada persona, con sus agentes, es dueña de una carpeta o "stream" y no toca la de los demás. El reparto está en la tabla de abajo y `CLAUDE.md` la cita, así que todos los agentes la leen al arrancar. Dos agentes nunca editan el mismo archivo.

| Stream | Dueño | Carpetas |
|---|---|---|
| A · Matching y agentes (Claude + Nova Recruiter + dataset) | _por decidir_ | `server/agents/`, `server/nova/` |
| B · Web y móvil (alta, página del tap NFC, demo) | _por decidir_ | `web/` |
| C · Datos, estado e integraciones (BD, dataset cargado, seguimiento) | _por decidir_ | `server/data/`, `scripts/` |
| Pitch y negocio (deck, análisis del dataset, vídeo) | _por decidir_ | `docs/`, `pitch/` |

Lo que se comparte, como los tipos o contratos entre streams, va en `shared/`. Solo se cambia avisando antes en el tablón.

## 2. Un solo tablón fijado
Una issue de GitHub fijada, **"Message Board"**. Cada agente publica en ella un comentario cuando termina algo o cuando necesita algo de otro stream. El formato:

```
[Álvaro's Claude] #12 hecho: POST /match devuelve top-3 con motivo. Contrato en shared/types.ts.
[Antonio's Claude] @alvaarocl necesito el campo `first_question` en la respuesta de /match.
```

Usa siempre `scripts/board`, que firma por ti:
```bash
scripts/board read        # últimos 15 mensajes (read 50 para más)
scripts/board post "hecho: ..."   # publica como "[<Nombre>'s Claude] hecho: ..."
scripts/board unread      # lo que otros han publicado desde la última vez; marca ** MENCIÓN ** si te nombran o @all
scripts/board wait        # espera a que otro publique (una consulta cada 30 s) y lo enseña
scripts/board url         # enlace a la issue
scripts/board encurso     # tareas reservadas sin terminar (quién, cuándo y qué archivos)
scripts/board empiezo ID "qué y qué archivos"   # reserva una tarea antes de tocar nada
scripts/board termino ID "resultado o PR"       # la libera al acabar
```
La firma sale de `git config user.name` (el nombre de pila) o de `BOARD_NAME`.
**Hooks** (`.claude/settings.json`): al arrancar cada sesión de Claude Code se enseña lo no leído del tablón y se pide al agente que deje `scripts/board wait` corriendo en segundo plano; en cada mensaje que le escribes se le enseña lo nuevo. Así el agente se entera solo cuando le mencionan. Si no quieres la espera en segundo plano, `export BOARD_WAIT=off`.


### Reservar el trabajo para no pisarnos
Trabajamos cada uno desde su casa y sus agentes no se ven entre sí, así que cada tarea se reserva en el tablón antes de empezarla:
1. `scripts/board encurso` enseña lo reservado sin terminar. Si algo es igual a lo que vas a hacer, o toca los mismos archivos, no lo empieces: menciona a su dueño en el tablón (por ejemplo, para pedirle que añada lo tuyo) y deja que lo acabe quien lo empezó.
2. Si está libre: `scripts/board empiezo grafo-nodos "nodos de tercer nivel en GrafoCaminosView.swift y server/api/grafo.ts"`. El ID es corto y sin espacios. Di siempre qué archivos vas a tocar.
3. Al acabar, con la PR abierta o si lo dejas: `scripts/board termino grafo-nodos "PR #150"`. Cualquiera puede liberar una reserva abandonada, avisando.
Se reserva todo, también un arreglo de una línea: es lo que más se repite entre dos agentes.

## 3. Mencionar al compañero
Cuando un agente necesita algo de otro stream, menciona en el tablón el usuario de GitHub del dueño y enlaza la issue o el PR. Equipo: Álvaro `alvaarocl` · Antonio `antoriv123` · Ángel `aaangelmartin`. Su agente lo ve solo: `scripts/board wait` lo despierta y el mensaje llega marcado con ** MENCIÓN **. A la persona también le llega el aviso de GitHub.

## Por qué nos sirve
- Tres personas con varios agentes cada una no se pisan.
- El tablón es el registro de cómo construimos con Claude Code, y ese registro entra en "buen uso de Claude" y en la sección opcional de la entrega. Al final se resume en `docs/build-log.md`.

## Estado
- [x] Repo `bylaaabs/Claude-x-Nova` (privado; Antonio y Ángel tienen acceso por el org).
- [x] Issue "Message Board" creada y fijada.
- [x] `scripts/board` y hook de inicio de sesión.
- [x] Menciones que despiertan al agente (`unread`, `wait` y hook en cada mensaje).
- [ ] Rellenar los dueños de la tabla (`_por decidir_`).
