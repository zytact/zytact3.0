EDGE_WIN='C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe'
WIN_LOCALAPPDATA="$(cygpath -w "${LOCALAPPDATA:?LOCALAPPDATA is unset}")"
WIN_PROFILE_DIR="$WIN_LOCALAPPDATA\\verify-zytact\\profile"

win_pid_alive() {
  MSYS_NO_PATHCONV=1 tasklist /FI "PID eq $1" /FO CSV /NH 2>/dev/null | grep -Fq "\"$1\""
}

win_start_dev() {
  local root_win log_win err_win pid_win
  root_win="$(cygpath -w "$ROOT")"
  log_win="$(cygpath -w "$STATE/dev.log")"
  err_win="$(cygpath -w "$STATE/dev.err.log")"
  pid_win="$(cygpath -w "$STATE/dev.pid")"
  powershell.exe -NoProfile -NonInteractive -Command "
    \$pnpm = (Get-Command pnpm).Source
    \$p = Start-Process -FilePath \$pnpm -ArgumentList 'exec','next','dev','--hostname','127.0.0.1','--port','$APP_PORT' -WorkingDirectory '$root_win' -RedirectStandardOutput '$log_win' -RedirectStandardError '$err_win' -WindowStyle Hidden -PassThru
    Set-Content -Path '$pid_win' -Value \$p.Id -NoNewline
  " </dev/null >/dev/null 2>&1
}

win_start_browser() {
  local pid_win
  mkdir -p "$(cygpath -u "$WIN_PROFILE_DIR")"
  rm -f "$(cygpath -u "$WIN_PROFILE_DIR")/DevToolsActivePort"
  pid_win="$(cygpath -w "$STATE/browser.pid")"
  powershell.exe -NoProfile -NonInteractive -Command "
    \$args = '--headless=new --remote-debugging-port=$CDP_PORT --user-data-dir=\"$WIN_PROFILE_DIR\" --window-size=1280,800 --no-first-run --no-default-browser-check about:blank'
    \$p = Start-Process -FilePath '$EDGE_WIN' -ArgumentList \$args -WindowStyle Hidden -PassThru
    Set-Content -Path '$pid_win' -Value \$p.Id -NoNewline
  " </dev/null >/dev/null 2>&1
}

win_kill_tree() {
  MSYS_NO_PATHCONV=1 taskkill /PID "$1" /T /F >/dev/null 2>&1 || true
}

win_kill_browser() {
  powershell.exe -NoProfile -NonInteractive -Command \
    "Get-CimInstance Win32_Process -Filter \"Name='msedge.exe'\" | Where-Object { \$_.CommandLine -like '*verify-zytact*' } | ForEach-Object { Stop-Process -Id \$_.ProcessId -Force -ErrorAction SilentlyContinue }" </dev/null >/dev/null 2>&1 || true
}
