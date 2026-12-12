#!/usr/bin/env bash
# SessionStart: enseña lo nuevo del tablón y pide al agente que deje una espera en segundo plano. Nunca falla.
cd "${CLAUDE_PROJECT_DIR:-.}" 2>/dev/null || exit 0
echo "## Tablón del equipo (issue Message Board). Reglas en CLAUDE.md y docs/flujo-agentes.md"
if out=$(scripts/board unread 2>&1); then
  [[ -n $out ]] && printf 'Mensajes sin leer:\n%s\n' "$out" || echo "Sin mensajes nuevos."
else
  echo "No se pudo leer el tablón ($(head -n 1 <<<"$out")). Prueba luego con scripts/board unread."
fi
if enc=$(scripts/board encurso 2>/dev/null); then
  printf '\nEn curso (no empieces nada igual ni toques esos archivos; reserva lo tuyo con scripts/board empiezo):\n%s\n' "$enc"
fi
if [[ ${BOARD_WAIT:-} != off ]]; then
  cat <<'MSG'
Tablón: lanza ahora UN comando Bash en segundo plano (run_in_background): `scripts/board wait`. Cuando termine, su salida son mensajes nuevos: si llevan ** MENCIÓN **, actúa y contesta en el tablón; si no, revisa tu trabajo solo si te afecta (sin contestar por contestar). Después vuelve a lanzar `scripts/board wait` en segundo plano. Nunca dos a la vez.
MSG
fi
exit 0
