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

win_check_pid_identity() {
  local pid="${1:-}" expected_ticks="${2:-}"
  [[ "$pid" =~ ^[0-9]+$ ]] && [[ "$expected_ticks" =~ ^[0-9]+$ ]] || { echo "INVALID"; return 1; }
  ZYTACT_WIN_CHECK_PID="$pid" ZYTACT_WIN_CHECK_TICKS="$expected_ticks" \
  powershell.exe -NoProfile -NonInteractive -Command '
    $ErrorActionPreference = "Stop"
    $p = Get-Process -Id ([int]$env:ZYTACT_WIN_CHECK_PID) -ErrorAction SilentlyContinue
    if (-not $p) { Write-Output "GONE"; exit 0 }
    if ([string]$p.StartTime.ToUniversalTime().Ticks -eq $env:ZYTACT_WIN_CHECK_TICKS) {
      Write-Output "MATCH"
    } else {
      Write-Output "MISMATCH"
    }
  ' </dev/null 2>/dev/null | tr -d '\r\n'
}

win_kill_verified_tree() {
  local pid="${1:-}" expected_ticks="${2:-}" state
  [[ "$pid" =~ ^[0-9]+$ ]] && [[ "$expected_ticks" =~ ^[0-9]+$ ]] || return 1
  state="$(win_check_pid_identity "$pid" "$expected_ticks")" || return 1
  case "$state" in
    GONE|MISMATCH) return 0 ;;
    MATCH) ;;
    *) return 1 ;;
  esac
  MSYS_NO_PATHCONV=1 taskkill /PID "$pid" /T /F >/dev/null 2>&1 || true
  state="$(win_check_pid_identity "$pid" "$expected_ticks")" || return 1
  [ "$state" = "GONE" ] || [ "$state" = "MISMATCH" ]
}

win_kill_browser() {
  local profile_dir_win=""
  if [ -n "${LOCALAPPDATA:-}" ]; then
    profile_dir_win="$(win_profile_dir)"
  fi
  ZYTACT_WIN_PROFILE="$profile_dir_win" \
  powershell.exe -NoProfile -NonInteractive -Command '
    $ErrorActionPreference = "Stop"
    $q = [char]39
    $filter = "Name=" + $q + "msedge.exe" + $q
    $profile = $env:ZYTACT_WIN_PROFILE
    if ($profile) {
      $escaped = [regex]::Escape($profile)
      $pattern = "(?:^|\s)--user-data-dir=(?:`"" + $escaped + "`"|" + $escaped + ")(?=\s|$)"
    } else {
      $pattern = "(?:^|\s)--user-data-dir=(?:`"[^`"]*\\verify-zytact\\profile`"|\S*\\verify-zytact\\profile)(?=\s|$)"
    }
    $findMatching = {
      Get-CimInstance Win32_Process -Filter $filter | Where-Object {
        $_.CommandLine -and ([regex]::IsMatch($_.CommandLine, $pattern, [System.Text.RegularExpressions.RegexOptions]::IgnoreCase))
      }
    }
    & $findMatching | ForEach-Object { Stop-Process -Id $_.ProcessId -Force -ErrorAction SilentlyContinue }
    for ($i = 0; $i -lt 15; $i++) {
      if (-not (& $findMatching)) { exit 0 }
      Start-Sleep -Milliseconds 200
    }
    exit 1
  ' </dev/null >/dev/null 2>&1
}
