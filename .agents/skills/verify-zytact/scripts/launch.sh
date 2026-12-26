#!/usr/bin/env bash
set -Eeuo pipefail
source "$(dirname "$0")/env.sh"

MODE="$(verify_mode)"
case "$MODE" in
  wsl) source "$SKILL_DIR/scripts/wsl.sh" ;;
  windows) source "$SKILL_DIR/scripts/windows.sh" ;;
  *)
    echo "launch.sh is only proven on WSL and Windows (Git Bash). Run /maintain-verification-skill on this machine to add its route." >&2
    exit 1
    ;;
esac

[[ "$APP_PORT" =~ ^[0-9]+$ ]] || { echo "ZYTACT_APP_PORT must be numeric: $APP_PORT" >&2; exit 1; }
[[ "$CDP_PORT" =~ ^[0-9]+$ ]] || { echo "ZYTACT_CDP_PORT must be numeric: $CDP_PORT" >&2; exit 1; }

mkdir -p "$EVIDENCE"
[ ! -f "$STATE/dev.pid" ] || { echo "An instance is already running. Run cleanup.sh first." >&2; exit 1; }
if curl -s --max-time 2 "http://127.0.0.1:$APP_PORT/" >/dev/null; then echo "Port $APP_PORT is taken by something else. Set ZYTACT_APP_PORT." >&2; exit 1; fi
if curl -s --max-time 2 "http://127.0.0.1:$CDP_PORT/json/version" >/dev/null; then echo "Port $CDP_PORT is taken by something else. Set ZYTACT_CDP_PORT." >&2; exit 1; fi

pid_alive() {
  if [ "$MODE" = "windows" ]; then
    win_pid_alive "$1"
  else
    kill -0 "$1" 2>/dev/null
  fi
}

wait_for_url() {
  local url="$1" tries="$2" pid="$3" msg="$4"
  for _ in $(seq 1 "$tries"); do
    pid_alive "$pid" || { echo "$msg" >&2; return 1; }
    curl -s --max-time 5 "$url" >/dev/null && return 0
    sleep 0.5
  done
  echo "$msg" >&2
  return 1
}

cleanup_on_launch_error() {
  local code=$?
  trap - ERR
  "$SKILL_DIR/scripts/cleanup.sh" >/dev/null 2>&1 || true
  exit "$code"
}

cd "$ROOT"
echo "$MODE" >"$STATE/mode"
if [ "$MODE" = "wsl" ]; then
  setsid pnpm exec next dev --hostname 127.0.0.1 --port "$APP_PORT" >"$STATE/dev.log" 2>&1 &
  DEV_PID=$!
  echo "$DEV_PID" >"$STATE/dev.pid"
  wait_for_url "http://127.0.0.1:$APP_PORT/" 120 "$DEV_PID" "Dev server did not answer. See $STATE/dev.log"

  WIN_PORT="$(wsl_start_browser)"
  setsid node "$SKILL_DIR/scripts/cdp-relay.mjs" "$WIN_PORT" "$CDP_PORT" >"$STATE/relay.log" 2>&1 &
  RELAY_PID=$!
  echo "$RELAY_PID" >"$STATE/relay.pid"
  wait_for_url "http://127.0.0.1:$CDP_PORT/json/version" 30 "$RELAY_PID" "CDP relay did not answer. See $STATE/relay.log"
else
  trap cleanup_on_launch_error ERR
  win_start_dev
  DEV_PID="$(cat "$STATE/dev.pid")"
  wait_for_url "http://127.0.0.1:$APP_PORT/" 120 "$DEV_PID" "Dev server did not answer. See $STATE/dev.log and $STATE/dev.err.log"

  win_start_browser
  BROWSER_PID="$(cat "$STATE/browser.pid")"
  wait_for_url "http://127.0.0.1:$CDP_PORT/json/version" 60 "$BROWSER_PID" "Headless Edge did not answer over CDP on port $CDP_PORT"
  trap - ERR
fi

echo "ready app=$APP_URL cdp=127.0.0.1:$CDP_PORT"
