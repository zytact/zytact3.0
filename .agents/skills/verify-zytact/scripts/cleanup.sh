#!/usr/bin/env bash
set -uo pipefail
source "$(dirname "$0")/env.sh"
timeout 5 node "$SKILL_DIR/scripts/drive.mjs" close >/dev/null 2>&1 || true
MODE="$(verify_mode)"
if [ "$MODE" = "windows" ]; then
  source "$SKILL_DIR/scripts/windows.sh"
  [ -f "$STATE/dev.pid" ] && win_kill_tree "$(cat "$STATE/dev.pid")"
  rm -f "$STATE/dev.pid" "$STATE/browser.pid" "$STATE/dev.log" "$STATE/dev.err.log"
  win_kill_browser
else
  for name in relay dev; do
    pidfile="$STATE/$name.pid"
    [ -f "$pidfile" ] && kill -- -"$(cat "$pidfile")" 2>/dev/null
    rm -f "$pidfile" "$STATE/$name.log"
  done
  if [ "$MODE" = "wsl" ]; then source "$SKILL_DIR/scripts/wsl.sh"; wsl_kill_browser; fi
fi
echo "cleaned up. evidence kept in $EVIDENCE"
