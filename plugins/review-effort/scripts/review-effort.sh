#!/usr/bin/env bash
# Profile
#   Purpose:  Starts the reading-time estimate for every answer Claude Code displays, but only
#             once /review-effort:setup has found a working python3.
#   Trigger:  Claude Code hook MessageDisplay (hooks/hooks.json), for every displayed answer.
#   Reads:    the hook input on stdin (passed on unread to review_effort.py); the config file
#             ~/.claude/review-effort/config, only the key "python" (path to python3).
#   Does:
#     - without the config file, or if the path in it is not executable: reads the input and
#       exits silently
#     - otherwise hands over to review_effort.py with that python3 (exec, no second process)
#   Result:   Nothing itself; the reading-time line comes from review_effort.py. Never an error
#             message, never output of its own, no log.
#   Limits:   Does nothing until setup has run. Never looks for python3 itself, so on macOS the
#             install dialog of the /usr/bin/python3 placeholder never opens. macOS and Linux.
#
# review-effort — entry point for the MessageDisplay hook.
#
# Does nothing until /review-effort:setup has found a working python3 and
# written its path to the config file. Only then is python3 started, so a
# missing python3 never shows an error, and on macOS never opens the install
# dialog of the /usr/bin/python3 placeholder.
#
# macOS and Linux. Needs bash; the estimate itself needs python3 (3.8 or later).

CONF="$HOME/.claude/review-effort/config"

# Leaving without a word: read the input first, so Claude Code's write to the
# hook never meets a closed pipe.
skip() { cat > /dev/null; exit 0; }

[ -f "$CONF" ] || skip

PY=
while IFS='=' read -r key value; do
    [ "$key" = python ] && PY=$value
done < "$CONF"
[ -n "$PY" ] && [ -x "$PY" ] || skip

exec "$PY" "$(dirname "$0")/review_effort.py"
