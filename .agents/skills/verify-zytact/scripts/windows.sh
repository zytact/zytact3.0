EDGE_WIN='C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe'

win_pid_alive() {
  [[ "$1" =~ ^[0-9]+$ ]] || return 1
  MSYS_NO_PATHCONV=1 tasklist /FI "PID eq $1" /FO CSV /NH 2>/dev/null | grep -Fq "\"$1\""
}

win_start_dev() {
  ZYTACT_WIN_ROOT="$(cygpath -w "$ROOT")" \
  ZYTACT_WIN_LOG="$(cygpath -w "$STATE/dev.log")" \
  ZYTACT_WIN_ERR="$(cygpath -w "$STATE/dev.err.log")" \
  ZYTACT_WIN_PID="$(cygpath -w "$STATE/dev.pid")" \
  ZYTACT_WIN_PORT="$APP_PORT" \
  powershell.exe -NoProfile -NonInteractive -Command '
    $ErrorActionPreference = "Stop"
    $pnpm = (Get-Command pnpm.exe, pnpm.cmd, pnpm -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1).Source
    if (-not $pnpm) { throw "pnpm executable not found on PATH" }
    $p = Start-Process -FilePath $pnpm -ArgumentList "exec","next","dev","--hostname","127.0.0.1","--port",$env:ZYTACT_WIN_PORT -WorkingDirectory $env:ZYTACT_WIN_ROOT -RedirectStandardOutput $env:ZYTACT_WIN_LOG -RedirectStandardError $env:ZYTACT_WIN_ERR -WindowStyle Hidden -PassThru
    if (-not $p -or -not $p.Id) { throw "Failed to start Next.js dev server" }
    Set-Content -Path $env:ZYTACT_WIN_PID -Value $p.Id -NoNewline
  ' </dev/null >/dev/null
}

win_start_browser() {
  local profile_dir_win
  profile_dir_win="$(cygpath -w "${LOCALAPPDATA:?LOCALAPPDATA is unset}")\\verify-zytact\\profile"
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
    Set-Content -Path $env:ZYTACT_WIN_PID -Value $p.Id -NoNewline
  ' </dev/null >/dev/null
}

win_kill_tree() {
  [[ "$1" =~ ^[0-9]+$ ]] || return 0
  MSYS_NO_PATHCONV=1 taskkill /PID "$1" /T /F >/dev/null 2>&1 || true
}

win_kill_browser() {
  powershell.exe -NoProfile -NonInteractive -Command \
    "Get-CimInstance Win32_Process -Filter \"Name='msedge.exe'\" | Where-Object { \$_.CommandLine -like '*verify-zytact*' } | ForEach-Object { Stop-Process -Id \$_.ProcessId -Force -ErrorAction SilentlyContinue }" </dev/null >/dev/null 2>&1 || true
}
