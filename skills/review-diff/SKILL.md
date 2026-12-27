---
name: review-diff
description: Use before declaring a task done, or when asked to review changes. Reviews the current git diff for correctness, conventions, tests and edge cases.
---

# Review the diff

Run `git diff` (and `git diff --staged`) and review every changed hunk.

Check, in this order:
1. **Correctness**: does it do what the task asked? Any logic errors, off-by-one, unhandled null/undefined, race conditions, stale closures, missing effect cleanup?
2. **Scope**: anything changed that the task did not need? Remove it.
3. **Conventions**: matches the repo's existing patterns, naming, folder structure, lint rules, TypeScript strictness. No `any` without a reason.
4. **Tests**: is the new behavior covered? Are existing tests still meaningful?
5. **Edge cases**: empty state, loading, error, large data, slow network, keyboard and screen-reader access, RTL if relevant.
6. **Performance**: unnecessary re-renders, heavy work on the main thread, bundle size impact of new imports.

Output:
- A short list of findings, most important first, each with file:line and a suggested fix.
- Then: "Ready" or "Not ready", in one line.

Do not rewrite code during review unless asked.
