# Final critic report, round 1 (2027-01-01)

Verdict: 1 blocker, 5 improvements. No cross-child read and no way for a student to gain points was found.
Scripts (no credentials inside; they read accounts.json) and screenshots are in this folder.

## 1. BLOCKER: a student can rewrite the teacher's attendance record and remove the parent's absence alert
- Where: `POST /api/v1/attendance/{id}/excuse`, `AttendanceController.java:205` (`hasAnyRole('STUDENT','PARENT')`), `AttendanceService.java:164-176` (sets EXCUSED whatever the current status).
- Proof (game.py, new test student):
  - `student self-excuses own ABSENT 200` -> record `{'status':'EXCUSED','excuseSelfSubmitted':True}`
  - `student "excuses" a PRESENT record 200` -> points 20 -> 10, sessions attended 2 -> 1, record `EXCUSED`.
  - enc.py: the student reads their own `parentInviteCode`, registers a "parent" and joins (201), so restricting the role alone can be bypassed for the ABSENT case.
- Effect: wrong data and an authorization hole. The parent's "needs attention" list counts only ABSENT (`features/family/components/attention.tsx`), and the parent web view shows plain "Excused", so a child can hide an absence. The web UI gives students no such button (API only). The endpoint existed before this work; parent tracking now relies on it.
- Solution: allow the excuse only when the current status is ABSENT (409 otherwise); make it PARENT only (the student web UI offers none; check the mobile student screens before removing the role); show parents "Reason sent, waiting for the teacher" when `excuseSelfSubmitted` is true (mobile already does).
- Withdraw if: a STUDENT excuse on a PRESENT record is refused, and either students cannot excuse at all or the parent view marks an unconfirmed excuse. Or the user states that students are meant to excuse themselves and rewrite attendance.

## 2. IMPROVEMENT: the parent's Achievements page does not say which child got which award
- Where: `/en/achievements`, parent.two, 1440. `pages/app/achievements/achievements-page.tsx:324` (`!isStudent && !isParent && achievement.studentName`).
- Proof: `parent-achievements-en-1440.png`: 5 awards, no child name, while the account has 2 children. The page merges all children's lists.
- Effect: a parent cannot read a child's situation from this page.
- Solution: show `studentName` for parents with more than one child, or group by child.
- Withdraw if: each card or group names the child.

## 3. IMPROVEMENT: streak rule for excuses is told differently in three places
- Where: landing streak card (`landing/src/i18n/locales/{en,de,ar}.json:59`): "An excused session does not break it" / "Entschuldigt unterbricht sie nicht". Web `journey-en.json:207` and mobile `pointsRuleStreak`: an excuse you send yourself starts the streak again. Web excuse dialog (`family-en.json` `excuse.*`) says nothing about it.
- Proof: strings above; `JourneyScoring.streak`: `EXCUSED -> current = a.excuseSelfSubmitted() ? 0 : current`. Web omits the mobile words "until staff confirm it".
- Effect: a family that reads the landing page and sends an excuse expects the streak to stay; it stays only after staff confirm. Also, the landing says all 26 treasures fill as the student gets closer; the 5 teacher awards have no progress.
- Solution: landing "An excuse confirmed by the teacher does not break it"; add "until the teacher confirms it" to the web rule; one line in the web excuse dialog. Landing treasures: "21 badges fill ...; 5 awards come from the teacher".
- Withdraw if: the texts agree with the scoring code.

## 4. IMPROVEMENT (release step; do before deploying the landing page): the offered Android APK predates the redesign
- Where: `docker-compose.yml:59,63-64` (download URL defaults to `/downloads/darb-android.apk`, served from `./dist/downloads`), `landing/public/llms.txt`, `mobile/pubspec.yaml:4` (`1.0.0+1`).
- Proof: `ls -la /root/Darb/dist/downloads` -> `darb-android.apk` dated Dec 19; the mobile work is dated Dec 30-31. I assume this folder is what the live site mounts; I did not contact the live site.
- Effect: with the production build args the new page offers a download without worlds, treasures or encouragement. My local build had no args, so it showed "Not published yet".
- Solution: build a new release APK with the production `API_BASE_URL` (the code default is `http://10.0.2.2:8089`), raise the version, replace the file, then deploy.
- Withdraw if: the served APK is built from this code.

## 5. IMPROVEMENT: the web app sends every visitor to Google Fonts; no Impressum or privacy link found
- Where: `frontend/index.html:12-15`; `landing/src`, `frontend/src`.
- Proof: browser log of all five roles: `3rd fonts.googleapis.com`, `3rd fonts.gstatic.com`. The landing page made 0 third-party requests (en 1440, ar 390, de 390). `grep -rniE "impressum|datenschutz|privacy"` over both `src` folders: no hit. The font link is already in HEAD.
- Effect: users in Germany: LG München I, 3 O 17493/20 (20.01.2022) held that loading Google Fonts this way without consent breaks the GDPR (cited from memory, not re-read). Legal notices (DDG §5, GDPR Art. 13) are the operator's duty; this is not legal advice.
- Solution: use the `@fontsource` packages the landing page already uses; add Impressum and privacy pages with the operator's text.
- Withdraw if: the fonts are self-hosted (first part); the operator has no German users or serves these pages elsewhere (second part).

## 6. IMPROVEMENT (unproven, taste): parents see surah numbers only
- Parent child page lists recitations as "Surah 78" without the surah name (`parent-child-en-1440.png`). Use names. Withdraw if parents in the target group read numbers fine.

## Areas
- A Access/privacy: 21 paths x 7 other identities (other student, other circle, no circle, unlinked parent, other-mosque teacher and admin, anonymous), linked parent vs unlinked children, juz/grade/goal/attendance/student writes as student, 12 parallel encouragements. All refused correctly; limit held at 5; leaderboard visible to same-circle members only. Self-reports scored 0. Objection 1 only.
- B Scoring/time: read scoring, services, repository queries, V12-V14; live: empty circle (target 0, not completed), duplicate attendance refused, goal reopen/complete not double counted. Migrations are additive (read, not run on old data). Rows dated 30 days ahead are accepted and count toward the streak (staff only, older behaviour). No further objection.
- C Browser: student, parent, teacher, mosque admin, super admin at en 1440, ar 390, de 390 (not every role at every size); My path, child page, roster, badge, encourage and More dialogs. Next step and parent overview are clear; no horizontal overflow where measured. Objections 2, 6.
- D 3D: reduced motion and disabled WebGL give the drawn path and drawn treasures; 20 world switches: 1 canvas, 1 live WebGL context, heap 16.2 -> 17.5 MB over rounds 1-4. Stations carry no juz numbers, so memorizing from juz 30 is not mislabeled. No objection.
- E Landing: full build in a copy; 3 prerendered pages with right lang/dir and one H1; 0 third-party requests, 0 failed requests; nginx and Dockerfile diff read; example figures are labelled "Example". Objections 3, 4, 5.
- F Mobile: shared names: 31 rows x 3 languages present in mobile and web strings (names.py check); rules texts compared; images viewed; excuse handling read. The "Klingende Stimme" in `mobile/treasury/grid-*.png` is an old image; current strings are right. Objection 3.
- G Release: HEAD mobile model already treats `grade` as optional; HEAD web/mobile call the now staff-only circle endpoints from staff screens (a student opening a circle roster in the old app now gets 403, intended); `npm ci --dry-run` ok for frontend and landing; compose env unchanged; no needed source file is git-ignored. Objection 4.

## Not checked
- Real GPU, real phone, Flutter run or tests, nginx in a container, Docker image builds.
- Migrations on a copy of real data; week rollover with a changed clock.
- Keyboard and contrast audit; ceremony and treasure-unlock playback.
- Messages, notifications, payments, reports endpoints (unchanged).
- The live site.

## Test data I added to livingpath-test
Two "Critic circle ..." circles, `critic.*@livingpath.test` accounts (students and one parent), their attendance, one goal, one self-report and 5 encouragements, all in mosque A. They show on teacher.a1's dashboard and in admin A's counts. No seeded account or record was changed.

---

# Round 2 (2027-01-01)

Own web build, no reference to localhost:8089; test stack on 18089. Scripts: r2.py, r2a.js to r2d.js (they use the round 1 helpers).

## Earlier objections
- **1 (excuse, blocker): WITHDRAWN.** As student and as parent on PRESENT, LATE, HOLIDAY: `400 Only an absence can be excused`, records unchanged. After the teacher confirmed an excuse: 400 for both. PUT / POST attendance: 403; DELETE: 405. The parent sees "Entschuldigung gesendet, wartet auf die Lehrkraft" on the dashboard and child page (de 390, r2-parent-attention-de-390.png). What is left is new objections 3 and 4.
- **2 (child's name on awards): WITHDRAWN.** /en/achievements as parent.two: all 5 cards carry "Maryam Al-Hashimi" or "Lukas Bergmann".
- **3 (streak rule, treasures): WITHDRAWN.** landing en/de/ar line 59 now says a teacher-confirmed excuse keeps the streak; line 224 splits 21 + 5; web rule says "until staff confirm it"; web and mobile excuse dialogs have a streak note (en, de strings read).
- **5 (Google Fonts): WITHDRAWN for the fonts.** Login en/ar/de and parent pages: no third-party request; Cormorant, Source Sans 3 and Naskh load from :4173. Legal pages remain with the operator.

## New objections

### N1. BLOCKER (older than this work): the next account in the same tab sees the previous account's data
- Where: `frontend/src/lib/query-client.ts` (no clear on sign-out or account change; `grep queryClient.clear|removeQueries` finds nothing, also in HEAD); /en/students, 1440.
- Proof (r2c.js): admin.a opens Students, signs out, admin.b (other mosque) signs in, no reload: `sees mosque A student Sophie Whitaker true | new students requests 0`. Image r2-adminB-after-adminA.png.
- Effect: student data crosses mosques on a shared computer. The server is correct; the browser cache is not.
- Solution: `queryClient.clear()` whenever the signed-in userId changes or becomes null (also when the change arrives from another tab).
- Withdraw if: the same script shows false.

### N2. BLOCKER (older than this work): a token refresh wipes unsaved attendance
- Where: `features/workspace/context/workspace-provider.tsx` (`refreshProfile` depends on the `user` object and sets `isLoading`), `routes/app-layout.tsx` (`if (isLoading) return shellFallback` unmounts the page); teacher roster, en 1440.
- Proof (r2b.js roster): `before Marked 8 of 8 · unsaved: 8` -> 14.5 minutes on a controlled clock -> `after token refresh Marked 0 of 8 · unsaved: 0 refresh 200`. Image r2-roster-after-refresh.png.
- Effect: about every 14 minutes, and when another tab refreshes, the open page is rebuilt. A teacher who marks students as they arrive loses the marks without a message. Open forms and dialogs are in the same tree (not tested separately).
- Solution: depend on `user?.userId` (and role), not the object; show the skeleton only while no profile is loaded for that user. Do this together with N1.
- Withdraw if: the marks are still there after a refresh.

### N3. IMPROVEMENT: a student can replace the reason and link a parent sent
- Where: `AttendanceService.submitExcuse` (EXCUSED + self-submitted is accepted from either role).
- Proof (r2.py): parent sends `SICK, .../parent-note`; student then gets 200 and the record reads `TRAVEL, .../child-replaced`; the teacher then confirmed exactly that.
- Effect: the teacher judges text the parent did not send, and cannot tell who sent it.
- Solution: a STUDENT may submit only while the status is ABSENT; amending an unconfirmed excuse stays with the parent.
- Withdraw if: the second student request is refused, or you intend the student to be able to edit it.

### N4. IMPROVEMENT: the deployed mobile app confirms family excuses without anyone deciding
- Where: HEAD `mobile/lib/features/attendance/presentation/roster/circle_roster_page.dart` (save loop PUTs `{'status': ...}` for every enrolled student); `AttendanceService.update` clears `excuseSelfSubmitted` for any non-null status.
- Proof: the old loop read in HEAD; r2.py `teacher confirms 200 ('EXCUSED', False, ...)` uses the same body.
- Effect: while teachers still run the old app, any re-save removes the parent's "waiting" notice and restores the streak.
- Solution: clear the flag on an unchanged EXCUSED only with an explicit confirm field (web and new mobile send it); or make the app update a condition of the release.
- Withdraw if: teachers do not use the old app, or an unchanged re-save keeps the flag.

### N5. IMPROVEMENT (small): two tabs refresh at once and the server answers 500
- Where: POST /api/v1/auth/refresh, token rotation in `AuthService.java` near line 110.
- Proof (r2b.js tabs), five cycles of five: `refresh statuses 200,500`.
- Effect: none seen (the web client keeps the session). From the code, a second request that arrives just after the first commit would get 401 and sign out all tabs; not reproduced.
- Solution: refresh from one tab only (Web Locks API) and re-read the stored token inside the lock.
- Withdraw if: two tabs cause one refresh request per cycle.

## Session handling that held
- One tab, five cycles: one refresh each, signed in. Two tabs: no loop, signed in.
- Server answering 500, and server unreachable, 20 simulated minutes each: 13 requests, session kept; reload showed "Something went wrong / Try again" (not onboarding); retry recovered.
- Sign-out in one tab sends the other tab to /en/login.

## Not checked in round 2
- Flutter run or tests, device; the mobile changes were read only.
- AttendanceExcuseStatusIntegrationTest and the other suites (not run by me).
- Old mobile app actually running; real (not simulated) token expiry and laptop sleep.
- Landing rebuild (only the locale strings were read).
- Arabic excuse dialog text, and the excuse dialogs in the browser.
- Legal pages, APK.

## Test data added in round 2
One more `critic.par2*` parent and attendance rows in my own "Critic circle"; admin.b and the other seeded accounts were only used to sign in and read.

---

# Round 3 (2027-01-01, last round)

Own web build (no reference to localhost:8089), test stack on 18089. Scripts: r2b.js (URL pattern updated: teachers now land on /en/circles), r2c.js, r3.py, r3a.js, r3b.js.

## Verdicts
- **N1 (previous account's data): WITHDRAWN.** r2c: `admin.b ... sees mosque A student Sophie Whitaker false | new students requests 1`. A-B-A across two tabs: no stale list. After an expired session, another account sees nothing of the first.
- **N2 (unsaved attendance): WITHDRAWN.** `before Marked 8 of 8 · unsaved: 8` -> `after token refresh Marked 8 of 8 · unsaved: 8 refresh 200`. A half-filled award dialog stayed open with its text after a refresh in this tab and in another tab.
- **N3 (student replaces excuse): WITHDRAWN.** Student after parent: `400`, reason and link unchanged. Student twice: second `400`. Parent can amend: `200`.
- **N5 (double refresh): WITHDRAWN.** Two tabs, five cycles: one `200` per cycle.
- **N4:** accepted as a release condition, the user decides; not re-tested.

## New objection

### P1. IMPROVEMENT (not a blocker): a write that gets 401 can be sent again with another account's token
- Where: `frontend/src/lib/api-client.ts`, `apiFetch`, the 401 branch: `refreshed` and `reused` are retried without comparing the account. The retry takes the new account's abort signal, so the abort does not stop it. Page /en/journey, student, 1440.
- Proof (r3a.js, two test students): A chooses "Sea of Light", the PUT gets 401, the refresh takes 15 s, a second tab signs A out and B in. Output: `PUTs sent with token of [A, B] | world A VALLEY world B SEA`. Same result when B's tokens are stored before the tab is told (storage written by hand).
- Effect: A's action changes B's record. It needs an expired or refused token at the moment of the write and an account change in the same browser during the refresh, so it will be very rare; that is why I do not call it a blocker. The replay is also in the older code.
- Solution: remember the user id when `apiFetch` starts; before the retry, compare it with `outcome.session.userId`; if it differs, throw and send nothing.
- Withdraw if: r3a.js shows only A's token and world B stays VALLEY.

## Other break attempts
- Account change during a roster save (7 s per request), with sign-out only and with another sign-in: only the first row went out, with A's token.
- Without `navigator.locks`: 8 cycles, `200,500` each, both tabs stayed signed in (round 2 behaviour; browsers without Web Locks, or plain http).
- Sign-in right after an expired session, same and other account: works.
- First visit, sign-in, onboarding, join link, profile errors, session: `33 passed` (auth, join-redirect, onboarding, session, profile-error; run from a copy in /tmp/critic-e2e).

**Is any blocker open: no.**

## Not checked
- Mobile: the cubit fixes, and Flutter tests or a device.
- Backend test suite; flows, roles, role-access-matrix and parent-view e2e specs.
- A real second browser engine (Chromium only), real token expiry, laptop sleep.
- Landing page (no change reported).
- APK, legal pages, surah names: open points for the user.

## Test data added in round 3
Mosques and accounts created by the e2e specs; attendance rows in my "Critic circle"; path world of two critic students.
