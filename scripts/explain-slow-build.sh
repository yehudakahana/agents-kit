#!/usr/bin/env bash
# Headless agent example: run Claude Code non-interactively from a script or CI job.
# Usage: bash scripts/explain-slow-build.sh build-log.txt
set -euo pipefail
LOG="${1:?path to a build or CI log}"

claude -p "Read $LOG. Find the 3 slowest steps and the likely reason for each.
Suggest one concrete fix per step (cache, parallelism, skipping unaffected work).
Answer as a short markdown table: step | time | likely cause | fix." \
  --allowedTools "Read" \
  --max-turns 5
