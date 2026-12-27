---
name: verify
description: Use after making changes, or when asked to check that the project still works. Runs lint, type-check, tests and build, and reports what failed.
---

# Verify

1. Read `package.json` scripts (and the monorepo tool config if present: nx.json, turbo.json, pnpm-workspace.yaml) to find the right commands. Do not guess commands.
2. Run, in this order, stopping to report on the first failure:
   - lint
   - type-check (`tsc --noEmit` or the repo's script)
   - unit tests
   - build
3. In a monorepo, prefer running only affected projects (e.g. `nx affected`, `turbo run --filter=...[HEAD^1]`) and say which ones ran.
4. For each failure: show the exact error, the likely cause, and the smallest fix. Ask before applying fixes outside the files changed for this task.
5. Finish with a summary table: check | result | time.

Never mark a task done if any check failed or was skipped. Say what was skipped and why.
