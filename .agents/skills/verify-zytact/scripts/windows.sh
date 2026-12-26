EDGE_WIN='C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe'

win_profile_dir() {
  echo "$(cygpath -w "${LOCALAPPDATA:?LOCALAPPDATA is unset}")\\verify-zytact\\profile"
}

win_pid_alive() {
  [[ "${1:-}" =~ ^[0-9]+$ ]] || return 1
  MSYS_NO_PATHCONV=1 tasklist /FI "PID eq $1" /FO CSV /NH 2>/dev/null | grep -Fq "\"$1\""
}

win_start_dev() {
  ZYTACT_WIN_ROOT="$(cygpath -w "$ROOT")" \
  ZYTACT_WIN_LOG="$(cygpath -w "$STATE/dev.log")" \
  ZYTACT_WIN_ERR="$(cygpath -w "$STATE/dev.err.log")" \
  ZYTACT_WIN_PID="$(cygpath -w "$STATE/dev.pid")" \
  ZYTACT_WIN_START="$(cygpath -w "$STATE/dev.start")" \
  ZYTACT_WIN_PORT="$APP_PORT" \
  powershell.exe -NoProfile -NonInteractive -Command '
    $ErrorActionPreference = "Stop"
    $pnpm = (Get-Command pnpm.exe, pnpm.cmd, pnpm -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1).Source
    if (-not $pnpm) { throw "pnpm executable not found on PATH" }
    $p = Start-Process -FilePath $pnpm -ArgumentList "exec","next","dev","--hostname","127.0.0.1","--port",$env:ZYTACT_WIN_PORT -WorkingDirectory $env:ZYTACT_WIN_ROOT -RedirectStandardOutput $env:ZYTACT_WIN_LOG -RedirectStandardError $env:ZYTACT_WIN_ERR -WindowStyle Hidden -PassThru
    if (-not $p -or -not $p.Id) { throw "Failed to start Next.js dev server" }
    Set-Content -LiteralPath $env:ZYTACT_WIN_PID -Value $p.Id -NoNewline
    Set-Content -LiteralPath $env:ZYTACT_WIN_START -Value $p.StartTime.ToUniversalTime().Ticks -NoNewline
  ' </dev/null >/dev/null
}

win_start_browser() {
  local profile_dir_win
  profile_dir_win="$(win_profile_dir)"
  mkdir -p "$(cygpath -u "$profile_dir_win")"
  rm -f "$(cygpath -u "$profile_dir_win")/DevToolsActivePort"
  ZYTACT_WIN_EDGE="$EDGE_WIN" \
  ZYTACT_WIN_PROFILE="$profile_dir_win" \
  ZYTACT_WIN_CDP_PORT="$CDP_PORT" \
  ZYTACT_WIN_PID="$(cygpath -w "$STATE/browser.pid")" \
  powershell.exe -NoProfile -NonInteractive -Command '
    $ErrorActionPreference = "Stop"
    $edgeArgs = "--headless=new --remote-debugging-port=$($env:ZYTACT_WIN_CDP_PORT) --user-data-dir=`"$($env:ZYTACT_WIN_PROFILE)`" --window-size=1280,800 --no-first-run --no-default-browser-check about:blank"
    $p = Start-Process -FilePath $env:ZYTACT_WIN_EDGE -ArgumentList $edgeArgs -WindowStyle Hidden -PassThru
    if (-not $p -or -not $p.Id) { throw "Failed to start headless Edge" }
    Set-Content -LiteralPath $env:ZYTACT_WIN_PID -Value $p.Id -NoNewline
  ' </dev/null >/dev/null
}

win_pid_matches_start() {
  local pid="${1:-}" expected_ticks="${2:-}"
  [[ "$pid" =~ ^[0-9]+$ ]] && [[ "$expected_ticks" =~ ^[0-9]+$ ]] || return 1
  ZYTACT_WIN_CHECK_PID="$pid" ZYTACT_WIN_CHECK_TICKS="$expected_ticks" \
  powershell.exe -NoProfile -NonInteractive -Command '
    $p = Get-Process -Id ([int]$env:ZYTACT_WIN_CHECK_PID) -ErrorAction SilentlyContinue
    if (-not $p) { exit 2 }
    if ([string]$p.StartTime.ToUniversalTime().Ticks -eq $env:ZYTACT_WIN_CHECK_TICKS) { exit 0 }
    exit 1
  ' </dev/null >/dev/null 2>&1
}

win_kill_verified_tree() {
  local pid="${1:-}" expected_ticks="${2:-}" status=0
  [[ "$pid" =~ ^[0-9]+$ ]] || return 0
  if [[ "$expected_ticks" =~ ^[0-9]+$ ]]; then
    win_pid_matches_start "$pid" "$expected_ticks" || status=$?
    if [ "$status" -eq 2 ] || [ "$status" -eq 1 ]; then
      return 0
    fi
  else
    win_pid_alive "$pid" || return 0
  fi
  MSYS_NO_PATHCONV=1 taskkill /PID "$pid" /T /F >/dev/null 2>&1 || true
  if [[ "$expected_ticks" =~ ^[0-9]+$ ]]; then
    status=0
    win_pid_matches_start "$pid" "$expected_ticks" || status=$?
    [ "$status" -ne 0 ]
  else
    ! win_pid_alive "$pid"
  fi
}

win_kill_browser() {
  local profile_match="\\verify-zytact\\profile"
  if [ -n "${LOCALAPPDATA:-}" ]; then
    profile_match="$(win_profile_dir)"
  fi
  ZYTACT_WIN_PROFILE_MATCH="$profile_match" \
  powershell.exe -NoProfile -NonInteractive -Command '
    $profile = $env:ZYTACT_WIN_PROFILE_MATCH
    Get-CimInstance Win32_Process -Filter "Name=''msedge.exe''" |
      Where-Object {
        $_.CommandLine -and
        $_.CommandLine.IndexOf("--user-data-dir=", [System.StringComparison]::OrdinalIgnoreCase) -ge 0 -and
        $_.CommandLine.IndexOf($profile, [System.StringComparison]::OrdinalIgnoreCase) -ge 0
      } |
      ForEach-Object { Stop-Process -Id $_.ProcessId -Force -ErrorAction SilentlyContinue }
  ' </dev/null >/dev/null 2>&1 || true
}
