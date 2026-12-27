#!/usr/bin/env bash
# Pipes sample hook input into both hooks and checks exit codes.
# Run from the repo root: bash tests/hooks.sh
set -u
cd "$(dirname "$0")/.."
H="$PWD/hooks"
fail=0

check() { # name expected actual
  if [ "$2" = "$3" ]; then echo "ok   $1"; else echo "FAIL $1 (expected $2, got $3)"; fail=1; fi
}
run() { # hook json [project_dir]
  printf '%s' "$2" | CLAUDE_PROJECT_DIR="${3:-$PWD}" bash "$H/$1" >/dev/null 2>&1; echo $?
}

# block-dangerous.sh
check "blocks rm -rf"          2 "$(run block-dangerous.sh '{"tool_input":{"command":"rm -rf dist"}}')"
check "blocks force push"      2 "$(run block-dangerous.sh '{"tool_input":{"command":"git push --force"}}')"
check "allows ls"              0 "$(run block-dangerous.sh '{"tool_input":{"command":"ls"}}')"
check "blocks invalid JSON"    2 "$(run block-dangerous.sh 'not json')"

# brief-answers.sh (SessionStart): exits 0 and prints the rule
check "brief rule printed"     0 "$(bash "$H/brief-answers.sh" | grep -q "3 most important points"; echo $?)"

# lint-changed.sh
tmp=$(mktemp -d)
echo 'const x = 1' > "$tmp/a.js"
check "skips non-JS file"      0 "$(run lint-changed.sh '{"tool_input":{"file_path":"README.md"}}')"
check "skips missing file"     0 "$(run lint-changed.sh '{"tool_input":{"file_path":"nope.ts"}}')"
check "skips without eslint"   0 "$(run lint-changed.sh "{\"tool_input\":{\"file_path\":\"$tmp/a.js\"}}" "$tmp")"

# Fake eslint that always fails: the hook must surface it with exit 2, also for a CR path
mkdir -p "$tmp/node_modules/.bin"
printf '#!/usr/bin/env bash\necho "1:7 error fake"; exit 1\n' > "$tmp/node_modules/.bin/eslint"
chmod +x "$tmp/node_modules/.bin/eslint"
check "reports lint errors"    2 "$(run lint-changed.sh "{\"tool_input\":{\"file_path\":\"$tmp/a.js\"}}" "$tmp")"
check "reports with CR path"   2 "$(run lint-changed.sh "{\"tool_input\":{\"file_path\":\"$tmp/a.js\\r\"}}" "$tmp")"
# Clean lint: fake eslint that passes must give exit 0
printf '#!/usr/bin/env bash\nexit 0\n' > "$tmp/node_modules/.bin/eslint"
check "passes clean file"      0 "$(run lint-changed.sh "{\"tool_input\":{\"file_path\":\"$tmp/a.js\"}}" "$tmp")"

# Monorepo: eslint only inside the package, not at the project root
rm -rf "$tmp/node_modules"
mkdir -p "$tmp/packages/ui/src" "$tmp/packages/ui/node_modules/.bin"
echo 'const y = 1' > "$tmp/packages/ui/src/b.js"
printf '#!/usr/bin/env bash\necho "1:7 error fake"; exit 1\n' > "$tmp/packages/ui/node_modules/.bin/eslint"
chmod +x "$tmp/packages/ui/node_modules/.bin/eslint"
check "finds package eslint"   2 "$(run lint-changed.sh "{\"tool_input\":{\"file_path\":\"$tmp/packages/ui/src/b.js\"}}" "$tmp")"
rm -rf "$tmp"

# Same block-dangerous checks without jq on PATH (falls back to node)
nojq=$(mktemp -d); for b in bash node cat dirname tr grep mktemp; do ln -s "$(command -v $b)" "$nojq/$b"; done
runnojq() { printf '%s' "$2" | PATH="$nojq" bash "$H/$1" >/dev/null 2>&1; echo $?; }
check "no jq: blocks rm -rf"   2 "$(runnojq block-dangerous.sh '{"tool_input":{"command":"rm -rf dist"}}')"
check "no jq: allows ls"       0 "$(runnojq block-dangerous.sh '{"tool_input":{"command":"ls"}}')"
check "no jq: blocks bad JSON" 2 "$(runnojq block-dangerous.sh 'not json')"
rm -rf "$nojq"

exit $fail
