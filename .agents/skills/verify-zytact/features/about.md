# About

The `/about` page shows Arnab's background story, sidebar metadata cards, experience timeline, skills cloud, and contact/resume actions.

## Sub-features

- Hero with `"About me."` heading, yellow greeting sticker, `Get in touch →` (`mailto:`) button, and `Download résumé` (`/resume.pdf`) button.
- Sidebar cards for location (`Guwahati, India`), optional current role card (only when an experience period includes `Present`), and social links.
- Experience timeline rendering every entry in `experiences` with title, period, company/location, description, and optional technology tags.
- Skills & tools cloud rendering every entry in `techStack`.

## How to get to it (user POV)

- Open `/about` directly.
- Click `About` in the header navigation bar.

## Driving it with drive.mjs

```bash
D=".agents/skills/verify-zytact/scripts/drive.mjs"
node $D open /
node $D click 'nav a :: About'
node $D wait '.direction-b-timeline article'
node $D eval 'location.pathname'
node $D eval '[...document.querySelectorAll(".direction-b-timeline article")].map(a => ({ title: a.querySelector("h4")?.textContent, period: a.querySelector("time")?.textContent, company: a.querySelector(".company")?.textContent }))'
node $D shot-full .verify/evidence/<run>/about-full.png
```

Proof: URL becomes `/about`, all entries in `experiences` appear in order with matching period and company text, and the skills cloud and sidebar render cleanly.

## Gotchas

- The `currently` sidebar card intentionally disappears when no experience entry has `Present` in its `period` string.
