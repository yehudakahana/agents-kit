# agents-kit-yk

A small, general setup for working with Claude Code on any frontend repo.
No keys, no project-specific data. Installs into the project only.

## What's inside
| Piece | File | What it does |
|---|---|---|
| Skill | `skills/repo-onboard` | Maps an unfamiliar repo and drafts a CLAUDE.md |
| Skill | `skills/plan-first` | Writes a plan and waits for approval before editing |
| Skill | `skills/review-diff` | Reviews the git diff: correctness, scope, conventions, tests, edge cases |
| Skill | `skills/verify` | Runs lint, type-check, tests, build; prefers affected projects in a monorepo |
| Subagent | `agents/frontend-reviewer.md` | Read-only reviewer with limited tools (Read, Glob, Grep) |
| Hook | `hooks/lint-changed.sh` | After each edit, lints the changed file and feeds errors back to Claude |
| Hook | `hooks/brief-answers.sh` | On session start and every prompt, tells Claude: whole reply max 3 lines (3 main points), then offer to go deeper |
| Hook | `hooks/block-dangerous.sh` | Blocks `rm -rf`, force push and hard reset before they run |
| CI agent | `.github/workflows/claude-pr-review.yml` | Reviews every PR automatically and posts inline comments |
| Headless | `scripts/explain-slow-build.sh` | `claude -p` example: analyzes a CI log and suggests fixes |
| Template | `CLAUDE.template.md` | Skeleton for a project CLAUDE.md |

## Install

**As a Claude Code plugin (recommended).** Inside Claude Code:
```
/plugin install agents-kit-yk --marketplace yehudakahana/agents-kit-yk
```
Or from the shell:
```bash
claude plugin marketplace add yehudakahana/agents-kit-yk
claude plugin install agents-kit-yk@yehudakahana-agents-kit
```
Skills run as `/agents-kit-yk:plan-first`, `/agents-kit-yk:verify` and so on. Hooks load with the plugin.

**Or copy into one project's `.claude/`** (no plugin):
```bash
git clone --depth 1 https://github.com/yehudakahana/agents-kit-yk /tmp/agents-kit-yk && bash /tmp/agents-kit-yk/install.sh
```

Hooks need bash (on Windows, Git Bash) and either `jq` or `node` on PATH. The CI workflow needs the Claude GitHub App and an `ANTHROPIC_API_KEY` secret.

## Design choices
- **Skills** hold team knowledge and load only when relevant.
- **Subagent** gets the fewest tools it needs: a reviewer cannot edit.
- **Hooks** enforce rules deterministically instead of relying on the prompt.
- **CI agent** is capped: max turns, timeout, allowed tools, one run per PR at a time.
- The agent writes the code; the developer stays responsible for every line.
