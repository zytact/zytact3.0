# Home

The landing page at `/` introduces Arnab, shows his GitHub activity, toolbox tech stack, featured Proof of Work project cards, and merged open source pull requests.

## Sub-features

- Hero section with location status, years shipping card, longest streak card, optional current experience card (shown only when an experience period contains `Present`), `See my work →` and `Résumé` buttons, and social links strip.
- GitHub contribution graph when `GITHUB_TOKEN` is set, or the fallback card `"Unable to load contribution data."` when unset.
- Toolbox section grouping tech stack items under Frontend, Backend, Database, AI / LLMs, Tools, and DevOps.
- Featured Proof of Work grid showing only projects where `featured: true`, linking each card to `project.link || project.github` (or rendering an `<article>` with a lock icon when neither is set).
- Open source PR grid showing every entry in `openSourcePRs` with status, formatted date, title, repo name, description, PR number, and link to the PR URL.

## How to get to it (user POV)

- Open `/` directly.
- Click the `arnab.` logo link in the top-left of the header from another page.
- Click `Home` in the sticky navigation bar.

## Driving it with drive.mjs

```bash
D=".agents/skills/verify-zytact/scripts/drive.mjs"
node $D open /
node $D wait '.direction-b-project-card'
node $D count '.direction-b-project-card'
node $D eval '[...document.querySelectorAll(".direction-b-project-card")].map(c => ({ title: c.querySelector("h3")?.textContent, href: c.getAttribute("href"), tags: [...c.querySelectorAll(".direction-b-tags span")].map(s => s.textContent) }))'
node $D eval '[...document.querySelectorAll(".direction-b-pr-card")].map(c => ({ title: c.querySelector("h3")?.textContent, repo: c.querySelector("p")?.textContent, href: c.getAttribute("href"), footer: c.querySelector("footer")?.textContent }))'
node $D scroll '.direction-b-project-grid'
node $D shot .verify/evidence/<run>/home-projects.png
node $D scroll '.direction-b-pr-grid'
node $D shot .verify/evidence/<run>/home-prs.png
```

Proof: every featured project renders with its expected title, shipped year, href, description, and up to 7 tags (first card) or 5 tags (remaining cards), and every open source PR card renders with its expected PR URL, repo, date, and title.

## Gotchas

- Without `GITHUB_TOKEN` in the environment, the contribution graph shows the fallback card and the longest streak card displays `—`. That is expected in local dev without a token.
- First load in `next dev` compiles the route on demand, so allow a few seconds for `open /` to finish.
