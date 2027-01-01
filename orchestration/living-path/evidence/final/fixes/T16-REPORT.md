# T16 report: profile failures show an error, never onboarding; tab label and card spacing

Worker: T16 (implementation). Port 4177 (preview of `/tmp/t16-dist`, PID in `/tmp/t16-preview.pid`, still running).
Test API: `http://localhost:18089`. No live port was contacted; the build has 0 hits for `localhost:8089`.

## Summary

| Defect | Status | Evidence |
|---|---|---|
| A. A 500 on `/api/v1/me/profile` showed "Choose your mosque" | Fixed. Error page with retry and sign-out. | Spec (i), (ii) fail on the old build, pass on the new one. Images `t16-error-*.png`. |
| B. "Mosque admins" cut in the tab bar (en, ar, de) | Fixed with a tab-only short label. German "Anwesenheit" at 360 px fixed by 2 px less tab padding. | 0 of 150 measured labels cut (was 8). Table below. |
| C. Card spacing: description to rule 4 px, rule to content 48 px | Fixed on the two onboarding cards that have this header. | Measured 16 px and 24 px. Image `t16-onboarding-en-1440.png`. |

Acceptance:
- (a) Spec (i) fails on the old build, and (ii) too. Log: `t16-baseline-run-old-build.log` (`2 failed`, `2 passed`). (iii) and (iv) pass on the old build too, as they should. Run against the new build: 6 passed.
- (b) Full e2e suite on the final build: **41 passed, 0 failed** (35 existing + 6 new). Log: `t16-e2e-full-final.log`.
- (c) `npx tsc -b` exit 0. `npm run lint`: 0 errors, 7 warnings, all pre-existing (5 files I did not touch, plus 2 `watch()` warnings in the two onboarding files that are in HEAD too). Locale key sets: `app`, `family`, `journey`, `staff`, `en.json/ar.json/de.json`: en and de identical; ar has extra plural keys only (`attendance.saved_zero/_two/_few/_many`, `family`: 4, `journey`: 40). New key `nav.mosqueAdminsShort` present in en, ar, de.
- (d) Measured widths: table below.

## What changed and why

Allowed write scope only. Changed files:

1. `frontend/src/features/workspace/context/workspace-provider.tsx`: `refreshProfile` no longer sets `profile = null` on every error. A 401 keeps the old behaviour (session layer). Any other error (5xx, network, timeout, 403, 429) sets a new `profileError` flag. A profile already loaded is kept. A 404 still arrives as `null` from `workspaceApi.getProfile` (no profile, onboarding). New context field `profileError`.
2. `frontend/src/lib/navigation/post-auth.ts`: `ProfileStatus` gets `"error"`. `deriveProfileStatus(profile, isLoading, loadFailed = false)`. `resolvePostAuthPath` routes `"error"` like `"assigned"` (returnTo if allowed, else default landing page). So no redirect to onboarding; the landing page shows the error.
3. `frontend/src/routes/app-layout.tsx`: with no profile and `profileError`, show `ErrorState` (existing component, with "Try again" calling `refreshProfile`) plus a "Sign out" button. The URL stays. The loading skeleton is shown while the retry runs (`isLoading`). Checked before the onboarding redirect, so onboarding is never shown.
4. `frontend/src/lib/navigation/app-nav.ts`: optional `tabLabelKey` on `NavItem`; `mosque-admins` uses `nav.mosqueAdminsShort`.
5. `frontend/src/components/app-shell/tab-bar.tsx`: for a short label, the visible text is the short label and `aria-label` is the full label. Tab padding `px-1` to `px-0.5`.
6. `frontend/src/i18n/locales/app-en.json`, `app-ar.json`, `app-de.json`: `nav.mosqueAdminsShort`: en "Admins", ar "مسؤولو", de "Admin". Each is a substring of the full label (checked case-insensitively), which satisfies WCAG 2.5.3 label-in-name. **The Arabic word is my choice; a native speaker should check it.**
7. `frontend/src/features/mosques/components/member-onboarding.tsx` and `mosque-admin-onboarding.tsx` (both onboarding cards, including the "invite code created" card in the second): header `pb-4` (16 px to the rule), content `pt-6` removed (the card's 24 px gap gives 24 px to the content). Other cards that use `CardHeader` were not changed; `ui/card.tsx` is outside my scope.
8. `e2e/tests/profile-error.spec.ts` (new): six tests, in the style of `flows.spec.ts`.
   - (i) student, profile 500: error visible, URL stays on dashboard, no "Choose your mosque", "Sign out" visible; unroute, "Try again", dashboard greeting.
   - (ii) same with an aborted request.
   - (iii) new parent without child: lands on onboarding.
   - (iv) journey 500 on My path: error, retry, content (radio "Lantern Valley").
   - (v) journey 500 on student dashboard: error, retry, greeting.
   - (vi) children list 500 on parent dashboard: error, retry, child's name.
9. `orchestration/living-path/evidence/final/fixes/`: this report, screenshots, logs, the measurement script `t16-measure-tabs.mjs`, the screenshot spec `t16-shots.spec.ts` with its config `t16-shots.config.mjs`, and the two JSON measurements.

**Reverted, out of scope:** I first changed `features/auth/components/login-form.tsx` and `pages/app/join-redirect-page.tsx` so a failed profile load at login or join does not throw. Neither file is in my write list, so I reverted both by hand. Build and tests below are from after the revert.

### Step 2: other users of `useWorkspace` and `profileStatus`

Checked by grep. None treats the error as "unassigned":
- `routes/route-elements.tsx` (`RootRedirect`) and `routes/guest-route.tsx`: use `resolvePostAuthPath`, which now sends `"error"` to the landing page.
- `pages/app/onboarding-page.tsx`: only reached through `AppLayout`, which shows the error page first.
- `needsOnboarding` is true only for `"unassigned"` and `"pending"`, so `"error"` gives false.
- Dashboards and pages that read `profile` or `mosqueId` (circles, attendance, achievements, reports, payments, admin, etc.) are inside `AppLayout`, so they are not rendered with a null profile on error.
- `features/auth/components/login-form.tsx` and `pages/app/join-redirect-page.tsx` call `workspaceApi.getProfile()` directly. **They were not changed (out of scope), see the follow-up below.**

### Step 3: dashboards and journey

Every failing part already had `ErrorState` with retry: student dashboard (journey, mosque/circle, ranking, encouragement), My path, parent dashboard (children). Nothing needed repair. Tests (iv), (v), (vi) confirm it.

### Step 4: tab bar measurements

Script: `t16-measure-tabs.mjs`. It logs in once per role (accounts from the stack's `accounts.json`) and measures every tab label at 390 and 360 px in en, ar and de. A label is cut when `scrollWidth > clientWidth`. 150 measurements. Before: 8 cut. After: 0 cut.

The German "Anwesenheit" at 360 px was cut (67 in 64) for teacher and parent. No short German word is a substring of "Anwesenheit", so the label text was not changed. Padding went from 4 px to 2 px on each side (67 in 67, now fits). This applies to every tab, but it changes no text.

Not in the card: ar "مسؤولو المساجد" was also cut at 390 px (72 in 70). It is fixed by the short label.

## Step 7: does the Flutter app treat a failed profile request as "no profile"? No

- `mobile/lib/features/workspace/data/datasources/workspace_remote_datasource.dart:45`: only a 404 returns `null`. Every other error goes to `throw mapDioFailure(e)`.
- `mobile/lib/features/workspace/presentation/workspace_cubit.dart:16-20`: a failure emits `WorkspaceState.error(...)`, not `ready(null)`.
- `mobile/lib/app/router.dart:82-86`: the redirect reads the state (`workspaceLoading`, `workspaceError`, `workspaceReady`); `:88-89` keeps the login page while loading or after an error; `:97` runs the onboarding redirect only when `workspaceReady`. So the error state does not redirect to onboarding.
- `mobile/lib/app/router.dart:434`: `profile == null` means "needs onboarding", but `_needsOnboarding` is only reached for a ready state, so a null profile there means a 404.

I did not check the Flutter error UI and did not change `mobile/`.

## Images (opened with the Read tool)

- Error page en 1440: `t16-error-en-1440.png`. "Something went wrong", "Try again", "Sign out" at the top.
- Error page ar 390: `t16-error-ar-390.png`. Arabic title and retry, RTL, sign-out at the top.
- Error page de 390: `t16-error-de-390.png`. German title, "Erneut versuchen", "Abmelden".
- Onboarding card en 1440: `t16-onboarding-en-1440.png`. Rule about 16 px under the description, content about 24 px below. (The "Signed in successfully" toast is visible in this shot: it is from the login.)
- Onboarding card ar 390: `t16-onboarding-ar-390.png`.
- Super admin tab bar en 390: `t16-tabbar-superadmin-en-390.png`. "Admins".
- Super admin tab bar ar 390: `t16-tabbar-superadmin-ar-390.png`. "مسؤولو".
- Super admin tab bar de 390: `t16-tabbar-superadmin-de-390.png`. "Admin".
- Spacing measured in the browser: `t16-card-spacing-en-1440.json` (`descriptionToRule` 16, `ruleToContent` 24, header padding-bottom 16px).

## Tab label widths (scrollWidth / clientWidth, px)

Labels with a short form show their full label in brackets. Source: `t16-tabs-before.json`, `t16-tabs-final.json`. All 75 tab positions are listed (15 role/language pairs x 5 tabs) at 390 and 360. Every final value is `x/x`, so none is cut.

| Role | Lang | Tab | Before 390 (scroll/client) | After 390 | Before 360 | After 360 |
|---|---|---|---|---|---|---|
| super_admin | en | Mosques | 46/46 | 46/46 | 46/46 | 46/46 |
| super_admin | en | Dashboard | 56/56 | 56/56 | 56/56 | 56/56 |
| super_admin | en | Admins (was Mosque admins) | 81/70 **cut** | 39/39 | 81/64 **cut** | 39/39 |
| super_admin | en | Reports | 40/40 | 40/40 | 40/40 | 40/40 |
| super_admin | en | More | 26/26 | 26/26 | 26/26 | 26/26 |
| super_admin | ar | المساجد | 36/36 | 36/36 | 36/36 | 36/36 |
| super_admin | ar | لوحة التحكم | 54/54 | 54/54 | 54/54 | 54/54 |
| super_admin | ar | مسؤولو (was مسؤولو المساجد) | 72/70 **cut** | 34/34 | 72/64 **cut** | 34/34 |
| super_admin | ar | التقارير | 32/32 | 32/32 | 32/32 | 32/32 |
| super_admin | ar | المزيد | 26/26 | 26/26 | 26/26 | 26/26 |
| super_admin | de | Moscheen | 52/52 | 52/52 | 52/52 | 52/52 |
| super_admin | de | Übersicht | 49/49 | 49/49 | 49/49 | 49/49 |
| super_admin | de | Admin (was Moschee-Administratoren) | 133/70 **cut** | 34/34 | 133/64 **cut** | 34/34 |
| super_admin | de | Berichte | 42/42 | 42/42 | 42/42 | 42/42 |
| super_admin | de | Mehr | 26/26 | 26/26 | 26/26 | 26/26 |
| mosque_admin | en | Dashboard | 56/56 | 56/56 | 56/56 | 56/56 |
| mosque_admin | en | Students | 46/46 | 46/46 | 46/46 | 46/46 |
| mosque_admin | en | Circles | 33/33 | 33/33 | 33/33 | 33/33 |
| mosque_admin | en | Messages | 48/48 | 48/48 | 48/48 | 48/48 |
| mosque_admin | en | More | 26/26 | 26/26 | 26/26 | 26/26 |
| mosque_admin | ar | لوحة التحكم | 54/54 | 54/54 | 54/54 | 54/54 |
| mosque_admin | ar | الطلاب | 31/31 | 31/31 | 31/31 | 31/31 |
| mosque_admin | ar | الحلقات | 34/34 | 34/34 | 34/34 | 34/34 |
| mosque_admin | ar | الرسائل | 32/32 | 32/32 | 32/32 | 32/32 |
| mosque_admin | ar | المزيد | 26/26 | 26/26 | 26/26 | 26/26 |
| mosque_admin | de | Übersicht | 49/49 | 49/49 | 49/49 | 49/49 |
| mosque_admin | de | Schüler | 38/38 | 38/38 | 38/38 | 38/38 |
| mosque_admin | de | Lernkreise | 53/53 | 53/53 | 53/53 | 53/53 |
| mosque_admin | de | Nachrichten | 62/62 | 62/62 | 62/62 | 62/62 |
| mosque_admin | de | Mehr | 26/26 | 26/26 | 26/26 | 26/26 |
| teacher | en | Circles | 33/33 | 33/33 | 33/33 | 33/33 |
| teacher | en | Students | 46/46 | 46/46 | 46/46 | 46/46 |
| teacher | en | Attendance | 59/59 | 59/59 | 59/59 | 59/59 |
| teacher | en | Messages | 48/48 | 48/48 | 48/48 | 48/48 |
| teacher | en | More | 26/26 | 26/26 | 26/26 | 26/26 |
| teacher | ar | الحلقات | 34/34 | 34/34 | 34/34 | 34/34 |
| teacher | ar | الطلاب | 31/31 | 31/31 | 31/31 | 31/31 |
| teacher | ar | الحضور | 34/34 | 34/34 | 34/34 | 34/34 |
| teacher | ar | الرسائل | 32/32 | 32/32 | 32/32 | 32/32 |
| teacher | ar | المزيد | 26/26 | 26/26 | 26/26 | 26/26 |
| teacher | de | Lernkreise | 53/53 | 53/53 | 53/53 | 53/53 |
| teacher | de | Schüler | 38/38 | 38/38 | 38/38 | 38/38 |
| teacher | de | Anwesenheit | 67/67 | 67/67 | 67/64 **cut** | 67/67 |
| teacher | de | Nachrichten | 62/62 | 62/62 | 62/62 | 62/62 |
| teacher | de | Mehr | 26/26 | 26/26 | 26/26 | 26/26 |
| student | en | Home | 31/31 | 31/31 | 31/31 | 31/31 |
| student | en | My path | 41/41 | 41/41 | 41/41 | 41/41 |
| student | en | Circles | 33/33 | 33/33 | 33/33 | 33/33 |
| student | en | Messages | 48/48 | 48/48 | 48/48 | 48/48 |
| student | en | More | 26/26 | 26/26 | 26/26 | 26/26 |
| student | ar | الرئيسية | 36/36 | 36/36 | 36/36 | 36/36 |
| student | ar | مساري | 28/28 | 28/28 | 28/28 | 28/28 |
| student | ar | الحلقات | 34/34 | 34/34 | 34/34 | 34/34 |
| student | ar | الرسائل | 32/32 | 32/32 | 32/32 | 32/32 |
| student | ar | المزيد | 26/26 | 26/26 | 26/26 | 26/26 |
| student | de | Start | 25/25 | 25/25 | 25/25 | 25/25 |
| student | de | Mein Weg | 48/48 | 48/48 | 48/48 | 48/48 |
| student | de | Lernkreise | 53/53 | 53/53 | 53/53 | 53/53 |
| student | de | Nachrichten | 62/62 | 62/62 | 62/62 | 62/62 |
| student | de | Mehr | 26/26 | 26/26 | 26/26 | 26/26 |
| parent | en | Home | 31/31 | 31/31 | 31/31 | 31/31 |
| parent | en | Students | 46/46 | 46/46 | 46/46 | 46/46 |
| parent | en | Attendance | 59/59 | 59/59 | 59/59 | 59/59 |
| parent | en | Messages | 48/48 | 48/48 | 48/48 | 48/48 |
| parent | en | More | 26/26 | 26/26 | 26/26 | 26/26 |
| parent | ar | الرئيسية | 36/36 | 36/36 | 36/36 | 36/36 |
| parent | ar | الطلاب | 31/31 | 31/31 | 31/31 | 31/31 |
| parent | ar | الحضور | 34/34 | 34/34 | 34/34 | 34/34 |
| parent | ar | الرسائل | 32/32 | 32/32 | 32/32 | 32/32 |
| parent | ar | المزيد | 26/26 | 26/26 | 26/26 | 26/26 |
| parent | de | Start | 25/25 | 25/25 | 25/25 | 25/25 |
| parent | de | Schüler | 38/38 | 38/38 | 38/38 | 38/38 |
| parent | de | Anwesenheit | 67/67 | 67/67 | 67/64 **cut** | 67/67 |
| parent | de | Nachrichten | 62/62 | 62/62 | 62/62 | 62/62 |
| parent | de | Mehr | 26/26 | 26/26 | 26/26 | 26/26 |

## Not proven, and follow-ups

1. **Login and join with a failed profile (out of scope, needs a decision).** `features/auth/components/login-form.tsx` (line ~65) and `pages/app/join-redirect-page.tsx` call `workspaceApi.getProfile()` directly. On a 500 the promise rejects: after a successful login the form does not navigate, and the join redirect stops. The user is not sent to onboarding, but is not moved on either. The fix is a `.catch(() => deriveProfileStatus(null, false, true))` on each call (`"error"` then goes to the landing page). It needs those two files in scope, so I did not make it.
2. **Before-state spacing** (the card defect C): I did not measure the old card myself. The figures in the card (about 4 px and about 48 px) are the manager's, not measured by me.
3. **Spec (v) and (vi) were not run against the old build.** The old build was replaced by the fixed one. Spec (i) and (ii) were run against the old build; (iii) and (iv) passed on it too.
4. **Not tested:** hung request (timeout, not abort), 403, 429. The code treats them as errors (every non-401, non-404 error), but no test exercises them.
5. **401 unchanged:** on a 401 the profile is still set to `null`, which leads to onboarding, as before. The card asked to leave 401 to the session handling; I did not check that path.
6. **Error page has no navigation:** it is shown without the sidebar or tab bar. Its only header control is "Sign out".
7. **Arabic short label "مسؤولو"** is my choice and needs a native speaker's check. The German "Admin" is also short, but natural.
8. **Other cards with `border-b` headers** (`section-card.tsx`, dashboard parts, admin dashboard, student and mosque detail pages) were not examined for the same spacing flaw; they are outside my write scope.
9. **graphify:** per the card, I ran one `graphify query` (no data for this worktree; it returned unrelated results) and did not run `graphify update`. Read and grep were used for the code.
10. **Dev server:** the preview on port 4177 is still running (PID in `/tmp/t16-preview.pid`). It serves `/tmp/t16-dist`.

---

## Follow-up round (login and join, expired session, Arabic tab label)

### FIX 1: login and join with a failed profile

- New helper `loadProfileStatus()` in `frontend/src/features/workspace/api/workspace-api.ts`. It returns `deriveProfileStatus(profile, false)`, and `deriveProfileStatus(null, false, true)` ("error") for any failure. One copy, used by both places.
- `frontend/src/features/auth/components/login-form.tsx`: after a successful login, the profile status comes from the helper (was a direct `getProfile()` call).
- `frontend/src/pages/app/join-redirect-page.tsx`: the same helper. The skeleton that stayed forever is gone: the join page always navigates.
- `frontend/src/lib/navigation/post-auth.ts`: an `"error"` with a join intent (invite code or role) goes to `/{locale}/onboarding?code=…&role=…`. The error page is shown there too, and the retry then continues the join with the code filled. Without a join intent, `"error"` still goes to the landing page (or `returnTo`). 404 is unchanged: "unassigned".
- **Second surface found (same defect):** the onboarding route is wrapped in `ProtectedRoute`, not `AppLayout`. On `/onboarding` a failed profile rendered the "Choose your mosque" card. Reproduced before the change: `/en/onboarding` with the profile at 500 showed the card. Fixed: `OnboardingPage` shows the error view when `profileStatus === "error"`. The error view moved into a shared component, `frontend/src/features/workspace/components/profile-load-error.tsx`, used by `AppLayout` and `OnboardingPage`.
- Deviation, 401: the instruction says "error for errors other than 401". In the helper a 401 also gives "error". Reason: apiFetch has already cleared the session, and with fix 3 the protected route sends the user to login before any error page shows. Routing a 401 to "unassigned" would show onboarding, which is the defect.
- Tests added to `e2e/tests/profile-error.spec.ts`:
  - (vii) login while the profile answers 500: error page, URL `/en/dashboard`, no "Choose your mosque"; retry shows the greeting. **passed**
  - (viii) join link (`/en/join?code=…&role=student`) while the profile answers 500: error page, no card; retry shows "Choose your mosque" with the invite field value equal to the seeded student code. **passed**
- The `/join` and login tests are not run against the old build, only the final build.

### FIX 2: Arabic tab label

- `frontend/src/i18n/locales/app-ar.json`: `nav.mosqueAdminsShort` = "المسؤولون" (was "مسؤولو").
- New key `nav.mosqueAdminsTabAria` (en "Mosque admins", de "Moschee-Administratoren", ar "المسؤولون: مسؤولو المساجد"). The tab's `aria-label` uses it. Visible text is contained in the accessible name in all three languages.
- `frontend/src/lib/navigation/app-nav.ts`: optional `tabAriaKey` on `NavItem`. `frontend/src/components/app-shell/tab-bar.tsx` uses it for the `aria-label`.
- Measured on the final build, super admin, Arabic: "المسؤولون" **47/47 at 390** and **47/47 at 360** (not cut). Full table: `t16-tabs-final2.json` (150 rows, 0 cut).

### FIX 3: expired session

Reproduction (before the fix, build of the previous round): signed-in student, `/api/v1/me/profile` and `/api/v1/auth/refresh` answer 401, `page.goto("/en/dashboard")`. Main-frame URLs:

```
http://localhost:4177/en/dashboard
http://localhost:4177/en/onboarding
FINAL http://localhost:4177/en/onboarding signin=0 choose=1
```

So onboarding did appear. Cause: `apiFetch` (via `refreshTokens`) calls `clearSession()`, which clears localStorage and broadcasts on a BroadcastChannel. The auth provider listens only to messages from other tabs (a BroadcastChannel does not echo to its sender), so this page's auth state kept the user as signed in. The protected route let the app through, and the profile was then "unassigned".

Fix in `frontend/src/features/auth/session/storage.ts`: `clearSession()` also dispatches a same-window event, and `subscribeToSync()` listens for it and calls the existing `onUpdate(null)`. The auth provider already handles `onUpdate(null)`.

After the fix (same sequence, `frontend/…` build of the final round; log `t16-fix3-401-urls.txt`):

```
http://localhost:4177/en/dashboard
http://localhost:4177/en/dashboard
http://localhost:4177/en/login
FINAL http://localhost:4177/en/login signin-button=1 choose-mosque=0
```

No `/onboarding` URL appears. The protected route keeps the address in `state.from`; signing in again returns to `/en/dashboard` (test (ix) checks this).

- The 401 branch in `workspace-provider.tsx` is unchanged: a 401 still sets the profile to null without the error flag, and `needsOnboarding` is false once there is no user.
- Test (ix) in `e2e/tests/profile-error.spec.ts`: asserts no visited main-frame URL contains `/onboarding`, the login page shows, and sign-in returns to the dashboard. **passed**

### Checks on the final build

- `npx tsc -b`: exit 0 after the last source change (`t16-tsc-final.log`).
- `npm run lint`: exit 0, 0 errors, 7 warnings (the same 7 as before).
- Rebuild `/tmp/t16-dist`: exit 0; `grep -rl localhost:8089` gives no output.
- Profile spec: 9 passed (`t16-profile-error-spec.log`).
- Full e2e suite, once: **44 passed, 0 failed** (`t16-e2e-full-final2.log`).
- Image of the Arabic tab bar at 390: `t16-tabbar-superadmin-ar-390.png` (shows "المسؤولون").

### Not changed

error-state.tsx, card spacing, the English and German labels (their new `aria` keys hold the same full names), and the other tests.

---

## Round 3: German tab name, mosque picker, refresh outage

### FIX 1: German tab name
- `frontend/src/i18n/locales/app-de.json`: `nav.mosqueAdminsTabAria` = "Admin: Moschee-Administratoren" (was "Moschee-Administratoren"). The visible "Admin" is now a separate word in the accessible name.

### FIX 2: mosque picker, and the audit of every `SelectTrigger`
- `frontend/src/pages/app/achievements/achievements-page.tsx`: `useId()` gives `mosquePickerId`; `FieldLabel htmlFor` and `SelectTrigger id` use it. The picker had neither before.
- Audit: `grep -rl "<SelectTrigger"` gives 15 files and 36 triggers in `frontend/src`. Each one was checked for an `aria-label`, or an `id` that a `FieldLabel htmlFor` points to:
  - `aria-label`: `components/shared/user-search-select.tsx:81`, `features/journey/pages/journey-page.tsx:50`, `features/users/components/profile-form.tsx:146`, `pages/app/goals/student-goals-page.tsx:185`, `pages/app/messages/circle-messages-page.tsx:211`, `pages/app/payments/payments-page.tsx:171`, `pages/app/reports/reports-page.tsx:137`.
  - Label connected (`htmlFor` = `id`): `features/auth/components/register-form.tsx:250` (register-role) and `:285` (register-gender); `features/circles/components/circle-form-dialog.tsx` (circle-mosque, circle-teacher, circle-level, circle-type, circle-status); `features/mosque-admins/components/mosque-admin-form-dialog.tsx` (4 triggers); `features/parent-students/components/parent-student-form-dialog.tsx` (link-student); `features/students/components/student-form-dialog.tsx` (student-mosque); `features/teachers/components/teacher-form-dialog.tsx` (teacher-mosque); `pages/app/achievements/achievements-page.tsx` (mosquePickerId, achievement-student, achievement-type); `pages/app/goals/student-goals-page.tsx` (goal-circle); `pages/app/memorization/student-memorization-page.tsx` (recitation-circle; the `GradeSelect` trigger takes its id from `grade` and `review-grade`, whose labels are at lines 424 and 473); `pages/app/payments/payments-page.tsx` (7 triggers); `pages/app/reports/reports-page.tsx` (report-type).
  - Neither: **none** after the fix. The achievements picker was the only one.
- Also checked: `achievements-page.tsx` remains the only page where the picker has no label, and it is now labelled.

### FIX 3: server outage during token refresh

**Backend statuses, read only** (`backend/src/main/java/com/darb/`):
- `services/AuthService.java:103-104`: `if (!jwtService.isTokenValid(...)) throw new UnauthorizedException("Invalid or expired refresh token");`
- `services/AuthService.java:106-107`: wrong token type, `UnauthorizedException`.
- `services/AuthService.java:113`: token not stored (rotated or unknown), `UnauthorizedException`.
- `services/AuthService.java:117-119`: `User not found` and `Account is deactivated`, both `UnauthorizedException`.
- `exceptions/GlobalExceptionHandler.java:46-48`: `UnauthorizedException` -> `HttpStatus.UNAUTHORIZED` (401).
- `controllers/v1/AuthController.java:75`: the OpenAPI text, "401 Invalid or expired refresh token".
- `exceptions/GlobalExceptionHandler.java:91-100` and `:108-115`: a body that fails validation (missing `refreshToken`) -> `HttpStatus.BAD_REQUEST` (400).
- `exceptions/GlobalExceptionHandler.java:176-179`: anything unexpected (for example a database outage) -> `HttpStatus.INTERNAL_SERVER_ERROR` (500). Transient.
- No 403 comes from the refresh endpoint. The list `[400, 401, 403]` follows your instruction; 403 is harmless here.

**Changes:**
- `frontend/src/lib/api-client.ts`: `SESSION_ENDING_REFRESH_STATUSES = [400, 401, 403]`. `refreshTokens()` returns an outcome: `refreshed`, `ended` (no refresh token, or a status in the list; only then `clearSession()`), or `transient` (status 0 for no response, an unreadable or invalid success body, or the status returned, for example 500, 502, 503, 429). A transient failure no longer clears the session. In `apiFetch` the original request then fails with `ApiError(status)` (status 0 uses the network message, 5xx the server message, other statuses the generic one), so the page's error state and retry appear.
- `frontend/src/features/auth/context/auth-provider.tsx`: `refreshSession` clears the session only when `refreshEndedSession(error)` (no refresh token, or an `ApiError` with a status in the list). Otherwise it keeps the session and arms one timer: `TRANSIENT_REFRESH_RETRY_MS = 30_000`. The timer is cleared first, so there is never more than one.
- Not changed: the `401` branch of the workspace provider and everything else accepted so far.

**Not tested:** the 30-second retry itself (the timer is not exercised in a test; the run is short). The ProactiveRefresh path through the auth provider's timer is covered only by code reading.

### Tests (added to `e2e/tests/profile-error.spec.ts`)
- (x) profile 401 and refresh 503: error page with retry, URL stays on the dashboard, no "Sign in", both tokens in localStorage. After the routes are removed, retry shows the greeting. **passes after the fix; fails on the code before the fix** (run log `t16-x-before-fix.log`: `1 failed`, `Expected: visible ... Something went wrong`; the previous code signed the user out).
- (xi) refresh request aborted: same expectations. **passes after the fix**. It also passes on the code before the fix: a refresh with no response throws a raw `TypeError`, which never reached `clearSession()`. So (xi) guards the behaviour, and the bug was only in the status-code path.
- (ix) expired session (profile and refresh 401): **still passes**.
- The profile spec has 11 tests: all pass (`t16-profile-error-spec-round3.log`).

### Checks on the final build
- `npx tsc -b`: exit 0 (`t16-tsc-round3.log`).
- `npm run lint`: 0 errors, 7 warnings, the same 7 as before (`t16-lint-round3.log`).
- Rebuild: exit 0; no `localhost:8089` in the output.
- Full e2e suite, once: **46 passed, 0 failed** (`t16-e2e-full-final3.log`).
- axe-core 4.14.1 (`/tmp/treasury.opy2sg/node_modules/axe-core/axe.min.js`), super admin, pages `/admin` and `/achievements`, languages en, ar, de, widths 390 and 1440 (12 runs, `t16-axe-results.json`):
  - **0 serious, 0 critical in all 12.**
  - At 1440 each run has one moderate violation, `region` (18 nodes). It is not serious or critical and is not in this round's scope. At 390 there are no violations at all.
  - The German tab name and the picker, which the earlier scan reported, are no longer present.

### Not changed
Everything accepted before: error-state.tsx, card spacing, the English labels, the accepted Arabic label, the other tests.
