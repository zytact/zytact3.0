# Static and metadata endpoints

Non-HTML files and metadata routes served directly by Next.js: `/llms.txt`, `/resume.pdf`, `/sitemap.xml`, and `/robots.txt`.

## Sub-features

- `/llms.txt` serves the plain-text portfolio summary from `public/llms.txt` kept in sync with `src/lib/data.ts`.
- `/resume.pdf` serves the resume PDF from `public/resume.pdf`.
- `/sitemap.xml` and `/robots.txt` serve generated SEO metadata.

## How to get to it (user POV)

- Request `/llms.txt`, `/resume.pdf`, `/sitemap.xml`, or `/robots.txt` directly from the site origin.

## Driving it with curl

```bash
APP_PORT="${ZYTACT_APP_PORT:-3199}"
mkdir -p .verify/evidence/<run>
curl -fsS "http://127.0.0.1:$APP_PORT/llms.txt" > .verify/evidence/<run>/llms.txt
cat .verify/evidence/<run>/llms.txt
curl -fsSI "http://127.0.0.1:$APP_PORT/resume.pdf" | grep -iE 'HTTP/|content-type'
curl -fsS "http://127.0.0.1:$APP_PORT/sitemap.xml" | grep -E 'zytact\.com'
curl -fsS "http://127.0.0.1:$APP_PORT/robots.txt"
```

Compare the full saved `.verify/evidence/<run>/llms.txt` against `src/lib/data.ts` to confirm every project, open source PR, and work experience entry matches.

Proof: `/llms.txt` returns HTTP 200 with expected projects, PRs, and experience entries matching `src/lib/data.ts`; `/resume.pdf` returns HTTP 200 with `application/pdf`; `/sitemap.xml` and `/robots.txt` return HTTP 200 with valid content.

## Gotchas

- `public/llms.txt` is a static file, not generated from `src/lib/data.ts`. Any edit to projects, experience, or open source PRs in `src/lib/data.ts` must be reflected in `public/llms.txt` and verified via HTTP.
