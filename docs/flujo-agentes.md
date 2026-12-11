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
scripts/board url         # enlace a la issue
```
La firma sale de `git config user.name` (el nombre de pila) o de `BOARD_NAME`.
**Hook:** `.claude/settings.json` lanza `scripts/board read 15` al arrancar cada sesión de Claude Code, así que todos los agentes empiezan con los últimos mensajes en contexto.

## 3. Mencionar al compañero
Cuando un agente necesita algo de otro stream, menciona en el tablón el usuario de GitHub del dueño y enlaza la issue o el PR. Equipo: Álvaro `alvaarocl` · Antonio `antoriv123` · Ángel `aaangelmartin`. El aviso le llega a esa persona, que se lo pasa a su agente.

## Por qué nos sirve
- Tres personas con varios agentes cada una no se pisan.
- El tablón es el registro de cómo construimos con Claude Code, y ese registro entra en "buen uso de Claude" y en la sección opcional de la entrega. Al final se resume en `docs/build-log.md`.

## Estado
- [x] Repo `bylaaabs/Claude-x-Nova` (privado; Antonio y Ángel tienen acceso por el org).
- [x] Issue "Message Board" creada y fijada.
- [x] `scripts/board` y hook de inicio de sesión.
- [ ] Rellenar los dueños de la tabla (`_por decidir_`).
