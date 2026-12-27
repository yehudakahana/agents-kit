#!/usr/bin/env bash
# PreToolUse hook on Bash: block destructive commands before they run.
input=$(cat)
command=$(jq -er '.tool_input.command // ""' <<<"$input" | tr -d '\r'; exit "${PIPESTATUS[0]}") || { echo "Blocked: can't read hook input" >&2; exit 2; }

case "$command" in
  *"rm -rf"*|*"git push --force"*|*"git push -f"*|*"git reset --hard"*)
    echo "Blocked by hook: '$command' is destructive. Ask the user first." >&2
    exit 2 ;;
esac
exit 0
