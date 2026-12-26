---
name: verify-zytact
description: Drive the zytact.com Next.js portfolio web app (/, /proof-of-work, /about, and static endpoints like /llms.txt) in a headless browser and capture proof. Use to verify any user-visible change to the portfolio, reproduce a UI bug, or gather before/after evidence for a PR.
---

# Verify zytact

zytact3.0 is a Next.js 16 App Router portfolio site. The surfaces are the browser UI (`/`, `/proof-of-work`, `/about`) and static/metadata endpoints (`/llms.txt`, `/resume.pdf`, `/sitemap.xml`, `/robots.txt`). There is no auth and no database. The GitHub contribution graph on `/` reads `GITHUB_TOKEN` when present and renders a fallback card when absent. Everything below runs from the repo root.

## Launch

```bash
.agents/skills/verify-zytact/scripts/launch.sh
```

It starts `next dev` on `127.0.0.1:3199` and a headless Edge instance with its own profile (directly on `127.0.0.1:9349` on Windows, or relayed over `cdp-relay.mjs` to `127.0.0.1:9349` on WSL). Ready when it prints `ready app=http://localhost:3199/ cdp=127.0.0.1:9349`. Override the ports with `ZYTACT_APP_PORT` and `ZYTACT_CDP_PORT` if either default port is busy, and pass the same values to every later command. Only one verification instance runs at a time because `.verify/` state, the Windows browser profile, and cleanup ownership are shared; run `cleanup.sh` before starting another run.

## Doctor

```bash
.agents/skills/verify-zytact/scripts/doctor.sh
```

Read-only. Every line must say `ok`: the dev server pid is alive, the port serves the portfolio page, the relay pid (WSL) or browser pid (Windows) is alive, the browser answers over CDP, and it has a page target. Run it first whenever a drive command fails.

## Drive

`scripts/drive.mjs` sends raw CDP commands. Each call is one action, and clicks go through real mouse events.

```bash
D=".agents/skills/verify-zytact/scripts/drive.mjs"
node $D open /                                    # navigate, wait for load, print the URL
node $D wait '.direction-b-project-card'          # wait for a visible match
node $D click 'nav a :: Proof of Work'            # " :: text" keeps matches with a line equal to it
node $D scroll '.direction-b-pr-grid'             # scroll the first matching element into view
node $D text 'main, .direction-b'                 # print innerText
node $D count '.direction-b-project-card'         # print the number of visible matches
node $D eval 'location.pathname'                  # print a JSON value
node $D shot .verify/evidence/<run>/name.png      # viewport screenshot
node $D shot-full .verify/evidence/<run>/full.png # full-page screenshot
```

For a phone-width check, set `ZYTACT_VIEWPORT=390x844` on every command of that run. Each command applies it again because the override ends when the command's CDP session closes.

Selectors come from the feature files in `features/`. Prefer semantic elements, `aria-label`, `href`, and visible text over fragile layout assumptions.

## Evidence

Save screenshots and command output under `.verify/evidence/<run-name>/`. Git ignores the folder, and cleanup never touches it. A proof must:

- drive the real user path with navigation and clicks in the page, never by mutating DOM or React state directly.
- capture the action and the resulting state, such as screenshots plus `text`, `count`, or `eval` output confirming rendered titles, hrefs, tags, and years.
- verify static endpoints like `/llms.txt` via real HTTP requests (`curl`) against the running server alongside rendered browser pages.

## Cleanup

```bash
.agents/skills/verify-zytact/scripts/cleanup.sh
```

It verifies that the session was launched by the same route (`mode`), closes the browser over CDP, stops the dev server (verifying process creation time on Windows before terminating its tree, or signaling the relay and dev process groups on WSL), and stops any leftover `msedge.exe` using the `verify-zytact` profile. It removes the pid and log files (`mode`, `dev.pid`, `dev.start`, `relay.pid`/`browser.pid`, `dev.log`, `dev.err.log`, `relay.log`) only after confirming termination and keeps `.verify/evidence/` and the browser profile.

## Machines

Proven on WSL (Ubuntu) and native Windows (Git Bash). On WSL the scripts drive Windows headless Edge through `cdp-relay.mjs` using a profile under `%LOCALAPPDATA%\verify-zytact\profile`; read [wsl.md](wsl.md) when a WSL launch or cleanup fails. On native Windows, run the `.sh` scripts with Git Bash (`scripts/windows.sh` launches `next dev` and headless Edge directly on `127.0.0.1` without the relay) and export `MSYS_NO_PATHCONV=1` when passing leading-slash paths like `/` or `/proof-of-work` to `node drive.mjs open` from Git Bash. On plain Linux `launch.sh` exits with a message because that route is not proven yet. Run `/maintain-verification-skill` there to add it.

## Features

[features/README.md](features/README.md) lists every user-facing feature and how to prove it.
