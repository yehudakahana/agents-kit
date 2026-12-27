---
name: repo-onboard
description: Use at the start of work on an unfamiliar repository. Maps the repo and drafts a short CLAUDE.md so later work follows its conventions.
---

# Onboard to a repo

1. Map the repo, briefly:
   - Package manager and monorepo tool (pnpm/npm/yarn, Nx/Turborepo, workspaces)
   - Apps vs shared packages, and what depends on what
   - Build tool (Vite, Webpack, Rspack, Next.js), test tools (Vitest/Jest, Playwright), lint/format setup
   - Main scripts: dev, build, test, lint
   - Conventions visible in the code: folder structure, naming, state management, styling approach
2. Report the map in under 20 lines.
3. Draft a CLAUDE.md from `CLAUDE.template.md` (if available) with only what was actually found. Mark anything unknown as "unknown" instead of guessing.
4. Ask before writing the file to the repo.
