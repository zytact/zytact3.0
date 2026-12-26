#!/usr/bin/env bash
set -uo pipefail
source "$(dirname "$0")/env.sh"
timeout 5 node "$SKILL_DIR/scripts/drive.mjs" close >/dev/null 2>&1 || true
if is_windows; then
  source "$SKILL_DIR/scripts/windows.sh"
  for name in browser dev; do
    pidfile="$STATE/$name.pid"
    [ -f "$pidfile" ] && win_kill_tree "$(cat "$pidfile")"
    rm -f "$pidfile" "$STATE/$name.log" "$STATE/$name.err.log"
  done
  win_kill_browser
else
  for name in relay dev; do
    pidfile="$STATE/$name.pid"
    [ -f "$pidfile" ] && kill -- -"$(cat "$pidfile")" 2>/dev/null
    rm -f "$pidfile" "$STATE/$name.log"
  done
  if [ -n "${WSL_DISTRO_NAME:-}" ]; then source "$SKILL_DIR/scripts/wsl.sh"; wsl_kill_browser; fi
fi
echo "cleaned up. evidence kept in $EVIDENCE"
