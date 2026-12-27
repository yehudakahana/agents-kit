#!/usr/bin/env bash
# Installs into the current project only (./.claude). Does not touch ~/.claude.
# Run from the root of the target repo:  bash /path/to/agents-kit-yk/install.sh
set -euo pipefail
KIT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
mkdir -p .claude/skills .claude/agents .claude/hooks
cp -R "$KIT/skills/." .claude/skills/
cp -R "$KIT/agents/." .claude/agents/
cp -R "$KIT/hooks/." .claude/hooks/
chmod +x .claude/hooks/*.sh
if [ -f .claude/settings.json ]; then
  echo "NOTE: .claude/settings.json exists. Merge hooks from $KIT/settings.example.json by hand."
else
  cp "$KIT/settings.example.json" .claude/settings.json
fi
echo "Installed into $(pwd)/.claude"
echo "Optional: copy $KIT/.github/workflows/claude-pr-review.yml to .github/workflows/"
