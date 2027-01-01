# T26 report: Content Security Policy for the web app

Scope: `frontend/nginx.conf` only. No commit. Test stack `livingpath-test` (port 18089); live `darb-*` containers and ports 8089, 8090, 8091, 15432 were not contacted.

## What the policy allows (and why)
Checked in the source before writing the policy:
- API: `frontend/src/lib/api-client.ts` uses `VITE_API_URL ?? "http://localhost:8089"`. The image was built with no build arg, so the value is `""` and every call is same-origin `/api/...`. `grep -rl "localhost:8089"` over the built image returned no match.
- Fonts: self-hosted (`/fonts/NotoNaskhArabic-wght.ttf`), plus local system font fallbacks. No external font host.
- Images: `achievements-page.tsx` renders `<img src={achievement.badgeUrl}>` with an external URL, so `img-src` allows `https:`. Treasure thumbnails are `blob:` URLs (`treasury/scene/engine.ts`), so `blob:` is allowed. `data:` is also allowed.
- Scripts: only the bundled `/assets/*.js`. No inline scripts, `eval`, or workers found in the source.
- Styles: React inline `style` props need `'unsafe-inline'` for `style-src`, as the card specified.
- Not needed and not added: `media-src`, `worker-src`, `font-src data:`, `upgrade-insecure-requests`.

Policy (HTML and `/assets/`):
`default-src 'self'; script-src 'self'; style-src 'self' 'unsafe-inline'; img-src 'self' data: blob: https:; font-src 'self'; connect-src 'self'; object-src 'none'; base-uri 'self'; form-action 'self'; frame-ancestors 'none'`

Other headers: `X-Content-Type-Options: nosniff` and `Referrer-Policy: strict-origin-when-cross-origin` on the same locations. `/api/` has no added headers.

## Result lines
- `docker build --network host -t t26-frontend frontend`: exit 0 (no VITE_API_URL build arg).
- `grep -rl "localhost:8089"` on the image's `/usr/share/nginx/html`: no output (exit 1).
- `nginx -t`: "syntax is ok", "test is successful".
- Full e2e suite against `BASE_URL=http://localhost:4177`, `API_URL=http://localhost:18089`, `--output=/tmp/t26-results`: **59 passed, 0 failed, 0 skipped** (3.2 min). Log: `/tmp/t26-e2e.log`.
- Browser check, 60 s scripts (student account `student.rich`, the world chooser restored to VALLEY afterwards):
  - en, 1440x900: 5 of 5 worlds switched, one WebGL canvas present, badge dialog opens, 0 CSP messages, 0 page errors, 0 console errors.
  - ar, 390x844: same steps, 0 CSP messages, 0 page errors, 0 console errors, `dir=rtl`.
  - Treasure viewer (en 1440 and ar 390): 3 earned thumbnails render (`naturalWidth` 256 each), viewer opens with a WebGL canvas, 0 CSP messages, 0 page errors.
  - Language change via the in-app switcher, en to ar: URL `/ar/journey`, `dir=rtl`, `lang=ar`, heading "مساري", 0 CSP messages, 0 page errors.
- Counter-proof (`page.route` injects an inline gtag snippet and a `googletagmanager.com` script into the HTML, headers kept), on `/en/login` and `/ar/login`:
  - Headers kept on the injected answer: yes.
  - `window.gtag` defined: no. `dataLayer` length: 0. Inline snippet did not run.
  - `fetch` to `google-analytics.com`: blocked (TypeError).
  - Browser CSP messages: 8, including "Executing inline script violates ... script-src 'self'", "Loading the script 'https://www.googletagmanager.com/...' violates ... script-src 'self'", and "Connecting to 'https://www.google-analytics.com/...' violates ... connect-src 'self'".
  - Requests that reached the network route: 0, so abort count 0. The policy stops them before the request is sent.
- `curl -I`-style headers (GET with `-D`), port 4177:
  - `/`, `/ar/login`, `/en/login`: HTTP 200, `Content-Type: text/html`, `Content-Security-Policy` as above, `X-Content-Type-Options: nosniff`, `Referrer-Policy: strict-origin-when-cross-origin`.
  - `/assets/Combination-B9wQdZoh.js`: HTTP 200, `Cache-Control: public, max-age=31536000, immutable`, plus the three security headers and the CSP.
  - `/api/v1/health`: HTTP 200, body `{"status":"UP"}`. Headers are the backend's own (`X-Content-Type-Options`, `Cache-Control: no-cache...`); no CSP or Referrer-Policy added by nginx.

## Unproven points
- `img-src https:` allows any external https image. The policy therefore does not stop a tracking pixel (an `<img>` to a Google host) if some script could add one. Without a running script the pixel is not loaded, and the counter-proof covers script and connect paths only.
- Treasure check used client-side injection of earned badges (`page.route` on `/api/v1/journey/student/...`). The seed has no treasure badges, so the viewer was not reached by normal data. The backend data was not changed.
- Language switch was tested on one route (`/en/journey` to `/ar/journey`). Other routes were checked by URL only.
- The 3D path was checked for a canvas and for no console errors. Visual correctness was not compared to a baseline.
- Landing-page and live-site policy: not touched, not tested.
- The graphify query returned unrelated nodes (no data for this worktree). Files were read directly. No graphify update was run (card says to skip it).
- Security headers are only checked against the live test container. The edge (Cloudflare) may add its own headers; not checked.

## Cleanup
- `t26-web` container removed; `t26-frontend` image removed.
- `e2e/playwright-report/index.html` was regenerated by the e2e run; restored from HEAD.
- Only product change: `frontend/nginx.conf`. No git commit, stash, checkout, reset or clean.
