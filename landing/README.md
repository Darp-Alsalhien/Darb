# Darb landing

Marketing site for Darb (Quran learning circles). Separate from the authenticated SPA in `../frontend`.

## Stack

React 19 · TypeScript · Vite · Tailwind 4 · react-router · i18next (en / ar / de, RTL for Arabic)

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
