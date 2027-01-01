# T27 report: visitors get the new version at once after a release

Scope: `frontend/` and `landing/` (nginx configs, reload guard, unsaved-input tracking, locale strings), one e2e spec. No commit. Test stack `livingpath-test` (API `localhost:18089`). The live `darb-*` containers and ports 8089, 8090, 8091, 15432 were not contacted; the browser scripts' port guard counted 0 attempts.

## What changed

| File | Change |
| --- | --- |
| `frontend/nginx.conf` | `Cache-Control: no-cache` on `/` (HTML and unhashed files). `/assets/` keeps `public, max-age=31536000, immutable` (200/304 only, no `always`). A missing asset goes through `error_page 404 = @asset_missing`, answering 404 with `no-store` and a plain-text body, never the SPA page. Security headers repeated in every location that sets its own `add_header`. `/api/` unchanged. |
| `landing/nginx.conf` | `no-cache` on `/`, on the legal pages and on one location for `robots.txt`, `llms.txt`, `sitemap.xml`. `/assets/` as in the frontend (immutable on 200; 404 through `@asset_missing` with `no-store`). Full security-header set repeated in each location that adds headers. `/api/`, `/downloads/` and the 302 redirect unchanged. |
| `frontend/src/lib/preload-recovery.ts` (new) | `vite:preloadError` listener. `reloadForNewRelease()`: one reload per 30 s (time mark in `sessionStorage`); no reload when offline, when storage is blocked, or when unsaved input exists (then a notice with a Reload button, en/ar/de). Imported first in `main.tsx`, so the listener exists before the language file loads. |
| `frontend/src/lib/unsaved-changes.ts` (new) | Registry for unsaved marks (`setUnsavedCount`) and a tracker for typed or changed form fields (`input`/`change` in capture phase). A field counts as unsaved while it is connected to the page. |
| `frontend/src/i18n/index.ts` | The language-bundle download failure used to call `window.location.reload()` with no guard. That created a reload loop when a bundle stayed missing (see Findings). It now calls `reloadForNewRelease()`. |
| `frontend/src/pages/app/attendance/circle-attendance-page.tsx` | Reports `unsaved.length` (unsaved roster marks) to the registry, via an effect placed before any early return. |
| `frontend/src/i18n/locales/{en,ar,de}.json` | `common.preloadRecovery.{message,reload}`. |
| `frontend/src/main.tsx` | First import: `./lib/preload-recovery.ts`. |
| `landing/src/lib/preload-recovery.ts`, `landing/src/lib/unsaved-changes.ts` (new) | Same logic as the frontend, with landing i18n. |
| `landing/src/i18n/locales/{en,ar,de}.json` | top-level `preloadRecovery` strings. |
| `landing/src/main.tsx` | First import: `@/lib/preload-recovery.ts`. |
| `e2e/tests/preload-recovery.spec.ts` (new) | 3 tests: one missing chunk reloads once and the app works; a chunk that stays missing reloads once and does not loop; typed input with a preload error shows the notice, no reload, input kept. |

## Findings during the work

1. **Reload loop in the existing code.** `frontend/src/i18n/index.ts` reloaded the page unconditionally when a language bundle failed to download. With a permanently missing chunk, the first measurement showed **161 document loads and 2,576 chunk requests**. Fixed by routing that path through the same guard: now **2 document loads, 32 chunk requests**.
2. **Landing locale chunk.** The prerendered HTML `modulepreload`s `en-*.js`. Blocking only that hint does not fail the import, so no `vite:preloadError` fires and no reload is needed. The import itself fails when the chunk is really gone; that is the case tested.
3. **Unsaved input in the app.** The app had no global guard (no `beforeunload`, no router blocker). The only explicit unsaved state is the attendance roster. Covered by the registry, plus the field tracker for typed and changed fields in any form (react-hook-form fields included, since they fire `input`/`change`).

## Decisions and deviations (please review)

- **API URL for the browser checks.** The card requires `VITE_API_URL=http://localhost:18089` for every web build. I built that image (`t27-frontend`) and checked it: `grep -rl "localhost:8089"` found nothing. But the page cannot use it: T26's policy `connect-src 'self'` blocks the cross-origin call. Console output: `Connecting to 'http://localhost:18089/api/v1/auth/login' violates ... connect-src 'self'`. Browser logins and the e2e suite therefore ran on a same-origin build (`t27-frontend-same`, no build argument, as T26 did). It calls `/api/...`, which nginx proxies to the test backend on the compose network. Its `grep` for `localhost:8089` also found nothing. Nothing in the config was changed for this.
- **Unsaved-input tracker is conservative.** Typed or changed fields stay "unsaved" until they leave the page. Submitting does not clear them, because validation can fail. So a form that was saved but is still on screen, and the landing's hero radio and range controls, also block the automatic reload and show the notice instead. Nothing is lost, but the user may see the notice more often than needed.
- **Reload guard window** is 30 s. After a first reload, a second failure within that window is left to the app's own error handling.
- **Permanent failure shows raw keys.** In the permanent case the blocked chunk is the language bundle, so the app's route-error page shows `routeError.title` etc. That is the app's existing "keys beat a blank page" fallback.
- **Landing reload shows a harmless page error.** With `preventDefault` the import resolves `undefined`, and logs `Cannot read properties of undefined (reading 'default')` just before the reload.
- **Missing-asset Content-Type** is `application/javascript` for the `.js` request (nginx takes it from the extension). The body is `Not found`, and `nosniff` is set. Not HTML.
- **Graph update skipped.** `graphify query` was run once. It returned unrelated results from another project, and the common rules say the graph has no data for this worktree, so `graphify update` was not run.
- **Not re-measured:** the "old version" behaviour in the card's finding (HTML without `Cache-Control`). The change was verified against the new headers only.

## Results

### Static checks
| Check | Result |
| --- | --- |
| `frontend`: `tsc -b` | exit 0 |
| `frontend`: `npm run lint` | exit 0; 0 errors, 7 warnings, all in files not touched here |
| `landing`: `tsc -b` | exit 0 |
| `landing`: `npm run lint` | exit 0, no output |
| `landing`: `npm run sync:check` | exit 0, "src/vendor matches the app (94 files)" |
| `e2e`: `tsc --noEmit` | exit 0 |

### Builds and isolation
- `docker build --network host` for `t27-frontend` (`VITE_API_URL=http://localhost:18089`), `t27-frontend-same` (same-origin, see above) and `t27-landing` (`VITE_WEB_APP_URL=http://localhost:4177`, so the landing redirect stays local): all exit 0.
- `grep -rl "localhost:8089"` over `/usr/share/nginx/html`: no match in any of the three images.
- `nginx -t` in both containers: successful.
- Containers on 127.0.0.1 only: `t27-frontend-same` on 4177, `t27-landing` on 4176; both attached to the `livingpath-test_default` network, so `backend` resolves to the test backend.
- `docker compose -p livingpath-test ... start postgres backend`: health `{"status":"UP"}` on 18089.

### curl headers (after the final build)
| Path | Status | Cache-Control | Notes |
| --- | --- | --- | --- |
| frontend `/`, `/en/login`, `/ar/attendance` | 200 | `no-cache` | CSP present |
| frontend `/assets/<hashed>.js` | 200 | `public, max-age=31536000, immutable` | |
| frontend `/assets/t27-missing-0001.js` | 404 | `no-store` | body `Not found`, not HTML |
| frontend `/favicon.svg` | 200 | `no-cache` | |
| landing `/`, `/en`, `/ar`, `/de`, `/en/impressum`, `/en/privacy/` | 200 | `no-cache` | |
| landing `/robots.txt`, `/llms.txt`, `/sitemap.xml`, `/og-cover.png`, `/favicon.svg` | 200 | `no-cache` | |
| landing `/assets/<hashed>.js` | 200 | immutable 1 year | |
| landing `/assets/t27-missing-0001.js` | 404 | `no-store` | body `Not found` |

Security headers: frontend responses carry 3 (`nosniff`, `Referrer-Policy`, CSP), as before. Landing responses carry 6 (plus `X-Frame-Options`, COOP, `Permissions-Policy`). Checked on the HTML, an app route, hashed assets, unhashed files and both 404s.

Conditional requests: `If-None-Match` and `If-Modified-Since` return **304** on `/`, `/en/login`, the hashed frontend asset and `favicon.svg` (frontend), and on `/`, `/en/impressum`, `robots.txt`, `og-cover.png` and the hashed landing asset (landing).

### Browser checks (Playwright, Chromium; 0 live-port attempts in every script)
| Scenario | Result |
| --- | --- |
| Normal visit after release, same profile, no hard reload (`sed` swaps a marker in the served HTML) | Visit 1 marker `A`; after the swap, visit 2 marker `B`; the document came back as a fresh 200; 0 page errors |
| One missing lazy chunk (web app) | 1 chunk failure; **2 document loads** (one reload); login form visible |
| Chunk permanently missing (web app) | **2 document loads, 32 chunk requests** after 8 s (no loop); route-error page (`routeError.*` keys, see above) |
| Offline, preload error | 1 document load; reload mark not set |
| Typed input, preload error (web app) | notice shown; 1 document load; input value kept |
| Attendance roster: one student marked (not saved) | Save goes from disabled to enabled; not-marked count 8→7 |
| Same roster, preload error | notice shown; 2 document loads before and after (no reload); Save still enabled, the mark is kept |
| Landing: one-time failure (hint + import) of `en-*.js` | **2 document loads** (one reload); h1 renders |
| Landing: permanent failure of the locale chunk | **2 document loads**, 2 locale requests (no loop); repeated twice with the same result |
| Landing: a radio (hero) choice, preload error | notice shown; 1 document load; choice kept |

### e2e suite (`BASE_URL=http://localhost:4177 API_URL=http://localhost:18089`, 1 worker, `--reporter=list`)
- **62 passed, 0 failed, 0 skipped** (3.5 min). The 3 new tests in `tests/preload-recovery.spec.ts` passed.
- Log: `/tmp/t27-e2e.log`.

### Not done / limits
- No commit, no stash, no checkout, no reset.
- Cleanup done: `t27-*` containers and images removed; the `livingpath-test` backend and postgres were started for the checks and then stopped again (`compose stop`), back to the state the card described. The `darb-*` containers were not touched (4 before, 4 after).
- The live site was not contacted. All scripts ran with the live-port guard; the counter showed 0 attempts in every run.
