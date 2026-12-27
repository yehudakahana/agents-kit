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

# No eslint in this project: skip instead of blocking every edit
npx --no-install eslint --version >/dev/null 2>&1 || exit 0

if ! out=$(npx --no-install eslint "$file" 2>&1); then
  echo "ESLint errors in $file:" >&2
  echo "$out" >&2
  exit 2
fi
exit 0
