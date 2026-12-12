# zytact on WSL

- Edge lives at `C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe`.
- The profile is `%LOCALAPPDATA%\verify-zytact\profile`. A profile under `\\wsl.localhost` fails to lock its files.
- `launch.sh` starts Edge through `powershell.exe Start-Process`. Starting `msedge.exe` directly from bash over WSL interop hangs the calling shell even when backgrounded.
- Edge picks a free port with `--remote-debugging-port=0` and writes it on the first line of `DevToolsActivePort` in the profile. `launch.sh` reads it there and starts `cdp-relay.mjs`, because WSL in NAT mode cannot reach Windows `127.0.0.1`.
- Edge on Windows reaches the WSL Next.js dev server at `http://localhost:3199`.
- Each relay connection starts one `powershell.exe`, so every drive command takes about a second.
- If cleanup leaves Edge running, `wsl_kill_browser` only stops `msedge.exe` processes whose command line contains `verify-zytact`. Never kill other `msedge.exe` processes.
