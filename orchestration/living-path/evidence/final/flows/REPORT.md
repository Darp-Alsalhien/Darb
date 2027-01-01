# T12a: seven user flows and the e2e suite

Result: the suite passes 35 of 35 in two back-to-back runs with no change in between (`run-1.txt`, `run-2.txt`: 0 failed, 0 skipped). F1 to F7 are all in the list output. Build: `frontend` against `http://localhost:18089`, served from `/tmp/t12a-dist` on port 4173.

## Flows

| Flow | Result | Observed | Location |
| --- | --- | --- | --- |
| F1 | pass | Student picked "Sky of Stars", reloaded, the radio is still checked; "Lantern Valley" is not | tests/flows.spec.ts:27 (click :41) |
| F2 | pass | Student logged surah 78, ayat 1 to 8. Teacher graded it "Excellent" from the dashboard. Week points went from 0 to 20 (10 + 2 × 5) | tests/flows.spec.ts:51 (asserts :89-90) |
| F3 | pass | Parent sent "Well done"; the child's dashboard showed "Well done" and "From <parent name>" | tests/flows.spec.ts:93 (assert :114) |
| F4 | pass | Parent sent an excuse (reason "Sick") for an ABSENT record. Parent sees "Excused" and "Reason: Sick". Teacher's roster shows "Excuse sent by the family, waiting for you" with Excused pressed | tests/flows.spec.ts:118 (asserts :148-154) |
| F5 | pass | Teacher saved Present / Late / Absent for three students. "Attendance saved. Records: 3". After reload the three pressed buttons are the same | tests/flows.spec.ts:159 (asserts :185-192) |
| F6 | pass | Super admin changed one record (Present to Absent) with an Arabic reason. One reason dialog opened, one PUT was sent, and its body has `auditReason` equal to the Arabic text. After reload Absent is still pressed | tests/flows.spec.ts:197 (asserts :250-262) |
| F7 | pass | Student's first visit showed nothing. After the teacher graded a recitation, "New badge: Echo of light" appeared. After a reload it was gone | tests/flows.spec.ts:266 (asserts :277, :293, :297) |

Each test creates its own mosque, admin, teacher, circle, students and parent through the API. F6's super admin is the one account the test stack seeds (a super admin cannot be created through the API). Its credentials come from the stack's git-ignored `accounts.json` and are never printed.

## Step 4: changes to the old suite and the join-link fix

The old suite was repaired by the earlier worker. Each changed expectation:

- `onboarding.spec.ts` ×4 and `roles.spec.ts` ×1, and `role-access-matrix.spec.ts` (mosque admin): heading "Mosque command center" → "Welcome to your mosque". The old string is not in `app-en.json`; the current admin title is `admin.title` = "Welcome to your mosque". The new value is right.
- `role-access-matrix.spec.ts` (student): heading "Dashboard" → `/^As-salamu alaykum, E2E/`. The student dashboard greets with `journey.greeting`; the new regex matches that greeting.
- `helpers/auth.ts` `waitForAssignedProfile`: `sessionStorage` → `localStorage` for `darb.accessToken`. `features/auth/session/storage.ts` stores the token in `localStorage`, so the new read is right.
- `roles.spec.ts` logout: clears `localStorage` and `sessionStorage`. Tokens are in `localStorage`, so clearing only `sessionStorage` left the user signed in.
- `helpers/auth.ts` `assertRouteAccess` heading type: `string` → `string | RegExp`. Needed for the regex above; type only.
- `helpers/api.ts` base URL: fallback chain ending at `localhost:8089` → `API_URL` from `helpers/env.ts`, which is required and refuses live ports. Right: `api-client.ts` also falls back to 8089 without `VITE_API_URL`, so the old fallback could reach the live site.
- `onboarding.spec.ts` join call: its own `apiBase` fallback → the same `API_URL`. Same reason.
- Five specs import `test` from `helpers/test.ts` instead of `@playwright/test`. The import adds the live-port check; the test bodies are unchanged.

Join link (`frontend/src/features/mosques/components/member-onboarding.tsx`): `intent.role === role` → `intent.role.toUpperCase() === role`. The link carries `role=teacher` (lowercase). `saveJoinIntent` stores the value as it came from the URL, and the form passes `role` as `TEACHER` or `STUDENT`. The old equality never matched, so the invite code was never pre-filled. The new comparison matches, and `join-redirect.spec.ts` (which asserts the pre-fill) passes.

## Product defects

### Fixed

1. **Teachers could not save new attendance.** File: `frontend/src/features/attendance/hooks/use-attendance.ts`. Cause: the roster's create call (`circle-attendance-page.tsx:149`) does not send `scheduledStart`. The database column `attendance.scheduled_start` is NOT NULL (`backend/src/main/resources/db/migration/V1__initial_schema.sql:121`), and the service passes the missing value through (`AttendanceService.java:105`). The API returned 400 "Invalid request data" (`GlobalExceptionHandler.java:163`). The test stack's log shows `null value in column "scheduled_start" of relation "attendance" violates not-null constraint` (SQLState 23502). Fix: when the body has no start time, take the circle's `startTime` (the query cache entry the page already uses). `circle-attendance-page.tsx` contains `auditReason`, so I did not edit it.

### Left

2. **Backend turns a missing start time into a generic 400.** Steps: POST `/api/v1/attendance` without `scheduledStart`. Expected: the service defaults the value from the circle, or returns a 400 that names the field. Actual: 400 "Invalid request data" from the integrity-violation handler. `AttendanceCreateRequest.java:35` makes the field optional while the column is NOT NULL. The backend is outside my scope, so it is not changed. The web fix above covers the UI only.

3. **Picker briefly shows the old world after a click (not confirmed visible).** Steps: click "Sky of Stars" on My path. Expected: the choice shows at once and stays. Observed: in 2 of 4 F1 runs, Playwright's `check()` reported that the radio did not change state right after the click; the snapshot later showed it checked. I tried moving the optimistic update ahead of `cancelQueries` in `features/journey/hooks/use-journey.ts`; that did not remove it, so I reverted it. F1 now uses `click()` and a retrying `toBeChecked()`. Whether a user sees the gap is unproven.

## Unproven

- Only Chromium, desktop, locale `en`. Arabic/RTL and German are not covered by the flows.
- Two full runs on one build. Flake rate is not established beyond that, and F1 was flaky before its change.
- F7 checks the ceremony as a status message. The 3D and burst animation is not checked.
- F2 expects exactly +20 because the student has no attendance record in that test. Attendance also earns points (PRESENT = 10, `JourneyScoring.java:63`), so any attendance added to that test would change the expected number.
- F6 uses the seeded super admin, not a test-created one.

## Request summary (from `REQUEST_LOG` of each run)

| Run | localhost:4173 | localhost:18089 | fonts.gstatic.com | fonts.googleapis.com | live ports 8089/8090/8091/15432 |
| --- | --- | --- | --- | --- | --- |
| run-1 | 3369 | 290 | 150 | 84 | 0 |
| run-2 | 3346 | 290 | 150 | 84 | 0 |

The earlier run of the old suite (`run-old.txt`) made 1818 requests to 4173, 143 to 18089, and none to a live port. The Google Fonts requests are the app's own font loads; they are not live ports.

## Commands and results

- `VITE_API_URL=http://localhost:18089 nice -n 10 npx vite build --outDir /tmp/t12a-dist --emptyOutDir`: exit 0. `grep -rl "localhost:8089" /tmp/t12a-dist`: no output (last build).
- `npx vite preview --outDir /tmp/t12a-dist --port 4173 --strictPort`: see "Preview" below.
- `API_URL=http://localhost:18089 BASE_URL=http://localhost:4173 npx playwright test`: old suite 28 of 28 (`run-old.txt`). Final: 35 of 35, twice (`run-1.txt`, `run-2.txt`).
- `npx tsc --noEmit` in `e2e`: exit 0.
- `npx tsc -b` in `frontend`: exit 0 (final state).
- `npm run lint` in `frontend`: exit 0, 0 errors, 7 warnings (none in files I changed).

Preview: the recorded PID was from `npx`, which exited, so the server that ran the tests is PID 269045 (`vite preview`). Later restarts failed with "Port 4173 is already in use", so that one server served every run. It reads `/tmp/t12a-dist` on each request, and its JS hash matched the final build. Stopped by PID 269045; port 4173 is closed.

Graphify: the graph returned nothing for this worktree (one query run, as the shared rules say). I did not run `graphify update`.

## Changed files

- `e2e/helpers/api.ts`: `request` exported.
- `e2e/helpers/test.ts`: live-port attempts now fail the test (previously only aborted).
- `e2e/helpers/flows.ts` (new): API fixtures, sign-in helper, week-points reader.
- `e2e/helpers/super-admin.ts` (new): credentials for the seeded super admin.
- `e2e/tests/flows.spec.ts` (new): F1 to F7.
- `frontend/src/features/attendance/hooks/use-attendance.ts`: start-time fix.
- `orchestration/living-path/evidence/final/flows/`: `run-old.txt`, `run-1.txt`, `run-2.txt`, `REPORT.md`.
