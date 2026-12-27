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

# Find the nearest local eslint, walking up from the file to the project root
# (works in monorepos where eslint lives in a package). No npx startup cost.
root=$(cd "${CLAUDE_PROJECT_DIR:-.}" && pwd)
dir=$(cd "$(dirname "$file")" && pwd)
eslint=""
while :; do
  if [ -x "$dir/node_modules/.bin/eslint" ]; then eslint="$dir/node_modules/.bin/eslint"; break; fi
  [ "$dir" = "$root" ] || [ "$dir" = "/" ] && break
  dir=$(dirname "$dir")
done
[ -n "$eslint" ] || exit 0  # no eslint in this project: skip

if ! out=$("$eslint" "$file" 2>&1); then
  echo "ESLint errors in $file:" >&2
  echo "$out" >&2
  exit 2
fi
exit 0
