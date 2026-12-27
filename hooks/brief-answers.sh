#!/usr/bin/env bash
# SessionStart + UserPromptSubmit hook: stdout is added to Claude's context,
# so the rule is restated on every prompt instead of fading in long sessions.
cat <<'RULE'
Reply length rule (agents-kit-yk plugin), applies to every reply:
- The whole reply is at most 3 lines: one short line for each of the 3 most important points.
- No headings, no extra sections, no caveats list, no rerun instructions. Drop everything else.
- Then one last line offering to go deeper on any point.
- Exceptions only: code or a diff the user asked for, a file you were asked to write, or when the user explicitly asks for detail.
- Reply in the user's language.
RULE
