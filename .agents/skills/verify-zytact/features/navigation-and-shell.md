# Navigation and shell

The shared layout shell wraps every page with a sticky header, active route pill, email CTA, emoji cursor on desktop, paper grain overlay, and footer.

## Sub-features

- Sticky header with `arnab.` logo link (`/`), navigation links (`Home`, `Proof of Work`, `About`) where the active route carries `.is-active`, and `Say hi →` `mailto:` CTA.
- Footer showing the lowercase tagline and copyright notice.
- Responsive layout at mobile viewport (`390x844`) with single-column project grids and no horizontal page overflow.

## How to get to it (user POV)

- Visit any route (`/`, `/proof-of-work`, `/about`) on desktop or mobile viewport.
- Click between `Home`, `Proof of Work`, `About`, and the `arnab.` logo.

## Driving it with drive.mjs

```bash
D=".agents/skills/verify-zytact/scripts/drive.mjs"
node $D open /
node $D wait 'nav a.is-active :: Home'
node $D eval 'document.querySelector("nav a.is-active")?.textContent'
node $D click 'nav a :: Proof of Work'
node $D wait 'nav a.is-active :: Proof of Work' 15000
node $D eval 'document.querySelector("nav a.is-active")?.textContent'
node $D click 'a.direction-b-logo'
node $D wait 'nav a.is-active :: Home' 15000
node $D eval 'location.pathname'
ZYTACT_VIEWPORT=390x844 node $D open /proof-of-work
ZYTACT_VIEWPORT=390x844 node $D eval 'document.documentElement.scrollWidth <= window.innerWidth'
ZYTACT_VIEWPORT=390x844 node $D shot .verify/evidence/<run>/mobile-proof-of-work.png
```

Proof: `.is-active` tracks the active route across clicks, the logo returns to `/`, and mobile viewport has no horizontal overflow (`scrollWidth <= innerWidth`).

## Gotchas

- Remember to pass `ZYTACT_VIEWPORT=390x844` on every command during a mobile check because each `drive.mjs` call uses a fresh CDP session.
