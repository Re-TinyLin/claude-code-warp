#!/bin/bash
# Hook script for Claude Code SessionStart event
# Shows welcome message and Warp detection status

# Check if running in Warp terminal (also detect Warp when inside tmux)
# Hook subprocesses may not inherit env vars, so also check tmux global environment
EFFECTIVE_TERM_PROGRAM="$TERM_PROGRAM"
if [ "$EFFECTIVE_TERM_PROGRAM" != "WarpTerminal" ]; then
  TMUX_TERM="$(tmux show-environment -g TERM_PROGRAM 2>/dev/null | sed 's/^TERM_PROGRAM=//')"
  [ -n "$TMUX_TERM" ] && EFFECTIVE_TERM_PROGRAM="$TMUX_TERM"
fi
if [ "$EFFECTIVE_TERM_PROGRAM" = "WarpTerminal" ]; then
    # Running in Warp - notifications will work
    cat << 'EOF'
{
  "systemMessage": "🔔 Warp plugin active. You'll receive native Warp notifications when tasks complete or input is needed."
}
EOF
else
    exit 0
fi
