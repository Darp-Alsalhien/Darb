# T23 report: token refresh across tabs (S5 flake)

Worktree: `/var/lib/t3-code/worktrees/Darb/t3-1b34d669-bce13f12653a3d62`. No commit, stash, checkout, restore, reset or clean was run. Test API: `http://localhost:18089` only. Ports 8089, 8090, 8091, 15432 were never contacted. Tokens were never printed; logs show only 32-bit FNV-1a fingerprints of tokens.

## Summary

- Step 1 (cause): **confirmed for the stale-read case**, with evidence below. A second failure shape was also found (a tab sends a token another tab had just issued). Both are now handled.
- Step 2 (fix): part A (revert Addendum 4), part B (rotation markers, checked inside the lock), part C (bounded wait before a refusal ends the session), part D (fallback without Web Locks or `crypto.subtle`). **One addition beyond the card**: a second marker, `darb.issued.<sha256(new token)>`, which the card did not ask for (reason below).
- S5 `--repeat-each=100` on the final code: **100 passed**. On the card's proposed design without the issued marker: 97 passed, 3 failed, all `refreshRequests 2` (no sign-out).
- Deviations from the card: the checks ran on port **4177**, not 4178 (CORS, see below), and the full suite was run with `--reporter=list` (this overrides the config's HTML reporter), output to `/tmp/t23-results`.

## Step 1: cause, with evidence

Probe code is under `/tmp/t23-probe/` (not in the repo). An init script wraps `Storage.getItem/setItem` for the refresh key, `navigator.locks.request`, `fetch` to the refresh path, and `BroadcastChannel` message arrival. Timestamps are `performance.timeOrigin + performance.now()`, shared by both tabs.

1. Real clock, no fake clock (`tests/probe.spec.ts`, 60 cycles, both tabs forced into refresh together): 0 failing cycles. In this trigger, tab 2 always reused. The lock handoffs were fast enough that no stale read was seen. This trigger is not the S5 trigger.

2. S5 itself, instrumented (`tests/s5-probe.spec.ts`, copy of S5 with the probe init; S5 unchanged), against the code before my change: `s5-run60.log`, 60 runs, **3 failed**. Failure 3 is the clean case (timeline in ms, from the fake clock, relative to the first event of the test):

   ```
   +900786.00ms tab1 write  fp=NEW            (tab 1 stores the rotated token)
   +900786.00ms tab1 lock-rel                 (tab 1 releases the refresh lock)
   +900749.00ms tab2 lock-req                 (tab 2 queued while tab 1 held it)
   +900841.00ms tab2 lock-got                 (granted 55 ms after release)
   +900843.00ms tab2 read   fp=OLD            (storage still shows the old token)
   +900844.00ms tab2 fetch-start fp=OLD       (tab 2 sends the used token)
   +900845.00ms tab2 bc-msg SESSION_UPDATED   (cross-tab message arrives after the grant)
   +900852.00ms tab2 poll-change fp=NEW       (storage finally shows the new token)
   +900915.00ms tab2 fetch-end status=401
   ```
   Tab 2's `stillCurrent()` check after the 401 saw the new token, so tab 2 did not clear the session. The failure was a second request with a used token, not a sign-out.

   The stale window across tabs was also measured directly: tab 1 still read the old token 21 ms after tab 2 wrote the new one (old-code run `run2-verbose.log`, cycle 2). In failure 3 the gap was 56–66 ms.

3. Two more failures in the same 60 runs (failures 1 and 2) are a different shape: tab 2's timer reads the token tab 1 has *just* written (`fp` = NEW), passes the in-lock check, and sends it. Example: tab 1 writes `1a3d652f` at 902405, and tab 2 reads `1a3d652f` at 902439 and sends it at 902440 (status 200). This is not a stale read; it is an extra refresh with a valid token, which the S5 assertion (one request per cycle) also counts as a failure.

Conclusion on the card's hypothesis: **supported**. Another tab's localStorage write can be invisible to a tab that already holds the lock, for tens of milliseconds (measured 21–66 ms). Because the lock is the only thing ordering the two tabs, tab 2 can send a used token. The probe did not show the lag in every cycle, so the rate is low (about 3 in 60 in the old code).

## Step 2: the change

Files changed: `frontend/src/lib/api-client.ts`, `frontend/src/features/auth/context/auth-provider.tsx`, `e2e/tests/session.spec.ts`. `storage.ts` was not changed.

- **A. auth-provider.tsx, Addendum 4 reverted by hand** (4 spots): the ref type is `() => Promise<boolean>` again; the timer calls `refreshSessionRef.current()` with no captured token; `refreshSession` takes no parameter and calls `refreshApi()`; the transient retry calls `refreshSessionRef.current()`. Other uncommitted work in the file is unchanged.
- **B. rotation marker** (`api-client.ts`): after a successful rotation, before the refresh lock is released, the tab requests `darb.rotated.<sha256 hex of the OLD token>` and holds it 10 s without blocking anything. Inside the lock, before sending, `navigator.locks.query()` is checked. If the ROTATED marker for the start token is held, the tab does not send; it waits up to 2 s for storage to show another token, then returns `reused`, or `transient` if the wait runs out.
- **B2 (beyond the card): `darb.issued.<sha256 hex of the NEW token>`**, held the same way. If the ISSUED marker for the start token is held, the tab returns `reused` without sending. Reason: failure 1 and 2 above. The card's ROTATED marker does not cover a tab that starts with the new token. Why this is safe: the stored session is fresh (issued within 10 s), so no request is needed; a 401 inside that window is retried once with the fresh access token.
- **C. safety net**: when the server refuses a refresh (400/401/403) and the stored token is still the sent one, the tab waits up to 500 ms (50 ms polls) for the stored token to change. If it changes, the outcome is `reused`; otherwise the session ends as before.
- **D.** Without `navigator.locks`, `query`/`request`, or `crypto.subtle.digest`, the marker functions do nothing, so the behaviour is the old one plus C. No token is logged.
- Not changed: the account check before a repeated request (S6), the abort on account change, the session kept during an outage, unsaved marks at refresh, S5's expectations.
- Simpler alternative considered: capturing the token at timer-scheduling time (Addendum 4 style) does not help, because it does not stop a stale read inside the lock. The markers check the lock manager's state instead of localStorage, so they do not depend on storage visibility. Rejected the "timer captures the token" idea for that reason.

S7 (new) in `session.spec.ts`: tab 1's refresh is aborted; tab 2's refresh gets a 401 and, 100 ms later, the test writes a newer token pair (from `loginUser`) into tab 2's storage. Both tabs must stay signed in.

S8: **not added**. The existing S2 already covers "the refresh is refused, no new token, the session ends and the login page shows" (route 401 for all refreshes, then the login page is expected).

## Checks (each with command and result line)

Build: `VITE_API_URL=http://localhost:18089 npx vite build --outDir /tmp/t23-dist --emptyOutDir` (exit 0).
Also built `/tmp/t23-dist-noC` from a copy in `/tmp/t23-noC` with `REFUSAL_CATCH_UP_MS = 0` (the safety net off), to check that S7 needs C.

- `grep -rl "localhost:8089" /tmp/t23-dist /tmp/t23-dist-noC`: no output (both builds).
- S5 `--repeat-each=100` (`--grep "S5 two tabs"`, final code): `100 passed (3.0m)` (`/tmp/t23-probe/s5-x100-b.log`).
- S5 `--repeat-each=100` before B2 (card's design, `/tmp/t23-probe/s5-x100.log`): `97 passed, 3 failed`, all `refreshRequests 2`.
- S7 `--repeat-each=10` with C: `10 passed (19.7s)` (`s7-final.log`).
- S7 `--repeat-each=3` without C (`/tmp/t23-dist-noC`, port 4176): `3 failed`, each with `Received string: "http://localhost:4176/en/login"` (`s7-noC-final.log`). Required: S7 fails without C.
- `session.spec.ts` three times: `8 passed (24.2s)`, `8 passed (22.8s)`, `8 passed (24.3s)` (`session-run1..3.log`).
- Whole suite once: `API_URL=http://localhost:18089 BASE_URL=http://localhost:4177 npx playwright test --reporter=list --output=/tmp/t23-results`: `56 passed (2.9m)` (`full-suite.log`).
- `npx tsc -b`: exit 0 (`/tmp/t23-probe/tsc2.log`).
- `npm run lint` (frontend): `✖ 7 problems (0 errors, 7 warnings)` (`lint.log`), the 7 known warnings.

## Deviations and environment

- **Port 4178 was not used.** The test API's `CORS_ALLOWED_ORIGINS` (in `orchestration/living-path/stack/compose.yml`) does not include 4178: the preflight from `http://localhost:4178` returned 403 with no `Access-Control-Allow-Origin`. The allowed origins are 3000, 4173, 4175, 4176, 4177, 5555. I used 4177 (free at the time, allowed) for the checks and 4176 for the no-C build. Both were started by me and stopped by PID (973471/973470/973454 and 1008690/1008689/1008635). The manager's 4173 was not touched. The card's 4178 checks would all fail on CORS, so the card's port should be changed to 4177 (or the stack's CORS list extended, which is outside my allowed files).
- The graph query (`graphify query`) returned unrelated extension files: no data for this worktree, so no graph update was run (per the brief).
- Instrumented S5 copies and the probe live in `/tmp/t23-probe/` (`tests/probe.spec.ts`, `tests/s5-probe.spec.ts`, `probe-init.ts`, `playwright.config.ts`).

## What is not proven

- The final code passed 100 of 100 S5 runs once, and the full suite once. That is not proof of zero flakiness; the previous design failed 3 of 100.
- The second failure shape (tab 2 sends a token tab 1 has just issued) is supported by two old-code timelines (failures 1 and 2) and is the reason for B2, but B2 was not re-tested under instrumentation, since the instrumented S5 run against the new code passed 80 of 80 and did not produce a failure to examine.
- The stale-read window was measured at 21 ms and 56–66 ms; the cause of the variation is not known.
- Only Chromium was run (the config's single project).
- B2 relies on the ISSUED marker being held for at most 10 s; a real 401 from the server within that window is retried once with the fresh session, but this path was not tested.
- The real-clock probe (60 cycles) did not reproduce the failure; only the fake-clock S5 did.
