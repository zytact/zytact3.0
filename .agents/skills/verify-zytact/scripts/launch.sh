#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/env.sh"

MODE=""
if [ -n "${WSL_DISTRO_NAME:-}" ]; then
  MODE="wsl"
  source "$SKILL_DIR/scripts/wsl.sh"
elif is_windows; then
  MODE="windows"
  source "$SKILL_DIR/scripts/windows.sh"
else
  echo "launch.sh is only proven on WSL and Windows (Git Bash). Run /maintain-verification-skill on this machine to add its route." >&2
  exit 1
fi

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

cd "$ROOT"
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
  win_start_dev
  DEV_PID="$(cat "$STATE/dev.pid")"
  wait_for_url "http://127.0.0.1:$APP_PORT/" 120 "$DEV_PID" "Dev server did not answer. See $STATE/dev.log and $STATE/dev.err.log"

  win_start_browser
  BROWSER_PID="$(cat "$STATE/browser.pid")"
  wait_for_url "http://127.0.0.1:$CDP_PORT/json/version" 60 "$BROWSER_PID" "Headless Edge did not answer over CDP on port $CDP_PORT"
fi

echo "ready app=$APP_URL cdp=127.0.0.1:$CDP_PORT"
