# T20 report: no Google fonts in the web app, two landing texts corrected

**Status:** Part 1 (fonts) and Part 2 (landing texts) are done and all acceptance commands exit 0.
One measurement is not clean: the literal 3-run LCP comparison came out +160 ms, while the interleaved 12-run comparison came out −92 ms. Details are in Table 2 and under "Not proven".

## Changed files

| File | Change |
|---|---|
| `frontend/index.html` | Removed the two `preconnect` lines and the Google stylesheet `<link>` (the block under `<meta name="description">`). Nothing else changed. |
| `frontend/src/index.css` | Two measured fallback faces (`Source Sans 3 Fallback`, `Cormorant Fallback`) and both font stacks updated. The `:root:lang(ar)` stacks are unchanged. |
| `frontend/src/main.tsx` | 16 `import '@fontsource/…/latin-*.css'` lines (8 weights × latin, latin-ext), placed before `./index.css`. |
| `frontend/package.json` | Added `"@fontsource/cormorant": "^5.2.8"` and `"@fontsource/source-sans-3": "^5.2.9"` (same versions as `landing/package.json`). Two lines added. |
| `frontend/package-lock.json` | Compared with the lock file taken just before `npm install`: only the two new packages and their entries were added (20 lines, no removals). |
| `landing/src/i18n/locales/en.json`, `de.json`, `ar.json` | Streak body (line 59) and treasures subtitle (line 224) replaced, see Table 6. |

Not changed: `frontend/public/fonts/` (the Darb Naskh Arabic face was already self-hosted), `landing/public/llms.txt`, `landing/scripts/prerender.mjs`.

Pre-existing uncommitted changes that I did not make and left alone: `frontend/package.json` already had `three`, `@react-three/fiber` and `@types/three`; `frontend/index.html` already had `viewport-fit=cover`; the landing locales already had other edits. `git diff` of those files therefore shows more than T20's changes.

## Part 1: fonts in the web app

### Table 3: faces kept and left out

| Family | Kept | Left out | Why |
|---|---|---|---|
| Cormorant | 400, 500, 600, 700 (normal), latin + latin-ext | italic 400 and all italics | No italic anywhere: `grep -rlE "italic" frontend/src` returns nothing, no `<em>`/`<i>`. 400 is used by the language menu label (`components/locale-switcher.tsx:225`, `font-serif`, no weight class). 500 and 600 by headings and names (census). 700 by the treasure caption (`components/treasury/treasury.css:123-125`, `font-family: var(--font-serif)`, `font-weight: 700`). |
| Source Sans 3 | 400, 500, 600, 700 (normal), latin + latin-ext | italic (the Google link did not load it either) | 700 by `<strong>` in `features/family/components/child-card.tsx:65` (family view). 400, 500, 600 are in the student dashboard census. |
| Other subsets (cyrillic, vietnamese, greek…) | not loaded | | Not in the app's text (the en/de/ar copy is Latin; Arabic uses Darb Naskh). |

`font-display: swap` is in every fontsource CSS file (checked in `node_modules/@fontsource/*/latin-400.css`).

### Table 4: fallback faces (layout shift guard)

Measured in headless Chromium: the en and de copy from `frontend/src/i18n/locales/{en,de}.json`, 282 Latin strings, summed width at 100 px. The real woff2 files were loaded and checked (`document.fonts` status `loaded`).

| Face | Stand-in | Ratio (size-adjust) |
|---|---|---|
| Source Sans 3 400 | `local("Arial"), local("ArialMT"), local("Liberation Sans")` | **93.7%** (Liberation Sans 400 as the measured stand-in; the landing measured 94.0% for the same family) |
| Cormorant 600 | `local("Times New Roman"), local("TimesNewRomanPSMT"), local("Liberation Serif")` | **97.0%** (Cormorant 400 measured 96.1%; 600 is the more used weight) |

Both stand-ins use the same Latin-only `unicode-range` as the landing (`U+0000-00FF, U+0100-017F, U+2000-206F, U+20A0-20CF`), so Arabic falls through to Darb Naskh.

### Table 5: third-party addresses in frontend/ and landing/ (without node_modules)

Frontend, source and public files:

| Address | Where | Loaded by a browser? |
|---|---|---|
| `fonts.googleapis.com`, `fonts.gstatic.com` | `frontend/index.html` | **Yes, removed by T20.** |
| `www.w3.org` | SVG `xmlns` attributes in TSX | No (namespace strings). |
| `localhost:8089` | `frontend/src/lib/api-client.ts:14`, `import.meta.env.VITE_API_URL ?? "http://localhost:8089"` | Only if the env var is missing; every T20 build sets it. Not third-party. |
| `ui.shadcn.com/schema.json` | `components.json` `$schema` | No (tooling). |
| `vite.dev/config/` | comment in `vite.config.ts` | No. |
| `openfontlicense.org`, `github.com/notofonts/arabic` | license text in `public/fonts/NotoNaskhArabic-OFL.txt` | No. |

Landing, source and public files:

| Address | Where | Loaded by a browser? |
|---|---|---|
| `darb.app`, `app.darb.app` | links, canonical, JSON-LD | Navigation only. Runtime census: none. |
| `play.google.com`, `apps.apple.com` | store links | Navigation only. `apps.apple.com/app/darb/id000000000` looks like a placeholder id (not changed). |
| `schema.org`, `www.sitemaps.org`, `www.w3.org` | JSON-LD context, sitemap namespace, SVG namespace | No. |
| `github.com`, `react.dev`, `opencollective.com`, `docs.pmnd.rs` | inside bundled library comments/licences | No. |
| `127.0.0.1` | one occurrence in the landing sources | Not requested at runtime (census). |

### Table 1: requests by host (census, no throttling, 1440 px)

Same `measure.mjs` census on the before and after builds. The after build is the isolated snapshot: before + T20's three source files only.

| Page | Before (hosts → requests) | After (hosts → requests) |
|---|---|---|
| Login, `/en/login` | `localhost:4175` 19, **`fonts.googleapis.com` 1, `fonts.gstatic.com` 2** | `localhost:4175` 27 |
| Student dashboard (after sign-in as the student test account) | `localhost:4175` 61, `localhost:18089` 6, **`fonts.googleapis.com` 1, `fonts.gstatic.com` 2** | `localhost:4175` 71, `localhost:18089` 6 |
| Landing `/en/`, `/de/`, `/ar/` (`localhost:4176`) | — | en 19, de 19, ar 21 — all `localhost:4176` |

Third-party requests after: **0** on the web login and dashboard and on all three landing pages.

### Table 2: layout shift and LCP, login page (`/en/login`, 390 px)

Emulation: CPU ×4, 1.6 Mbit/s down, 750 kbit/s up, 150 ms latency, cache disabled. Same `PerformanceObserver` code as the T17 `cls.mjs`.

| Run set | Before CLS | After CLS | Before LCP, median (runs) | After LCP, median (runs) | Difference |
|---|---|---|---|---|---|
| Literal protocol: 3 runs each, separate sessions | 0.005 (0.005, 0.005, 0.005) | 0.0001 (0.0001, 0.0001, 0.0001) | 2940 (3016, 2912, 2940) | 3100 (2956, 3100, 3152) | **+160 ms** |
| Final LCP with element check, 3 runs each | — | — | 2968 (3156, 2932, 2968) | 3016 (3084, 3016, 2936) | +48 ms |
| Interleaved, 12 runs each (3 blocks of 4) | 0.005 (all 12) | 0.0001–0.0003 | **3168** | **3076** | **−92 ms** |

- Layout shift: below 0.05 in every run, before and after.
- The LCP element is the login subtitle `<p>` in both builds; the "Darb" logo appears earlier in the after build (about 2420–2584 ms against 2520–2720 ms).
- The first version, with the font imports as CSS `@import` in `index.css`, had a median LCP of 4068 ms (4992, 3908, 4068). The chain of render-blocking CSS requests caused it. Moving the imports into `main.tsx` (Vite bundles them into one stylesheet) fixed it; that is the version measured above.
- The interleaved run was repeated after a port collision: a stray preview server kept port 4175 and served the after build for every "before" run. Those 24 runs were discarded; the log is kept at `/tmp/t20-results/lcp-interleaved-INVALID-port-collision.log` and is not in the evidence folder. The valid run checks the served build (`googleapis` present or absent) before each block and ports are free at the end.

## Part 2: landing texts

### Table 6: landing texts

| Place | en | de | ar |
|---|---|---|---|
| Streak body, line 59: old | … An excused session does not break it. … | … Entschuldigt unterbricht sie nicht. … | … والغياب بعذر لا يقطعها، … |
| Streak body, line 59: new | … **An excuse confirmed by the teacher does not break it.** … | … **Eine von der Lehrkraft bestätigte Entschuldigung unterbricht sie nicht.** … | … **والعذر الذي يؤكده المعلم لا يقطعها،** … |
| Treasures subtitle, line 224: new | The app has 26 treasures. 21 are for recitation, attendance, goals and memorization and fill as the student gets closer. 5 are awards given by the teacher. | Die App hat 26 Schätze. 21 gehören zu Rezitation, Anwesenheit, Zielen und Hifz und füllen sich, je näher man ihnen kommt. 5 sind Auszeichnungen, die die Lehrkraft vergibt. | في التطبيق 26 كنزًا: 21 منها للتسميع والحضور والأهداف والحفظ، تمتلئ كلما اقترب منها الطالب، و5 منها جوائز يمنحها المعلم. |

Code behind the claims:

- **Streak.** `backend/src/main/java/com/darb/scoring/JourneyScoring.java:149`: `case EXCUSED -> current = a.excuseSelfSubmitted() ? 0 : current;` (and the same at line 242). An excuse breaks the streak only when it was self-submitted (`Attendance.java:68-69`, `excuse_self_submitted`). Excuses recorded by the teacher keep it. The new wording matches. My reading of "confirmed by the teacher" as "not self-submitted" is an inference from the field name.
- **21 badges.** `JourneyScoring.java:190-210`: 21 `badge(...)` calls. Their progress is `Math.min(value, target)` (`JourneyScoring.java:214`), so they fill as the student gets closer. `ACTIVE_WEEKS_8` counts weeks with scoring entries (`JourneyScoring.java:90, 103, 109`: attendance, recitation and goal points), not teacher awards.
- **5 awards.** `backend/src/main/java/com/darb/entities/enums/AchievementType.java:12-16`: MEMORIZATION, ATTENDANCE, RECITATION, COMPETITION, MILESTONE. These match the five `AWARD_*` codes. Awards are created through `AchievementController.java:131` (`@PreAuthorize("hasAnyRole('SUPER_ADMIN', 'MOSQUE_ADMIN', 'TEACHER')")`).
- **26 in total.** The code list in `landing/src/vendor/treasury/codes.ts:2-9` has 26 codes; the same list is in `frontend/src/components/treasury/codes.ts`. Counting: 21 + 5 = 26.

### Step 9: other statements

- `landing/public/llms.txt:6` says "26 treasures to earn and turn in 3D". Still true, and it does not repeat the changed sentences, so it is unchanged.
- JSON-LD and the prerender script (`landing/scripts/prerender.mjs`) contain no treasure or streak claims. Prerendered `en/index.html` and `index.html` contain the new sentence (checked in the build).
- The old sentences are gone from the build output: `grep` for the old en, de and ar sentences returns nothing in `dist/`.

### Landing key sets

`en`, `de` and `ar` each have **182** keys; the sets are equal (checked with a script, union missing = 0 for each language).

## Acceptance results

| Check | Result |
|---|---|
| `grep googleapis\|gstatic` in `frontend/index.html` and `frontend/src` | none |
| same in the web build (`/tmp/t20-web-final-dist`) | none |
| `localhost:8089` in the web build (`VITE_API_URL=http://localhost:18089`) | none |
| Third-party requests, web login and dashboard, landing en/de/ar | 0 (only localhost) |
| Frontend `tsc -b` (in a snapshot of the current tree) | exit 0 |
| Frontend `npm run lint` | exit 0; 7 warnings, the same 7 as the untouched before snapshot (pre-existing, 0 errors) |
| Frontend `vite build` (to `/tmp`, not `frontend/dist`) | exit 0 |
| Frontend `npm ci --dry-run` | exit 0 |
| Landing `npm run build` (in `/tmp/t20-landing`) | exit 0 (tsc -b, vite build, SSR build, prerender en/ar/de) |
| Landing `npm run lint` and `tsc -b` (in the copy) | exit 0 |
| Landing `npm run sync:check` (in the repo, read-only) | exit 0: "src/vendor matches the app (94 files)" |
| Landing locale key sets | 182 / 182 / 182, equal |

Not run: `npm run build` in `frontend/` itself, because it writes `frontend/dist`, which the card forbids. The same steps were run to `/tmp` outputs.

## Images (in this folder)

All opened with the Read tool. No cut text; typefaces match the before images (Cormorant headings, Source Sans body, Darb Naskh for Arabic).

- `t20-landing-streak-en-1440-after.png`, `t20-landing-streak-de-390-after.png`, `t20-landing-streak-ar-390-after.png`
- `t20-landing-treasures-en-1440-after.png`, `t20-landing-treasures-de-390-after.png`, `t20-landing-treasures-ar-390-after.png` (in the 390 px shots the sticky header overlaps the top of the section: a screenshot artifact, not cut text)
- `t20-web-login-en-1440-after.png`, `t20-web-login-ar-390-after.png`
- `t20-web-dashboard-en-1440-before.png`, `t20-web-dashboard-en-1440-after.png`

Raw data: `t20-data-census-before.json`, `t20-data-census-after.json`, `t20-data-cls-before.json`, `t20-data-cls-after.json`, `t20-data-lcp-interleaved.log`, `t20-data-landing-hosts.json`.

## Not proven

1. **LCP.** The literal 3-run protocol gave +160 ms (median 2940 → 3100) and the element-check 3-run set gave +48 ms. The interleaved 12-run set gave −92 ms. The interleaved set is the most reliable design, but the evidence is mixed and I cannot claim "not more than 100 ms worse" with full confidence. A longer interleaved run on a quiet machine would settle it.
2. **CLS and LCP scope.** Only `/en/login` at 390 px was measured. Arabic, the dashboard, and other viewports were not measured for CLS or LCP.
3. **Font census scope.** Rendered census on login and the student dashboard only. Cormorant 400 and 700 and Source Sans 700 are justified from code (Table 3), not from a rendered census of the parent, teacher or admin pages.
4. **Stand-ins.** The size-adjust values were measured against Liberation Sans and Liberation Serif, which are installed here. Arial and Times New Roman are not installed, so `local("Arial")` and `local("Times New Roman")` were not tested. On a machine without any of the listed stand-ins, the fallback is the system default and is not size-matched. The Cormorant ratio is for weight 600 and is used for all Cormorant weights.
5. **Shared checkout.** The other worker edited `frontend/src/i18n/locales/*.json` during my work, so the real tree changed while I measured. The measured "after" build is the isolated snapshot (before + T20's three source files). The final acceptance build used the current tree.
6. **graphify.** `graphify query` returned unrelated backup-site nodes for this worktree. I read the files directly and did not run `graphify update`, as the brief says.
7. **Landing placeholder.** `apps.apple.com/app/darb/id000000000` looks like a placeholder id. Not part of this task, not changed.

## Servers

All processes started by T20 were stopped by PID. Ports 4175 and 4176 are free. Test API (`localhost:18089`) was used for sign-in and reads (the student test account, no passwords printed); no request went to 8089, 8090, 8091 or 15432. `stack/reset.sh` and the `darb-*` containers were not touched.
