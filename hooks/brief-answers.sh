#!/usr/bin/env bash
# SessionStart hook: stdout is added to Claude's context at the start of every session.
cat <<'RULE'
Response rule (from the agents-kit-yk plugin):
- Every reply: cover only the 3 most important points, in at most 3 lines.
- End with a one-line offer to go deeper on any of them.
- Exceptions: code, diffs, plans you are asked to write, and anything the user explicitly asks to be detailed.
- Reply in the user's language.
RULE
