#!/usr/bin/env bash
# Shared helper for the hooks: json_get <dotted.path> reads a field from $input.
# Uses jq when installed, otherwise node, so the hooks work without jq (common on Windows).
json_get() {
  if command -v jq >/dev/null 2>&1; then
    local out
    out=$(jq -er "$1 // \"\"" <<<"$input") || return 1   # keep jq's exit status
    printf '%s' "${out//$'\r'/}"                         # strip CR from native jq on Windows
  elif command -v node >/dev/null 2>&1; then
    node -e '
      let d = ""; process.stdin.on("data", c => d += c).on("end", () => {
        try {
          const v = process.argv[1].split(".").filter(Boolean).reduce((a, k) => a == null ? a : a[k], JSON.parse(d));
          process.stdout.write(v == null ? "" : String(v));
        } catch { process.exit(1); }
      });' "$1" <<<"$input"
  else
    echo "agents-kit-yk hooks need jq or node on PATH" >&2
    return 1
  fi
}
