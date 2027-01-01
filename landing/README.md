# Darb landing

Marketing site for Darb (Quran learning circles). Separate from the authenticated SPA in `../frontend`.

## Stack

React 19 · TypeScript · Vite · Tailwind 4 · three.js · i18next (en / ar / de, RTL for Arabic)

## Develop

```bash
cd landing
npm install
npm run dev   # http://localhost:3001
```

## Scripts

| Command | Purpose |
| --- | --- |
| `npm run dev` | Local Vite server |
| `npm run build` | Typecheck + production build |
| `npm run lint` | ESLint |
| `npm run preview` | Preview `dist/` |
| `npm run audit:prod` | Production dependency audit |

## Config

Copy `.env.example` → `.env` for local URL overrides. Public URLs only — no secrets.

## Architecture

- `src/sections/` — page sections (one concern each)
- `src/components/` — layout + UI primitives
- `src/i18n/locales/` — all marketing copy
- `src/config/site.ts` — URLs and feature flags

## Docker

```bash
docker build -t darb-landing ./landing
docker run --rm -p 3080:80 darb-landing
```

## Shared 3D code

`src/vendor/` is copied from `../frontend/src/components/{living-path,treasury}` because the
Docker image is built from this folder alone. Never edit it here.

```bash
npm run sync         # copy again after the app's worlds or treasures change
npm run sync:check   # fails when the copy is out of date
```

## Static locale pages

`npm run build` renders the page with `src/entry-server.tsx`, and `scripts/prerender.mjs`
writes `dist/en`, `dist/ar` and `dist/de`. The browser hydrates that HTML; the 3D path is
loaded only after the first paint and only while the hero is visible.
The example data on the page is made up and labelled "Example". `public/app/*.webp` are
crops of the app's student screen with a test student. `public/og-cover.png` (1200x630)
is a Playwright screenshot of the hero path with a title.

## Legal pages (imprint, privacy)

`src/config/legal.ts` holds the operator's name, address and contact e-mail, and the
`privacyReviewed` flag. While these are empty, the pages are not built, not linked in the
footer and not in the sitemap. Fill them in, set `privacyReviewed = true` only after a lawyer
has reviewed the privacy text, then run `npm run build`. Routes: `/<locale>/impressum`,
`/<locale>/privacy`; nginx serves them before the web-app redirect rule.
