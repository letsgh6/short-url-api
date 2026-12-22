#!/usr/bin/env bash
# PostToolUse (Edit|Write): po zmianie pliku .py robi `ruff format` i `ruff check`.
# Dla plików z tests/ uruchamia też `pytest <plik>` (bez progu pokrycia, bo to tylko jeden plik).
# Przy błędach lintu lub testów zwraca JSON z additionalContext, żeby agent sam poprawił kod.
# (W PostToolUse exit 2 nie jest honorowany, więc wynik idzie przez stdout.)
# Wymaga jq i uv; bez nich hook po prostu nic nie robi.

command -v jq >/dev/null 2>&1 || exit 0
command -v uv >/dev/null 2>&1 || exit 0

file=$(jq -r '.tool_input.file_path // empty')
[[ "$file" == *.py && "$file" != */.venv/* ]] || exit 0
[[ -f "$file" ]] || exit 0

cd "${CLAUDE_PROJECT_DIR:-.}" || exit 0

uv run --quiet ruff format "$file" >/dev/null 2>&1

msg=""

if ! out=$(uv run --quiet ruff check "$file" 2>&1); then
  msg="ruff check zgłasza błędy po edycji ${file##*/}. Popraw je:
${out}"
fi

if [[ "${file#"$PWD"/}" == tests/* ]]; then
  out=$(uv run --quiet pytest "$file" --no-cov 2>&1)
  status=$?
  # 5 = brak testów w pliku (np. conftest.py), to nie jest błąd
  if ((status != 0 && status != 5)); then
    msg+="${msg:+

}pytest nie przeszedł po edycji ${file##*/} (kod ${status}):
$(tail -n 80 <<<"$out")"
  fi
fi

if [[ -n "$msg" ]]; then
  jq -n --arg msg "$msg" \
    '{hookSpecificOutput: {hookEventName: "PostToolUse", additionalContext: $msg}}'
fi

exit 0
