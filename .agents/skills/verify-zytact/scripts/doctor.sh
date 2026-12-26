#!/usr/bin/env bash
set -uo pipefail
source "$(dirname "$0")/env.sh"

MODE="$(verify_mode)"
if [ -f "$STATE/mode" ] && [ "$(cat "$STATE/mode")" != "$MODE" ]; then
  echo "FAIL session mode mismatch (launched under '$(cat "$STATE/mode")', current shell is '$MODE')"
  exit 1
fi

if [ "$MODE" = "windows" ]; then
  source "$SKILL_DIR/scripts/windows.sh"
  pid_check() { [ -f "$1" ] && win_pid_alive "$(cat "$1")"; }
  companion_label="browser pid alive"
  companion_pid="$STATE/browser.pid"
else
  pid_check() { [ -f "$1" ] && kill -0 "$(cat "$1")"; }
  companion_label="relay pid alive"
  companion_pid="$STATE/relay.pid"
fi

fail=0
check() { if eval "$2" >/dev/null 2>&1; then echo "ok   $1"; else echo "FAIL $1"; fail=1; fi; }
check "dev server pid alive" 'pid_check "$STATE/dev.pid"'
check "app answers with portfolio page" 'curl -fsS --max-time 5 "http://127.0.0.1:$APP_PORT/" | grep -F "Arnab Chakraborty"'
check "$companion_label" 'pid_check "$companion_pid"'
check "browser answers over CDP" 'curl -fsS --max-time 5 "http://127.0.0.1:$CDP_PORT/json/version" | grep -F Browser'
check "browser has a page target" 'curl -fsS --max-time 5 "http://127.0.0.1:$CDP_PORT/json/list" | grep -F "\"type\": \"page\""'
exit $fail
