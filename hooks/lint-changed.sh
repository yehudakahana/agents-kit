#!/usr/bin/env bash
# PostToolUse hook: after Claude edits or writes a TS/JS file, lint just that file.
# On lint errors, exit 2 so the errors are shown back to Claude to fix.
input=$(cat)
file=$(jq -r '.tool_input.file_path // ""' <<<"$input" 2>/dev/null | tr -d '\r')  # strip CR from native jq on Windows

case "$file" in
  *.ts|*.tsx|*.js|*.jsx) ;;
  *) exit 0 ;;
esac

[ -f "$file" ] || exit 0

# Use the project's local eslint directly (no npx startup cost); skip if the project has none
eslint="${CLAUDE_PROJECT_DIR:-.}/node_modules/.bin/eslint"
[ -f "$eslint" ] || exit 0

if ! out=$("$eslint" "$file" 2>&1); then
  echo "ESLint errors in $file:" >&2
  echo "$out" >&2
  exit 2
fi
exit 0
