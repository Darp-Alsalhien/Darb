# DEBATE: The Living Path
## Round 1 (plan). Critic: claude-sonnet-5-6
| # | Objection | Manager's check | Verdict |
|---|---|---|---|
| 1 | Self-graded entries indistinguishable | MemorizationProgressController /me calls same create(request) with student-supplied grade | Accepted: new columns |
| 2 | Circle-wide records readable by students/parents | findByCircleId checks mosque only in both services | Accepted: staff only |
| 3 | Shared/unowned files | dashboard-page.tsx branches on 4 roles | Accepted: ownership redrawn |
| 4 | No JDK 25 on host | /usr/lib/jvm has 17 and 21 only | Accepted: container command (untested so far) |
| 5 | e2e defaults to live port 8089 | e2e/helpers/api.ts line 5 | Accepted |
| 6 | Stack name breaks darb-* rule | plan text | Accepted: renamed |
| 7 | memorizedJuz is a count, admin-updated | Student.java, StudentController PUT | Accepted: count + staff endpoint |
| 8 | Self-excuse protects streak | submitExcuse sets EXCUSED directly | Accepted: flag until staff confirm |
| 9-11 | Undefined cases, missed UX issues, no test method | partly read | Accepted: amendments |

## Round 2 (whole product, 2027-01-01). Critic: claude-sonnet-5-6 medium, new thread (…c06b). Report: evidence/final/critic/REPORT.md
| # | Objection | Manager's check | Answer |
|---|---|---|---|
| 1 | BLOCKER: excuse endpoint rewrites any record, also PRESENT; hides an absence from the parent | AttendanceService.submitExcuse sets EXCUSED without looking at the status; same in HEAD, so older; roles STUDENT and PARENT | Accepted. Only ABSENT (or an own unconfirmed excuse) may be excused; parents see unconfirmed excuses in the attention list. Students keep the right to send a reason (existing mobile function), because the critic showed that a role limit can be bypassed |
| 2 | Parent awards page without child name | achievements-page.tsx: "!isStudent && !isParent" | Accepted |
| 3 | Streak rule told differently; "26 treasures fill" is wrong for 5 awards | landing en/de/ar line 59 and 224, journey line 207 read | Accepted |
| 4 | Served APK is from 2026-12-19, version 1.0.0+1 | file date and pubspec read | Accepted as a release step: needs the user's decision |
| 5 | Google Fonts in the web app; no Impressum or privacy page | index.html lines 12-15; my own request log; grep empty | Fonts accepted. Legal pages need the operator's text: user |
| 6 | Surah numbers without names | not measurable | Unproven (taste); offered to the user |

Round 2 answers: 1, 2, 3, 5 (fonts) fixed and checked by the manager; 4 and legal pages go to the user; 6 unproven. Critic asked to re-check and to examine the new session handling.

## Round 2 result: 1, 2, 3, 5 (fonts) WITHDRAWN by the critic. New objections:
| # | Objection | Manager's check | Answer |
|---|---|---|---|
| N1 | BLOCKER, older: next account in the same tab sees cached data of the previous one | query-client.ts: one global cache, no clear or removeQueries in frontend/src | Accepted: T22 |
| N2 | BLOCKER, older: token refresh rebuilds the page, unsaved attendance marks are lost | workspace-provider.tsx: refreshProfile depends on [user] and sets isLoading; app-layout returns the skeleton | Accepted: T22 |
| N3 | Student can replace the parent's excuse | submitExcuse has no role check | Accepted: T23 |
| N4 | Old mobile app confirms family excuses on every save | current app skips them (circle_roster_page.dart:248), so only the old version | Accepted as a release condition: new APK before or together with the backend. User decision |
| N5 | Two tabs refresh at once, one gets 500 | AuthService.refreshToken deletes the old hash without a lock | Accepted: T22 (Web Locks) |

Round 3 sent: N1, N2, N3, N5 fixed and checked by the manager; N4 is a release condition for the user.

## Round 3 result: N1, N2, N3, N5 WITHDRAWN. NO BLOCKER OPEN. Debate closed.
| # | Objection | Answer |
|---|---|---|
| P1 | IMPROVEMENT, older: a write that got 401 is repeated with another account's token after an account change in another tab (proof r3a.js) | Accepted, fix sent; closed by running the critic's own script |
P1: CLOSED by the manager's own run of r3a.js (only A's token, B's world unchanged).
