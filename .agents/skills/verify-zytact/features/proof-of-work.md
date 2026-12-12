# Proof of Work

The `/proof-of-work` page lists every shipped project in `projects` (featured and non-featured) and every open source pull request in `openSourcePRs`.

## Sub-features

- Page hero with heading `"Everything I've shipped."`
- Full project card grid rendering every project in `src/lib/data.ts` in order, with initial stamp, title, `shipped · <year>`, description, tags (up to 7 on `index % 5 === 0` wide cards, up to 5 on regular cards), and `↗` link or `🔒` article when no link/github exists.
- Open source PR card grid listing every merged PR with status badge, month/year date, PR title, repo slug, type, PR number, and clickable link to GitHub.

## How to get to it (user POV)

- Open `/proof-of-work` directly.
- Click `Proof of Work` in the header navigation bar.
- Click `See my work →` in the home page hero.

## Driving it with drive.mjs

```bash
D=".agents/skills/verify-zytact/scripts/drive.mjs"
node $D open /
node $D click 'a.direction-b-button.primary :: See my work →'
node $D wait '.direction-b-page-hero h1'
node $D eval 'location.pathname'
node $D count '.direction-b-project-card'
node $D eval '[...document.querySelectorAll(".direction-b-project-card")].map(c => ({ tag: c.tagName, title: c.querySelector("h3")?.textContent, year: c.querySelector(".direction-b-project-top p")?.textContent, href: c.getAttribute("href"), desc: c.querySelector(":scope > p")?.textContent, tags: [...c.querySelectorAll(".direction-b-tags span")].map(s => s.textContent) }))'
node $D eval '[...document.querySelectorAll(".direction-b-pr-card")].map(c => ({ title: c.querySelector("h3")?.textContent, repo: c.querySelector("p")?.textContent, date: c.querySelector("time")?.textContent, href: c.getAttribute("href"), footer: c.querySelector("footer")?.textContent }))'
node $D shot-full .verify/evidence/<run>/proof-of-work-full.png
```

Proof: navigating via the hero CTA and header nav both reach `/proof-of-work`; project count matches `projects.length`; every project card has the exact title, year, description, expected link (`link` taking priority over `github`), and tag list; every PR card links to its PR URL with matching title, repo, and date.

## Gotchas

- Card links use `project.link || project.github`. A project with a live site and a private repo must set `link` and omit `github` so the card links to the live site without advertising a broken/private GitHub URL.
- Only the first 5 tags (or 7 on every 5th card starting at index 0) render on each card; remaining tags stay in `data.ts` and `llms.txt`.
