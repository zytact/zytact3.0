#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/env.sh"
[ -n "${WSL_DISTRO_NAME:-}" ] || { echo "launch.sh is only proven on WSL. Run /maintain-verification-skill on this machine to add its route." >&2; exit 1; }
source "$SKILL_DIR/scripts/wsl.sh"
mkdir -p "$EVIDENCE"
[ ! -f "$STATE/dev.pid" ] || { echo "An instance is already running. Run cleanup.sh first." >&2; exit 1; }
if curl -s -o /dev/null "http://127.0.0.1:$APP_PORT/"; then echo "Port $APP_PORT is taken by something else. Set ZYTACT_APP_PORT." >&2; exit 1; fi

wait_for_url() {
  local url="$1" tries="$2" msg="$3"
  for _ in $(seq 1 "$tries"); do curl -s -o /dev/null "$url" && return 0; sleep 0.5; done
  echo "$msg" >&2
  return 1
}

cd "$ROOT"
setsid pnpm exec next dev --hostname 127.0.0.1 --port "$APP_PORT" >"$STATE/dev.log" 2>&1 &
echo $! >"$STATE/dev.pid"
wait_for_url "http://127.0.0.1:$APP_PORT/" 120 "Dev server did not answer. See $STATE/dev.log"

WIN_PORT="$(wsl_start_browser)"
setsid node "$SKILL_DIR/scripts/cdp-relay.mjs" "$WIN_PORT" "$CDP_PORT" >"$STATE/relay.log" 2>&1 &
echo $! >"$STATE/relay.pid"
wait_for_url "http://127.0.0.1:$CDP_PORT/json/version" 30 "CDP relay did not answer. See $STATE/relay.log"
echo "ready app=$APP_URL cdp=127.0.0.1:$CDP_PORT"
