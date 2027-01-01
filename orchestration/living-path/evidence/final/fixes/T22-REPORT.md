# T22 report: a new account never sees the previous account's data; a refresh never destroys unsaved input

Scope: N1 (cache survives account change), N2 (token refresh rebuilds the page), N5 (two tabs refresh at once).
Build: `frontend/`, `VITE_API_URL=http://localhost:18089`, output `/tmp/t22-dist`, served on port 4177.
Test stack: `http://localhost:18089` (health `UP` at every run). Nothing touched backend/ or mobile/.

## Status

| Acceptance | Result |
| --- | --- |
| a. session.spec.ts 3 times in a row | **Met**: 6 passed, 6 passed, 6 passed |
| a. whole e2e suite once, 0 failed | **Not met**: 42 passed, 12 failed (of 54). All 12 fail in one helper, `e2e/helpers/auth.ts` `loginViaUI` (line 56). See "Blocker". |
| b. r2c.js and roster part of r2b.js | **Met** against my build (outputs quoted below) |
| c. `npx tsc -b` exit 0, `npm run lint` 0 errors | **Met**: tsc exit 0; lint 0 errors, 7 warnings, none in files I changed |

## Blocker (needs a decision)

12 existing tests fail with `TimeoutError: page.waitForResponse ... /api/v1/me/profile` at `e2e/helpers/auth.ts:56`:
flows F2, F3, F4, F5, F7; onboarding x3; profile-error ix, xi; role-access-matrix mosque_admin x2.

Cause: `loginViaUI` waits for the profile response after the URL has already changed. The app now
shows the workspace skeleton until the profile is loaded, so the login page redirects only after that
response has arrived, and the listener registered afterwards never sees it. The old code redirected
earlier, before the profile request finished, which hid the race. The fix is to arm the listener
before the click. I confirmed it in a probe copy (`/tmp/t22-e2e-probe`, helper only changed): the 12
tests pass. The one failure left in that probe (F6) is a path error of the copy (`ENOENT accounts.json`
in `helpers/super-admin.ts`); F6 passed in the real tree.

`e2e/helpers/` is outside my write list, so I did not change it. Options: allow me to apply the
reordering in `e2e/helpers/auth.ts` (about 10 lines), or apply it yourself. The new spec does not depend
on it: `session.spec.ts` arms the listener before its click.

## Changed files and reasons

| File | Change |
| --- | --- |
| `frontend/src/lib/api-client.ts` | Single refresh path `refreshSessionTokens()`: runs under `navigator.locks.request("darb.refresh")` (plain call without Web Locks); inside the lock it re-reads the stored refresh token and uses the stored session if it changed (`reused`, no request). A response whose token was replaced while in flight is neither used nor judged (a 401 cannot end the new session). 400/401/403 still end the session, other failures keep it. Per-token in-flight dedupe. Requests carry an account-scoped `AbortSignal` (`abortAccountRequests()`); refresh requests do not. `refreshFailureError()` shared. |
| `frontend/src/lib/query-client.ts` | `enterAccount(userId)`: aborts the previous account's requests, `cancelQueries()`, `clear()`. Called only when the account changes. |
| `frontend/src/features/auth/context/auth-provider.tsx` | All user changes go through `adoptUser()`: calls `enterAccount` before `setUser`, so the cache is empty before the new user renders. Bumps `accountGeneration` when an account is left (A to B, or A to none). Login, refresh, logout, expiry, and the BroadcastChannel sync all use it. Exposes `accountGeneration`. |
| `frontend/src/features/auth/api/auth-api.ts` | `refresh()` now calls `refreshSessionTokens()` (the same path as `apiFetch`), instead of its own request. |
| `frontend/src/features/workspace/context/workspace-provider.tsx` | Profile keyed by `userId|role`, not the user object. A token refresh changes nothing. The profile is stored with its key and shown only for the current key; a change of key clears it. Skeleton only while nothing is loaded for this key (or during an explicit retry with no profile shown). Out-of-date answers are dropped. `refreshProfile()` still works and keeps a loaded page mounted. |
| `frontend/src/App.tsx` | `AccountRouter`: `RouterProvider` keyed by `accountGeneration`, so pages of the previous account are rebuilt (matters for a second tab). |
| `e2e/tests/session.spec.ts` (new) | S1 to S5 (six tests, see below). No fixed waits; logins arm the profile listener before the click. |
| `fixes/r2-run/` (new) | Copies of `r2b.js` and `r2c.js` and a `common.js` copy that takes the port from `DARB_W` (default 4177) and writes to this folder. Changes: the r2b sign-in wait also accepts `circles` (teachers land on `/en/circles`, which the script's regex did not allow). Logic otherwise unchanged. The critic's files were not touched. |
| `fixes/logs/` (new) | Run logs quoted below (checked: no JWT-like strings). |

`app-layout.tsx` was not changed: with the profile semantics above it needed no change.

## Results

### Before (unchanged code)

- **My session.spec run against the pre-fix build** (`fixes/logs/t22-baseline-session2.log`): 6 of 6 failed.
  - S1, S2, S3: after sign-out and sign-in, the previous account's student is still on screen while the new
    account's list is held (`expect(...getByText(studentA)).toHaveCount(0)` fails). In the first run, without
    holding the list, the new account's student never appeared: the old query cache (30 s stale time) was reused.
  - S4a, S4b: after the token refresh, `Marked 3 of 3 · unsaved: 3` is no longer visible (marks lost).
  - S5: cycle 1 `refreshRequests` 2 (expected 1).
- **Critic's recorded results** (REPORT.md, Round 2; I did not re-run them because the critic's build on
  port 4173 is no longer running and I had no copy of the old build):
  - r2c: `sees mosque A student Sophie Whitaker true | new students requests 0`
  - r2b roster: `after token refresh Marked 0 of 8 · unsaved: 0 refresh 200` (from `before Marked 8 of 8 · unsaved: 8`)
  - r2b tabs: `refresh statuses 200,500`

### After (my build)

Session spec, three runs in a row (`fixes/logs/t22-fixed-session-run{1,2,3}.log`): `6 passed (18.3s)`, `6 passed (23.9s)`, `6 passed (31.2s)`.

r2c (`fixes/r2-run/r2c-after.txt`):
```
admin.a sees Sophie Whitaker true requests 2
admin.b (other mosque), same tab: /en/students | sees mosque A student Sophie Whitaker false | new students requests 1
```

r2b roster (`fixes/r2-run/r2b-roster-after.txt`):
```
before Marked 8 of 8 · unsaved: 8
after token refresh Marked 8 of 8 · unsaved: 8 refresh 200
```

r2b tabs, extra (`fixes/r2-run/r2b-tabs-after.txt`): five cycles, each `refresh statuses 200`, both tabs stay signed in.

Full e2e suite (`fixes/logs/t22-full-suite.log`): `12 failed`, `42 passed (5.7m)`. The six session tests
all pass in it. Failing tests: the 12 listed in the blocker section.

Probe (`fixes/logs/t22-probe-run.log`): with the helper fix in a copy, the 12 pass (see blocker).

tsc and lint (`fixes/logs/t22-tsc.log`, `t22-lint.log`): `tsc -b` exit 0; lint 0 errors, 7 warnings in
files I did not change (mosques, achievements, messages, notifications, payments).

Build: `VITE_API_URL=http://localhost:18089`; `grep -rl "localhost:8089" /tmp/t22-dist` returns nothing.

## The six S tests

- S1 admin A, students, sign-out (menu), admin B signs in on the same page: A's student absent while B's list loads; B's student visible. The page instance is marked, so the check also shows there was no reload.
- S2 same after the session expires: refresh refused 401 through the fake clock, the page goes to login, B signs in.
- S3 two tabs: tab 1 signs out and B signs in; tab 2 on Students shows no A data while B's list loads.
- S4a three marks, token refresh (fake clock): marks remain, page not rebuilt (window mark still set).
- S4b the same, but the marking tab's own refresh is aborted, so the rotation comes from tab 2.
- S5 two tabs, three cycles: exactly one refresh request per cycle; both stay signed in. Waits on a lock-idle check and a round trip to both tabs, not on time.

## Values that survive an account change

| Value | Where | Handling |
| --- | --- | --- |
| `darb.accessToken`, `darb.refreshToken`, `darb.user` | localStorage | Cleared on sign-out and expiry; replaced on sign-in (unchanged) |
| Query cache (TanStack) | memory | **Cleared** before the new account renders (`enterAccount`) |
| Running requests of the previous account | memory | **Aborted** (`abortAccountRequests`, `cancelQueries`); a refresh started before the switch is not aborted, but its answer is discarded if the token was replaced |
| Workspace profile (`profileId`, `mosqueId`, `membershipStatus`, ...) | React state | **Keyed** by account and role; never shown for another key |
| Mounted pages of the previous account | React tree | **Rebuilt** (`RouterProvider` keyed by `accountGeneration`) |
| In-flight refresh (`refreshInFlight`, was one module variable) | module | Now keyed by the token it started with |
| Refresh and expiry timers | auth provider | Cleared on sign-out and sign-in; reset on sync (unchanged logic) |
| `darb-locale` | localStorage (`i18n/index.ts`) | **Left** (language, as instructed) |
| `darb.joinIntent` | sessionStorage (`lib/navigation/post-auth.ts`) | **Left** (join intent, as instructed) |
| `darb.journey.seen.<studentId>` | localStorage (`features/journey/hooks/use-celebration.ts`) | **Left**. Keyed by student, not by account; it holds "celebration already shown" flags, not data. A second account on the same browser that can see that student inherits the flag. Impact not measured. |
| `darb-living-path-arrived` | sessionStorage (`components/living-path/engine/three/Director.tsx`) | **Left**: arrival-animation flag, no data |
| Module caches: `worlds.ts`, `countries.ts`, `timezones.ts`, treasury engine, WebGL flags | memory | Left: not account data (read only) |
| BroadcastChannel `darb:auth` | browser | Transport only; carries the session |

## Unproven

- Browsers other than Chromium; the fallback path without `navigator.locks` is not tested (code path exists, no test disables it).
- Real token expiry, laptop sleep, throttled background tabs: the tests use Playwright's fake clock.
- Pages that call `fetch` directly (not through `apiFetch` or react-query) are not aborted on account change; they rely on the page rebuild and the key checks. Not tested.
- Browser HTTP cache keeping authenticated responses: not checked (response headers not read).
- The 30-second transient retry and the 400/401/403 policy: code kept as it was, not tested separately.
- "Before" numbers for r2c and the roster come from the critic's record, not from a run by me.
- Mobile app and backend: not changed, not checked.
- Whether the remaining 12 failures disappear in the real tree once the helper is fixed: proven only in the probe copy.

## Notes on the working tree

- The Playwright runs changed two tracked files and created one untracked folder under `e2e/`: `e2e/playwright-report/index.html` (M), `e2e/test-results/.last-run.json` (M), and `e2e/test-results/flows-Redesigned-flows-F2-...-chromium/` (untracked). These are run artifacts. I did not restore them, because git restore is off-limits here.
- The diffs of the six frontend files against HEAD include uncommitted work from before this task. I did not author that work; I built on it.
- The probe copy is in `/tmp/t22-e2e-probe`, outside the repo.
- No graphify update was run (the card says the graph has no data for this worktree; the one query attempted returned "graph file not found").

## Addendum: helper race fixed, suite run twice

Changes since the previous section:

- `e2e/helpers/auth.ts`, `loginViaUI` only: the `/api/v1/me/profile` wait (200 or 404, now 30 s) is created before the click on Sign in, handled with a no-op catch so a failing click leaves no unhandled rejection, then awaited after the URL change. Nothing else in the helper changed.
- Profile 500 and 401 tests: profile-error vii and viii sign in by hand with the 500 route already set and never call the wait. Tests i to xi call `loginViaUI` before installing their 401 or 500 route, so the wait sees the real 200. No expectation was changed.
- Search of `e2e/helpers` and `e2e/tests` for a wait awaited after the action that triggers it:
  - `helpers/auth.ts:56`: the real case, fixed above.
  - `tests/join-redirect.spec.ts:81`: the same case, left unchanged (outside the allowed change). It failed in run 1 (below) and passed in run 2.
  - All `flows.spec.ts` waits (lines 36, 68, 78, 104, 141, 159, 296) and `session.spec.ts:64` arm their listener before the click: not the pattern.
- Cleanup: deleted the 12 untracked folders under `e2e/test-results/` that the earlier failing run had written (names listed in `git status`), and restored `e2e/playwright-report/index.html` and `e2e/test-results/.last-run.json` from `git show HEAD:<path>`. `git status` shows nothing under `e2e/test-results` or `e2e/playwright-report` now.
- Runs: `--reporter=list --output=/tmp/t22-results`, build unchanged (`/tmp/t22-dist`), server on 4177 (PID 814972 at the time), backend `UP`.

Results:

- `npx tsc --noEmit` in `e2e`: exit 0.
- Full suite, run 1 (`/tmp/t22-suite-run1.log`): `1 failed`, `53 passed (3.1m)`. The failure: `tests/join-redirect.spec.ts:61` "after login, join intent pre-fills onboarding invite code", `TimeoutError: page.waitForResponse ... /api/v1/me/profile` at `join-redirect.spec.ts:81`. This is the awaited-after-click race listed above, not a different cause.
- Full suite, run 2 (`/tmp/t22-suite-run2.log`): `54 passed (3.4m)`, exit 0.

Status against the requirement "0 failed in both runs": **not met**. Run 1 had one failure, from the race in `join-redirect.spec.ts:81`. The same fix (arm the listener before the click) in that test would remove it; I have not applied it because it is outside the change I was allowed to make. The product code is unchanged since the previous section.

## Addendum 2: join-redirect wait

- `e2e/tests/join-redirect.spec.ts` ("after login, join intent pre-fills onboarding invite code"): the `/api/v1/me/profile` wait (200 or 404, 30 s) is created before the click on Sign in, handled with a no-op catch, then awaited after the URL change. Expectations unchanged. No product code changed.
- Cause check on the unchanged file: `--repeat-each=10` on that test alone gave 10 passed, 0 failed (`/tmp/t22-jr-before.log`). The race did not reproduce in isolation. Run 1 of the previous section failed once inside a full-suite run, and the cause there is the one in the addendum above; no isolated run reproduced it, so the cause is not proven by a failing repro.
- After the change: `--repeat-each=20` on the same test gave 20 passed, 0 failed (`/tmp/t22-jr-after.log`).
- Full suite, two runs in a row, same build, `--reporter=list --output=/tmp/t22-results`: run 1 `54 passed (2.9m)`, run 2 `54 passed (2.8m)` (`/tmp/t22-suite2-run1.log`, `/tmp/t22-suite2-run2.log`).
- `npx tsc --noEmit` in `e2e`: exit 0. `git status` shows nothing under `e2e/test-results` or `e2e/playwright-report`.

## Addendum 3: P1, a write that got 401 is repeated for another account

Change (only `frontend/src/lib/api-client.ts`, `apiFetch`):
- The user id is read in the same synchronous step as the access token (`startedUserId`), so both come from one stored session. The first send happens synchronously after that read.
- Before the repeat after a `refreshed` or `reused` outcome, the user id of the session after the refresh and the stored user id are compared with `startedUserId`. If either differs, or there is none, nothing is sent and the call rejects with an `AbortError` DOMException, as an aborted request of the old account does. No error toast appears for the new account.
- Helpers added: `storedUserId()`, `accountChangedError()`; `getStoredUser` imported.

Test S6 (`e2e/tests/session.spec.ts`), following r3a.js: A's world PUT gets 401; the refresh is held; a second tab signs A out and B in; the refresh is released.
- Expected: PUTs sent by A only; B's world unchanged (VALLEY). No fixed waits (`expect.poll`, lock-idle check, round trips).
- Before the change: fails at `expect(sentBy).toEqual(["A"])`, received `["A", "B"]` (`/tmp/t22-s6-before.log`).
- After the change: passes (`/tmp/t22-s6-after.log`).

r3a.js against the build (`fixes/r2-run/r3a-after.txt`):
```
second tab signs in while the refresh is slow | PUTs sent with token of [ '75a63f19' ] | A userId 75a63f19 B 482664a8 | world A VALLEY world B VALLEY
B already stored, this tab not yet told | PUTs sent with token of [ '75a63f19' ] | A userId 75a63f19 B 482664a8 | world A VALLEY world B VALLEY
```
Only A's token is sent, and B's world stays VALLEY in both variants. The write of A is not stored, which is the behaviour of an aborted request of the old account.

Results:
- `session.spec.ts` three times in a row: run 1 `7 passed (22.3s)`; run 2 `6 passed, 1 failed (21.1s)`; run 3 `7 passed (22.4s)`.
  - The failure in run 2 is S5 (cycle 1: `refreshRequests` 2, expected 1), the N5 test from earlier. It was not reproduced afterwards: `--repeat-each=10` on S5 gave 10 passed. In earlier runs of this work S5 passed in 3 session runs and in 2 full-suite runs.
  - Cause: not established. One possible mechanism, not tested: a timer in the second tab fires after the first tab has rotated the token, reads the new token, and refreshes again. That would be a redundant refresh, not a 500 or sign-out. Since S5 did not fail on the product change alone, I have not changed S5 or the refresh code.
- Full suite once (`/tmp/t22-suite3.log`, `--reporter=list --output=/tmp/t22-results`): `55 passed (2.8m)`, exit 0.
- `npx tsc -b` (frontend): exit 0. `npm run lint`: 0 errors, 7 warnings in files not changed (`/tmp/t22-lint3.log`).
- `git status` shows nothing under `e2e/test-results` or `e2e/playwright-report`.

## Addendum 4: S5 flake, timer token (not fixed; cause not this one)

Change (only `frontend/src/features/auth/context/auth-provider.tsx`; `auth-api.ts` needed no change, `refreshApi` already takes the token):
- `scheduleProactiveRefresh` reads the stored refresh token when it schedules the timer and passes it to `refreshSession(startToken)`.
- `refreshSession(startToken?)` uses `startToken ?? getRefreshToken()` as the attempt token (same as before when no token is given), and the transient 30 s retry passes the token of the failed attempt.
- Unchanged: sign-out, the ended path, account change, S5 expectations (still exactly one request per cycle, no retries).

Results:
- S5 `--repeat-each=50` before the change (`/tmp/t22-s5-before50.log`): 48 passed, 2 failed (`refreshRequests` 2 in a cycle).
- S5 `--repeat-each=50` after the change (`/tmp/t22-s5-after50.log`): 49 passed, 1 failed (`refreshRequests` 2). Expected 50 passed: **not met**.
- `session.spec.ts`, three runs: run 1 `7 passed`, run 2 `7 passed`, run 3 `6 passed, 1 failed` (S5, `refreshRequests` 2). Expected three passes: **not met**.
- Full suite once (`/tmp/t22-suite4.log`, `--reporter=list --output=/tmp/t22-results`): `55 passed (2.8m)`.
- `npx tsc -b`: exit 0 (`/tmp/t22-tsc4.log`). `npm run lint`: 0 errors, 7 warnings in untouched files (`/tmp/t22-lint4.log`).

Evidence against the likely cause in the brief:
- Diagnostic copy in `/tmp/t22-s5diag` (not in the repo): the test's context listener records, per refresh request, the tab and whether the request's token equals the token stored before the cycle. Two runs of 50 gave 4 failures each. In every failing cycle, **both** requests carried the token from before the cycle (`sentTokenEqualsBeforeCycle=true` for tab 1 and tab 2). No failing cycle sent the rotated token, so a timer holding a stale or new token is not the cause.
- Response statuses in the same failing cycles: tab 1's request returned `200`; tab 2's request, sent about 20 ms later, was still sent with the old token and returned `401`. So tab 2 passed the check inside the lock while storage still held the old token. Either tab 2 did not wait for tab 1's lock, or tab 1's rotated token was not yet in storage when the lock was released. `sendRefresh` writes the token after reading the body, inside the lock, so the second reading is the one to test.
- Not established: which of those two it is. The next step would be an in-page probe of `navigator.locks` grant order and `localStorage` at the moment each refresh starts, in a copy; I have not done it.

Status: the P1 change (Addendum 3) is unaffected. The timer change above does not remove the flake and I have kept it only because it matches the brief; it should be reviewed before it is accepted or reverted. No waits were added. No commit.
