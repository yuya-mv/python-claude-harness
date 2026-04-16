#!/usr/bin/env bash
set -u

INPUT_JSON="$(cat)"
FILE_PATH="$(node -e "
  const d = JSON.parse(process.argv[1]);
  console.log(d.tool_input?.file_path || d.tool_input?.path || '');
" "$INPUT_JSON" 2>/dev/null)"

if [[ -z "$FILE_PATH" || ! -f "$FILE_PATH" ]]; then
  exit 0
fi

case "$FILE_PATH" in
  *.py)
    ruff format "$FILE_PATH" 2>/dev/null || true
    ruff check --fix "$FILE_PATH" 2>&1 | head -20 || true
    ;;
esac
