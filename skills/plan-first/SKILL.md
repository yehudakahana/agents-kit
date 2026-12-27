---
name: plan-first
description: Use before any non-trivial code change (new feature, refactor, multi-file fix). Write a short plan and wait for approval before editing files.
---

# Plan first

Before changing code:

1. Restate the task in 1-2 lines. List anything ambiguous as questions.
2. Find the relevant files and existing patterns. Prefer extending what exists over adding new abstractions or dependencies.
3. Write a plan:
   - Files to change or add, and why
   - Approach in 3-6 steps, smallest useful step first
   - How it will be verified (tests, build, manual check)
   - Risks and open questions
4. Stop and wait for approval. Do not edit files until the plan is approved.
5. While implementing, work step by step. After each step, show a short diff summary and run the relevant check.

Rules:
- No new dependencies without saying why and asking.
- Keep each change small enough to review in under a minute.
- If the plan turns out wrong, stop and say so instead of improvising.
