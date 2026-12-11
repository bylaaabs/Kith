# Onboarding: ponerte con tu Claude (Ángel, Antonio)

Son unos 15 minutos. Al terminar, tu Claude Code tendrá el contexto del reto, los datos y el tablón del equipo.

## 1. Requisitos
- Claude Code instalado y con sesión iniciada.
- GitHub CLI con sesión iniciada en tu cuenta (`aaangelmartin` / `antoriv123`):
  ```bash
  gh auth login
  gh repo view bylaaabs/Claude-x-Nova   # si sale, tienes acceso
  ```

## 2. Clonar y firmar
```bash
git clone https://github.com/bylaaabs/Claude-x-Nova.git
cd Claude-x-Nova
git config user.name "Ángel Martín"   # tus mensajes al tablón salen como [Ángel's Claude]
```

## 3. Datos (no están en git)
1. En BuilderBase › Recursos, descarga `kit_hackathon_networking.zip`. Si quieres, baja también `Nova_Hackathon_The_Challenge.pdf`.
2. Descomprímelo de forma que quede así:
   ```bash
   mkdir -p resources/kit && unzip ~/Downloads/kit_hackathon_networking.zip -d resources/kit
   ls resources/kit/kit_hackathon_networking   # LEEME.md, csv/, json/, encuesta_networking.xlsx…
   ```
`resources/` está en `.gitignore`, así que no se sube nada de ahí.

## 4. Créditos de la API de Claude (100 $ por persona)
Están en el PDF de créditos de BuilderBase › Recursos. Reclámalos con el **Org ID de la Console** (console.anthropic.com), no con el UUID de claude.ai, y **una sola vez**. Guarda la clave en tu `.env`, que no se sube.

## 5. Nova Recruiter (MCP)
Si alguien del equipo ya tiene la URL del MCP, pídela en el tablón. Si no, sigue los pasos de `docs/recursos.md` › Nova Recruiter (staging, plan Growth, tarjeta de prueba de Stripe). Para conectarlo:
```bash
claude mcp add --transport http nova-recruiter <MCP Server URL>
# luego, dentro de Claude Code: /mcp → nova-recruiter → iniciar sesión
```

## 6. Abrir Claude Code
```bash
claude
```
- La primera vez te pedirá aprobar el **hook** del proyecto (`.claude/settings.json`). Acéptalo: es el que te enseña los últimos mensajes del tablón al empezar.
- `CLAUDE.md` se carga solo y tiene las reglas, los criterios y dónde está cada cosa.

Primer mensaje para tu Claude (cópialo tal cual):
```text
Soy Ángel, del equipo laaabs. Lee CLAUDE.md, docs/brief.md, docs/recursos.md y docs/flujo-agentes.md.
Comprueba que el kit está en resources/kit/kit_hackathon_networking y que scripts/board read funciona.
Dime en 5 líneas qué stream llevo (o propón uno si está "por decidir"), qué carpetas puedo tocar
y cuál sería mi primera tarea. Después publica en el tablón que me he incorporado.
```

## 7. Reglas del día a día
- **Toca solo las carpetas de tu stream** (tabla en `docs/flujo-agentes.md`). Si necesitas algo de otro stream, pídelo en el tablón mencionando al dueño: Álvaro `@alvaarocl`, Antonio `@antoriv123`, Ángel `@aaangelmartin`.
- **Publica en el tablón** cuando termines algo o te bloquees: `scripts/board post "hecho: …"`.
- **`shared/`** guarda los contratos entre streams. No lo cambies sin avisar antes en el tablón.
- **Trabaja en ramas** (`git switch -c <stream>/<tarea>`) y abre PRs cortos hacia `main`.
- **Apunta en `docs/build-log.md`** lo que hizo Claude y lo que corregiste a mano. Lo valoran en "buen uso de Claude".
- **Nunca subas** credenciales, `.env` ni datos de `resources/`.

## Si algo falla
- `scripts/board` dice que no encuentra la issue: comprueba `gh auth status` y borra `.git/board-issue`.
- El hook no muestra nada: ejecuta `scripts/board read` a mano. Si funciona, revisa que aprobaste el hook (`/hooks`).
