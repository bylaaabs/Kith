#!/usr/bin/env bash
# UserPromptSubmit: enseña los mensajes del tablón que han llegado desde la última vez. Calla si no hay. Nunca falla.
cd "${CLAUDE_PROJECT_DIR:-.}" 2>/dev/null || exit 0
out=$(scripts/board unread 2>/dev/null) || exit 0
[[ -n $out ]] && printf 'Mensajes nuevos en el tablón:\n%s\n' "$out"
exit 0
