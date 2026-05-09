#!/bin/bash
# Warp notification utility using OSC escape sequences
# Usage: warp-notify.sh <title> <body>

TITLE="${1:-Notification}"
BODY="${2:-}"

# OSC 777 format: \033]777;notify;<title>;<body>\007
# Write directly to the terminal to ensure it reaches Warp
# When inside tmux, wrap in DCS passthrough and find the correct tty
# Detect tmux: check $TMUX first, fallback to checking if tmux server is reachable
# (hook subprocesses may not inherit $TMUX)
IN_TMUX=false
if [ -n "$TMUX" ]; then
  IN_TMUX=true
elif tmux display-message -p '' >/dev/null 2>&1; then
  IN_TMUX=true
fi

if [ "$IN_TMUX" = true ]; then
  # Use TMUX_PANE (-t flag) to get the tty of the specific pane where this process runs,
  # not the active pane. This ensures notifications work from background panes too.
  # Requires: set -g allow-passthrough all (in ~/.tmux.conf)
  if [ -n "$TMUX_PANE" ]; then
    TTY=$(tmux display-message -t "$TMUX_PANE" -p '#{pane_tty}' 2>/dev/null)
  else
    TTY=$(tmux display-message -p '#{pane_tty}' 2>/dev/null)
  fi
  if [ -n "$TTY" ] && [ -w "$TTY" ]; then
    printf '\033Ptmux;\033\033]777;notify;%s;%s\007\033\\' "$TITLE" "$BODY" > "$TTY" 2>/dev/null || true
  else
    printf '\033Ptmux;\033\033]777;notify;%s;%s\007\033\\' "$TITLE" "$BODY" 2>/dev/null || true
  fi
else
  printf '\033]777;notify;%s;%s\007' "$TITLE" "$BODY" > /dev/tty 2>/dev/null || true
fi
