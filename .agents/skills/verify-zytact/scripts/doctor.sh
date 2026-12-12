#!/usr/bin/env bash
set -uo pipefail
source "$(dirname "$0")/env.sh"
fail=0
check() { if eval "$2" >/dev/null 2>&1; then echo "ok   $1"; else echo "FAIL $1"; fail=1; fi; }
check "dev server pid alive" '[ -f "$STATE/dev.pid" ] && kill -0 "$(cat "$STATE/dev.pid")"'
check "app answers with portfolio page" 'curl -fsS --max-time 5 "http://127.0.0.1:$APP_PORT/" | grep -F "Arnab Chakraborty"'
check "relay pid alive" '[ -f "$STATE/relay.pid" ] && kill -0 "$(cat "$STATE/relay.pid")"'
check "browser answers over CDP" 'curl -fsS --max-time 5 "http://127.0.0.1:$CDP_PORT/json/version" | grep -F Browser'
check "browser has a page target" 'curl -fsS --max-time 5 "http://127.0.0.1:$CDP_PORT/json/list" | grep -F "\"type\": \"page\""'
exit $fail
