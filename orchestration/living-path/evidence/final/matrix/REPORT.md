# T12b test report: redesigned web app and landing

Run against the test stack only (API `http://localhost:18089`, web `localhost:4175`, landing `localhost:4176`). The live ports 8089, 8090, 8091 and 15432 were never contacted. Every check was read-only: logins and GETs, plus cancel-only dialogs. No form was submitted.

## 1. Result

| Item | Value |
| --- | --- |
| Matrix rows (`matrix.csv`) | **684** = counted from `pages.json`: app 672 (112 account-pages × 3 langs × 2 widths) + landing 12 (1 page × 3 langs × 4 widths) |
| Rows passing every check | **624** |
| Rows failing at least one check | **60** (48 `parent.none` rows + 12 mosque-admin redirect rows) |
| `matrix.csv` rows with all six CSV columns = pass | 636. The 12 mosque-admin redirect rows show pass here, because a redirect has no CSV column. They are counted as failures in the defect list. |
| axe serious/critical | **axe not measured** (see section 7) |
| Page errors (uncaught exceptions) | 0 across all 684 rows and all special states |
| Requests to 8089, 8090, 8091, 15432 | **0** |

Failing rows by check (CSV columns): 48 rows fail `console` and `http` (parent.none, `/me/profile` 404). All other CSV checks pass on every row: overflow, keys (raw translation keys), h1 count, html lang and dir.

## 2. Defects by severity

Format follows the brief's example: ID | page | role | lang | width | expected | actual | proof | probable file.

### Important

| ID | Page | Role | Lang | Width | Expected | Actual | Proof | Probable file |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| D1 | /dashboard and /journey (My path) | student (student.rich) | en (same code path for ar, de) | 1440 | With `/api/v1/me/profile` returning 500, an error state is shown | Shows "Complete your profile / Link your Student account to a mosque" with "Choose your mosque" and a "Join mosque" button, for a student who is already enrolled | `shots/special-student-dashboard-api500.png`; `special-states.json` | `frontend/src/features/workspace/context/workspace-provider.tsx:67` (catch sets profile to null, so any failure reads as "no profile"); `frontend/src/routes/app-layout.tsx:36-37` |
| D2 | /dashboard, /journey, parent /dashboard | student, parent | en | 1440 | A failed request shows a "Try again" control that works after the API recovers | No retry control on any of the three pages (0 buttons found) | `special-states.json` (api500, `retry.retryButtons` = 0); `shots/special-my-path-api500.png`, `shots/special-parent-dashboard-api500.png` | `frontend/src/pages/app/dashboard/student-dashboard.tsx:56` (ErrorState only covers mosque and circle queries, not the profile load) |

### Minor

| ID | Page | Role | Lang | Width | Expected | Actual | Proof | Probable file |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| D3 | /mosques and /admin, bottom tab bar | super_admin | en, ar, de | 390 | "Mosque admins" tab label fully readable | Clipped with an ellipsis. en scrollWidth 81 > clientWidth 70; ar "مسؤولو المساجد" 72 > 70; de "Moschee-Administratoren" 133 > 70 (shown as "Moschee-A…") | `shots/super-admin-mosques-ar-390.png`, `shots/super-admin-mosques-de-390.png`; `truncation-390.json` | `frontend/src/components/app-shell/tab-bar.tsx:40` (`max-w-full truncate` inside a ~70 px tab) |

### Nit (probably intended; still counted under the brief's rules)

| ID | Page | Role | Lang | Width | Expected | Actual | Proof | Probable file |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| D4 | all protected pages (8 per role) | parent (parent.none, 0 children) | en, ar, de | 390, 1440 | No 404 and no redirect (brief: no 403/404/5xx) | `GET /api/v1/me/profile` returns 404 (50 console messages over 48 rows); every page redirects to `/{lang}/onboarding`. Likely correct for an unlinked parent, but the 404 is logged as a console error and is the same signal that D1 handles wrongly | `matrix.csv` (parent.none rows, console and http = fail); `details.jsonl`; `shots/fail-parent-parent_none-dashboard-en-390.png` (48 such images) | `frontend/src/routes/app-layout.tsx:36`; `frontend/src/features/workspace/context/workspace-provider.tsx:67`; backend `/api/v1/me/profile` 404 path (not traced) |
| D5 | /mosques | mosque_admin (admin.a, admin.b) | en, ar, de | 390, 1440 | Page stays at /mosques | Redirects to `/mosques/<own mosque id>` (12 rows). Likely intended: the nav item reads "Mosque settings" for mosque admins | `shots/fail-mosque_admin-admin_a-mosques-en-390.png` (12 images in total) | `frontend/src/features/mosques/components/mosques-list.tsx:329` |
| D6 | /en/ (landing) | public | en | 390, emulated phone | CLS ≤ 0.1 | Median CLS 0.114 (runs 0.1063, 0.114, 0.114). Login CLS is 0.005 | `speed.json` | not traced (`landing/src/sections/Hero.tsx` is a guess, not verified) |

### Not a product defect

| ID | Note |
| --- | --- |
| N1 | The first landing build (plain `vite build`, as briefed) left the `<!--app-html-->` placeholder in the served `index.html`. `/en/` hydrated into an empty node and raised React error #418 on all four widths. ar and de did not fail. The project's full `npm run build` (which prerenders en, ar, de) was run in a private copy, `/tmp/t12b-landing-src`, and served on 4176. The landing rows and speed were re-run on that build, and all 12 landing rows pass. The brief-build rows are kept in `landing-brief-build-rows.csv`. |

## 3. Special states (step 5)

Expected on each: readable content, no blank page, no uncaught exception. Screenshots: `shots/special-<page>-<state>.png` (21 files).

| Page | Reduced motion | WebGL disabled | 3D chunk blocked | API 500 | Student without data | Broken localStorage |
| --- | --- | --- | --- | --- | --- | --- |
| login | pass | pass | pass | pass (readable, no API call on this page) | n/a | n/a |
| student dashboard (student.rich) | pass | pass | pass | **FAIL** (D1, D2) | pass (student.new) | pass |
| My path (student.rich) | pass | pass | pass | **FAIL** (D1, D2) | pass (student.new) | pass |
| parent dashboard (parent.two) | pass | pass | pass | **FAIL** (D1, D2) | n/a | n/a |

Broken localStorage: `darb.journey.seen.<studentId>` was set to `{broken` (key from `frontend/src/features/journey/hooks/use-celebration.ts:14`). Each page still rendered. No uncaught exception. Every non-API-500 state had h1 = 1 and 240 to 2787 characters of text.

"Student without data" uses student.new, which is the brief's least-data student. The brief did not name an account.

## 4. Keyboard only (step 6), `keyboard.json`, 3 screenshots

| Flow | Reached by Tab | Focus visible | Escape closes | Focus returns to opener | Writes during test |
| --- | --- | --- | --- | --- | --- |
| Login (`/en/login`) | yes: skip link, language, email, password, show password, Sign in | yes on all six | n/a (no dialog) | n/a | none (login excluded) |
| World picker (`/en/journey`) | yes, after 15 Tabs (radio input) | yes (outline auto 1px) | **n/a**: it is an inline radio group, not a dialog, so Escape has nothing to close | n/a | none. Arrow keys were not used, as they would change the world |
| Treasure viewer (earned badge, `/en/journey`) | yes | yes | yes (dialog closed) | yes | none |
| Reason dialog (`/en/mosque-admins`, super admin, Delete → Cancel) | yes | yes | Cancel used; dialog closed | yes | none (no non-GET request) |

Images: `shots/keyboard-world-picker-focus.png`, `shots/keyboard-treasure-viewer.png`, `shots/keyboard-reason-dialog.png`.

## 5. Speed (step 7)

Profile: **emulated, no real GPU**. CPU ×4, 1.6 Mbit/s down, 750 kbit/s up, 150 ms latency, 390 × 844 viewport, cache disabled. Median of 3 single runs.

| Page | Run 1 LCP (ms) | Run 2 LCP (ms) | Run 3 LCP (ms) | **Median LCP (ms)** | Run 1 CLS | Run 2 CLS | Run 3 CLS | **Median CLS** |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Login `/en/login` | 2852 | 2752 | 2772 | **2772** | 0.005 | 0.005 | 0.005 | **0.005** |
| Landing `/en/` (full build) | 700 | 732 | 660 | **700** | 0.1063 | 0.114 | 0.114 | **0.114** |

Sizes, gzip level 9 of the served files:

| Item | Raw bytes | Gzip bytes |
| --- | --- | --- |
| Entry JS `index-DIYzMGj-.js` | 461,071 | 142,296 |
| All JS loaded by My path (35 files) | 1,868,026 | 544,848 |
| of which three.js `three.module-BTuwXf89.js` | 755,363 | 188,685 |

Three.js on the start pages (`threeChunks` in `speed.json`): **none loaded** on teacher `/en/circles` (52 JS files), mosque admin `/en/admin` (37), super admin `/en/mosques` (43), or parent `/en/dashboard` (52). Three.js is loaded on My path only.

## 6. Request log (hosts and ports), `requests.json`

| Host and port | Requests |
| --- | --- |
| localhost:4175 (web) | 29,000 |
| localhost:4176 (landing) | 524 |
| localhost:18089 (test API) | 1,971 |
| **localhost:8089, 8090, 8091, 15432 (live)** | **0 each** |
| fonts.googleapis.com | 683 (external, loaded by the app) |
| fonts.gstatic.com | 1,366 (external, loaded by the app) |
| no host (data or blob URLs) | 184 |

Counts cover the matrix and landing runs. The other scripts used only the constants 4175, 4176, and 18089; a grep of the scripts found no reference to 8089, 8090, 8091, or 15432.

## 7. Known harmless messages (listed with counts)

| Message | Count | Where |
| --- | --- | --- |
| `Failed to load resource: the server responded with a status of 404 ()` (GET /api/v1/me/profile) | 50 | parent.none rows (part of D4) |
| `net::ERR_ABORTED localhost:4175` (navigation aborted by a redirect) | 264 | request failures, not console |
| `net::ERR_ABORTED localhost:18089` (API call aborted by a redirect) | 5 | request failures |
| `net::ERR_ABORTED` (no host) | 1 | request failures |

No uncaught page errors were recorded in any row.

**axe:** not measured. The brief's search locations (`orchestration/`, `e2e/`, `frontend/node_modules`) contain no axe.min.js or axe-core package. Copies of axe-core exist only in `/tmp/tmp.*/node_modules` and `/tmp/treasury.*/node_modules`, outside that scope, so I did not use them.

## 8. Screenshots

Start page and key page for each role, at en 1440, ar 390, and de 390 (39 files). I opened every one and checked for cut text, overlap, direction, spacing, and contrast:

- Landing: `shots/landing-root-en-1440.png`, `shots/landing-root-ar-390.png`, `shots/landing-root-de-390.png`
- Student: `shots/student-dashboard-*.png`, `shots/student-journey-*.png` (en-1440, ar-390, de-390)
- Parent: `shots/parent-dashboard-*.png`, `shots/parent-students-*.png`
- Teacher: `shots/teacher-circles-*.png`, `shots/teacher-attendance-*.png`
- Mosque admin: `shots/mosque-admin-admin-*.png`, `shots/mosque-admin-students-*.png`
- Super admin: `shots/super-admin-mosques-*.png` (shows D3 in ar and de), `shots/super-admin-admin-*.png`
- Signed out: `shots/signed-out-login-*.png`, `shots/signed-out-register-*.png`

Visual review found nothing cut or overlapping apart from D3, and the text direction was correct in every view. The only layout note is that the Arabic parent alert mixes Latin names with Arabic text; it reads correctly.

Failure proofs: `shots/fail-*.png` (64 files: 48 parent.none, 12 mosque-admin redirect, 4 landing from the brief build, see N1).

## 9. What I did not test

- **axe**: not measured (section 7).
- **Parent with exactly one child**: no seeded account has one. Creating one would be a data write, so I did not.
- **Pages outside the navigation**: `/onboarding`, `/settings/change-password`, `/students/:id`, `/messages/circle/:id`, `/goals/...`, `/memorization/...`, `/family/:id`, `/enrollments` for students, `/join`, `/forbidden`, and the 404 page.
- **Widths**: the app at 390 and 1440 only. The landing at 320, 390, 768, and 1440.
- **Special states** ran in en only, and only on the four pages listed in section 3.
- **Keyboard**: world picker arrow keys were not used (they change the world). Escape does not apply to the inline picker.
- **Speed**: emulated only. No real device or GPU. Login and landing only, not the app pages. Sizes are gzip level 9 on the served files, not measured from a CDN.
- **Landing** CLS cause not traced (D6).
- **Flutter app and backend**: not tested.
- **Graph query**: I ran the one `graphify query` the brief asks for. It returned unrelated Vue nodes, and the worktree has no graph data (as the brief said), so I read the files directly.

## 10. Method and deviations

- Builds: web from `frontend/` with `VITE_API_URL=http://localhost:18089` into `/tmp/t12b-web` (no `localhost:8089` found). Landing: see N1. `frontend/dist` and `landing/dist` were not written.
- Logins used the real login form. 11 accounts were logged in, with 20 login requests across all scripts. All returned 200; none returned 429, so no retry sleep was needed.
- Nothing was written to `frontend/`, `landing/`, `e2e/`, `backend/` or `mobile/` by my scripts. Some files under `e2e/` and `backend/` changed during the run. They were not written by my scripts, and the two other workers were running at the same time.
- Scripts are in `/tmp/t12b-scripts/`. Raw data is in this folder: `matrix.csv`, `details.jsonl`, `pages.json`, `requests.json`, `speed.json`, `special-states.json`, `keyboard.json`, `truncation-390.json`, `defects.json`, `landing-*`.
