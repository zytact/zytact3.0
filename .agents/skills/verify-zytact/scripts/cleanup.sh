#!/usr/bin/env bash
set -uo pipefail
source "$(dirname "$0")/env.sh"

MODE="$(verify_mode)"
OWNER=""
if [ -f "$STATE/mode" ]; then
  OWNER="$(cat "$STATE/mode")"
elif [ -f "$STATE/relay.pid" ]; then
  OWNER="wsl"
elif [ -f "$STATE/browser.pid" ]; then
  OWNER="windows"
fi

if [ -n "$OWNER" ] && [ "$OWNER" != "$MODE" ]; then
  echo "Refusing cleanup: verification session was launched under '$OWNER', but current shell is '$MODE'. Run cleanup.sh from '$OWNER'." >&2
  exit 1
fi

if [ -z "$OWNER" ] && [ -f "$STATE/dev.pid" ]; then
  echo "Refusing cleanup: $STATE/dev.pid exists without route ownership ($STATE/mode). Remove or stop it from the shell that launched it." >&2
  exit 1
fi

timeout 5 node "$SKILL_DIR/scripts/drive.mjs" close >/dev/null 2>&1 || true

if [ "$MODE" = "windows" ]; then
  source "$SKILL_DIR/scripts/windows.sh"
  dev_stopped=1
  browser_stopped=1
  if [ -f "$STATE/dev.pid" ]; then
    dev_pid="$(cat "$STATE/dev.pid")"
    dev_start=""
    [ -f "$STATE/dev.start" ] && dev_start="$(cat "$STATE/dev.start")"
    if ! win_kill_verified_tree "$dev_pid" "$dev_start"; then
      echo "Failed to verify or stop dev server PID $dev_pid; keeping $STATE/dev.pid." >&2
      dev_stopped=0
    fi
  fi
  if ! win_kill_browser; then
    echo "Failed to stop verification Edge process; keeping $STATE/browser.pid." >&2
    browser_stopped=0
  else
    rm -f "$STATE/browser.pid"
  fi
  if [ "$dev_stopped" -eq 1 ]; then
    rm -f "$STATE/dev.pid" "$STATE/dev.start" "$STATE/dev.log" "$STATE/dev.err.log"
  fi
  if [ "$dev_stopped" -eq 1 ] && [ "$browser_stopped" -eq 1 ]; then
    rm -f "$STATE/mode"
  else
    exit 1
  fi
else
  for name in relay dev; do
    pidfile="$STATE/$name.pid"
    [ -f "$pidfile" ] && kill -- -"$(cat "$pidfile")" 2>/dev/null
    rm -f "$pidfile" "$STATE/$name.log"
  done
  rm -f "$STATE/mode"
  if [ "$MODE" = "wsl" ]; then source "$SKILL_DIR/scripts/wsl.sh"; wsl_kill_browser; fi
fi
echo "cleaned up. evidence kept in $EVIDENCE"
