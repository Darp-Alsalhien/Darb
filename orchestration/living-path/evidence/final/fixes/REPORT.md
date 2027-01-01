# T12c report: three small fixes

## Changed files
- `mobile/lib/l10n/app_de.arb` (three keys; regenerated `app_localizations*.dart` by `flutter gen-l10n`)
- `frontend/src/components/shared/audit-reason-field.tsx` (removed `data-invalid` from `<Field>`, so only the error message is red)
- `frontend/src/i18n/locales/journey-en.json`, `journey-ar.json`, `journey-de.json` (`badges.descriptions.*` only, 21 keys each)

Path note: the brief named `frontend/src/locales/**`, which does not exist. The locale files are in `frontend/src/i18n/locales/`. The journey files are untracked in git (another worker's files); I edited them in place.

## 1. Mobile German "Sie" to "du"
Grep of the three keys: no `Sie`, `Ihr` or `Ihre` (output: `no Sie/Ihr/Ihre in the three keys`).

| key | language | old | new |
|---|---|---|---|
| auditReasonHint | de (mobile) | Warum nehmen Sie diese Änderung vor? | Warum nimmst du diese Änderung vor? |
| auditReasonRequired | de (mobile) | Geben Sie einen Prüfgrund mit mindestens 8 Zeichen ein. | Gib einen Prüfgrund mit mindestens 8 Zeichen ein. |
| auditReasonTooShort | de (mobile) | Schreiben Sie mindestens {min} Zeichen. | Schreib mindestens {min} Zeichen. |

## 2. Audit reason help text colour
Cause: `components/ui/field.tsx` has `data-[invalid=true]:[&_[data-slot=field-description]]:text-destructive`, which turns every description in an invalid Field red. Fix: the wrapper no longer receives `data-invalid`. The error `<p>` keeps `text-destructive`; `aria-invalid` and `aria-describedby` are unchanged.

Measured in the browser (computed `color`, English at 1440 and Arabic at 390, error shown after submitting 2 letters):

| element | before error | after error |
|---|---|---|
| help text (`[data-slot=field-description]`) | rgb(92, 87, 79) = #5c574f | rgb(92, 87, 79) = #5c574f |
| error text (`p.text-destructive`) | (not shown) | rgb(180, 35, 24) = #b42318 |

Help text equals its before value and differs from the error colour. Textarea after error: `aria-invalid="true"`, `aria-describedby="<id>-why <id>-error"`.

## 3. Badge "how earned" texts
Scope: `badges.descriptions.*` (shown in `badge-grid.tsx` and `badge-dialog.tsx`; the parent sees them via `child-page.tsx`). Not changed: `badges.cheers.*` (encouragement to the student, not how earned), `worlds.descriptions.*` (world chooser), and the "You earned this" label.

Wording form: passive "Earned by …" (en), "Verdient durch …" (de), "يُمنح عند …" (ar). Every number and condition is kept. Deliberate deviation: JUZ_1 reads "Earned by memorizing 1 juz." rather than the brief's example "the first juz", so the number stays "1".

Table of all changed texts (key, language, old, new):

| key | language | old | new |
|---|---|---|---|
| badges.descriptions.FIRST_RECITATION | en | Record your first recitation. | Earned by recording the first recitation. |
| badges.descriptions.RECITATIONS_25 | en | Reach 25 recitations. | Earned by reaching 25 recitations. |
| badges.descriptions.RECITATIONS_100 | en | Reach 100 recitations. | Earned by reaching 100 recitations. |
| badges.descriptions.STREAK_7 | en | Attend 7 sessions in a row. | Earned by attending 7 sessions in a row. |
| badges.descriptions.STREAK_30 | en | Attend 30 sessions in a row. | Earned by attending 30 sessions in a row. |
| badges.descriptions.STREAK_100 | en | Attend 100 sessions in a row. | Earned by attending 100 sessions in a row. |
| badges.descriptions.EXCELLENT_10 | en | Get 10 excellent grades. | Earned by getting 10 excellent grades. |
| badges.descriptions.EXCELLENT_50 | en | Get 50 excellent grades. | Earned by getting 50 excellent grades. |
| badges.descriptions.GOALS_5 | en | Complete 5 goals. | Earned by completing 5 goals. |
| badges.descriptions.GOALS_20 | en | Complete 20 goals. | Earned by completing 20 goals. |
| badges.descriptions.GOALS_ON_TIME_5 | en | Complete 5 goals by their due date. | Earned by completing 5 goals by their due date. |
| badges.descriptions.PERFECT_WEEK | en | Attend every session of a week (at least 2). | Earned by attending every session of a week (at least 2). |
| badges.descriptions.COMEBACK | en | After a missed session, attend 3 in a row. | Earned by attending 3 sessions in a row after a missed session. |
| badges.descriptions.ACTIVE_WEEKS_8 | en | Earn points in 8 different weeks. | Earned by gaining points in 8 different weeks. |
| badges.descriptions.JUZ_1 | en | Memorize 1 juz. | Earned by memorizing 1 juz. |
| badges.descriptions.JUZ_5 | en | Memorize 5 juz. | Earned by memorizing 5 juz. |
| badges.descriptions.JUZ_10 | en | Memorize 10 juz. | Earned by memorizing 10 juz. |
| badges.descriptions.JUZ_15 | en | Memorize 15 juz. | Earned by memorizing 15 juz. |
| badges.descriptions.JUZ_20 | en | Memorize 20 juz. | Earned by memorizing 20 juz. |
| badges.descriptions.JUZ_25 | en | Memorize 25 juz. | Earned by memorizing 25 juz. |
| badges.descriptions.JUZ_30 | en | Memorize 30 juz. | Earned by memorizing 30 juz. |
| badges.descriptions.FIRST_RECITATION | ar | سجّل أول تلاوة لك. | يُمنح عند تسجيل أول تلاوة. |
| badges.descriptions.RECITATIONS_25 | ar | أكمل 25 تلاوة. | يُمنح عند إكمال 25 تلاوة. |
| badges.descriptions.RECITATIONS_100 | ar | أكمل 100 تلاوة. | يُمنح عند إكمال 100 تلاوة. |
| badges.descriptions.STREAK_7 | ar | احضر 7 جلسات متتالية. | يُمنح عند حضور 7 جلسات متتالية. |
| badges.descriptions.STREAK_30 | ar | احضر 30 جلسة متتالية. | يُمنح عند حضور 30 جلسة متتالية. |
| badges.descriptions.STREAK_100 | ar | احضر 100 جلسة متتالية. | يُمنح عند حضور 100 جلسة متتالية. |
| badges.descriptions.EXCELLENT_10 | ar | احصل على تقدير «ممتاز» 10 مرات. | يُمنح عند الحصول على تقدير «ممتاز» 10 مرات. |
| badges.descriptions.EXCELLENT_50 | ar | احصل على تقدير «ممتاز» 50 مرة. | يُمنح عند الحصول على تقدير «ممتاز» 50 مرة. |
| badges.descriptions.GOALS_5 | ar | أتمم 5 أهداف. | يُمنح عند إتمام 5 أهداف. |
| badges.descriptions.GOALS_20 | ar | أتمم 20 هدفًا. | يُمنح عند إتمام 20 هدفًا. |
| badges.descriptions.GOALS_ON_TIME_5 | ar | أتمم 5 أهداف قبل موعدها. | يُمنح عند إتمام 5 أهداف قبل موعدها. |
| badges.descriptions.JUZ_1 | ar | احفظ جزءًا واحدًا. | يُمنح عند حفظ جزء واحد. |
| badges.descriptions.JUZ_5 | ar | احفظ 5 أجزاء. | يُمنح عند حفظ 5 أجزاء. |
| badges.descriptions.JUZ_10 | ar | احفظ 10 أجزاء. | يُمنح عند حفظ 10 أجزاء. |
| badges.descriptions.JUZ_15 | ar | احفظ 15 جزءًا. | يُمنح عند حفظ 15 جزءًا. |
| badges.descriptions.JUZ_20 | ar | احفظ 20 جزءًا. | يُمنح عند حفظ 20 جزءًا. |
| badges.descriptions.JUZ_25 | ar | احفظ 25 جزءًا. | يُمنح عند حفظ 25 جزءًا. |
| badges.descriptions.JUZ_30 | ar | احفظ 30 جزءًا. | يُمنح عند حفظ 30 جزءًا. |
| badges.descriptions.PERFECT_WEEK | ar | احضر كل جلسات أسبوع كامل (جلستان على الأقل). | يُمنح عند حضور كل جلسات أسبوع كامل (جلستان على الأقل). |
| badges.descriptions.COMEBACK | ar | بعد غيابك عن جلسة، احضر 3 جلسات متتالية. | يُمنح عند حضور 3 جلسات متتالية بعد الغياب عن جلسة. |
| badges.descriptions.ACTIVE_WEEKS_8 | ar | اكسب نقاطًا في 8 أسابيع مختلفة. | يُمنح عند كسب نقاط في 8 أسابيع مختلفة. |
| badges.descriptions.FIRST_RECITATION | de | Trage deine erste Rezitation ein. | Verdient durch die Eintragung der ersten Rezitation. |
| badges.descriptions.RECITATIONS_25 | de | Sammle 25 Rezitationen. | Verdient bei 25 Rezitationen. |
| badges.descriptions.RECITATIONS_100 | de | Sammle 100 Rezitationen. | Verdient bei 100 Rezitationen. |
| badges.descriptions.STREAK_7 | de | Besuche 7 Stunden in Folge. | Verdient durch 7 Stunden in Folge. |
| badges.descriptions.STREAK_30 | de | Besuche 30 Stunden in Folge. | Verdient durch 30 Stunden in Folge. |
| badges.descriptions.STREAK_100 | de | Besuche 100 Stunden in Folge. | Verdient durch 100 Stunden in Folge. |
| badges.descriptions.EXCELLENT_10 | de | Bekomme 10-mal „Ausgezeichnet“. | Verdient durch 10-mal „Ausgezeichnet“. |
| badges.descriptions.EXCELLENT_50 | de | Bekomme 50-mal „Ausgezeichnet“. | Verdient durch 50-mal „Ausgezeichnet“. |
| badges.descriptions.GOALS_5 | de | Erreiche 5 Ziele. | Verdient durch 5 erreichte Ziele. |
| badges.descriptions.GOALS_20 | de | Erreiche 20 Ziele. | Verdient durch 20 erreichte Ziele. |
| badges.descriptions.GOALS_ON_TIME_5 | de | Erreiche 5 Ziele bis zum Termin. | Verdient durch 5 Ziele, erreicht bis zum Termin. |
| badges.descriptions.PERFECT_WEEK | de | Sei in einer Woche bei jeder Stunde anwesend (mindestens 2). | Verdient durch Anwesenheit bei jeder Stunde einer Woche (mindestens 2). |
| badges.descriptions.COMEBACK | de | Besuche nach einer verpassten Stunde 3 in Folge. | Verdient durch 3 Stunden in Folge nach einer verpassten Stunde. |
| badges.descriptions.ACTIVE_WEEKS_8 | de | Sammle in 8 verschiedenen Wochen Punkte. | Verdient durch Punkte in 8 verschiedenen Wochen. |
| badges.descriptions.JUZ_1 | de | Lerne 1 Dschuz auswendig. | Verdient durch das Auswendiglernen von 1 Dschuz. |
| badges.descriptions.JUZ_5 | de | Lerne 5 Dschuz auswendig. | Verdient durch das Auswendiglernen von 5 Dschuz. |
| badges.descriptions.JUZ_10 | de | Lerne 10 Dschuz auswendig. | Verdient durch das Auswendiglernen von 10 Dschuz. |
| badges.descriptions.JUZ_15 | de | Lerne 15 Dschuz auswendig. | Verdient durch das Auswendiglernen von 15 Dschuz. |
| badges.descriptions.JUZ_20 | de | Lerne 20 Dschuz auswendig. | Verdient durch das Auswendiglernen von 20 Dschuz. |
| badges.descriptions.JUZ_25 | de | Lerne 25 Dschuz auswendig. | Verdient durch das Auswendiglernen von 25 Dschuz. |
| badges.descriptions.JUZ_30 | de | Lerne 30 Dschuz auswendig. | Verdient durch das Auswendiglernen von 30 Dschuz. |

Second-person scan of the new badge description texts (word-boundary regex): en none, de none.

## Build and checks
| command | result |
|---|---|
| `npx tsc -b` (frontend) | exit 0 |
| `npm run lint` (frontend) | exit 0, 0 errors, 7 warnings, none in touched files |
| `VITE_API_URL=http://localhost:18089 npx vite build --outDir /tmp/t12c-dist --emptyOutDir` | exit 0 |
| `grep -rl "localhost:8089" /tmp/t12c-dist` | no output |
| `flutter gen-l10n` (mobile) | exit 0 |
| `flutter analyze` (mobile) | 13 issues, all `info` (0 errors, 0 warnings). Brief expected 14 infos; count differs. Not investigated further. |

Locale parity (`frontend/src/i18n/locales`):
- staff: key sets equal, placeholders match.
- journey, family, app: key sets are NOT identical. Arabic has extra plural forms (`_few`, `_many`, `_two`, `_zero`) and German/English lack them; `_one` placeholders differ in ar. These are pre-existing plural-category differences, not from my edits (my edits replaced values only, same keys). Acceptance item d is therefore not met literally.

## Images (`evidence/final/fixes/`)
- `audit-reason-error-en-1440.png`: attendance change, super admin, 2 letters, error shown; cancelled, nothing saved.
- `audit-reason-error-ar-390.png`: same in Arabic, 390 wide; cancelled.
- `badge-how-earned-student-en.png`, `badge-how-earned-student-ar.png`: student (Maryam) journey grid.
- `badge-how-earned-parent-en.png`, `badge-how-earned-parent-ar.png`: parent view of the same child.

## Not proven
- Screens checked only in the test stack (localhost:18089), with fictional data.
- The Arabic audit help text ("أنت تُجري هذا التغيير…") uses second person. It is outside the brief's scope (badge texts) and was left unchanged.
- Cheers texts still address the student ("you"). Left unchanged on purpose.
- Plural-form parity for journey/family/app is not a clean match (see above).
- Mobile analyzer count 13 vs the expected 14.

Server on 4177 (PID 276232) stopped. Temporary credentials file was removed from the build folder after each login.

## Follow-up 1: cheer line only for the student
- Files: `frontend/src/features/journey/components/badge-grid.tsx`, `badge-dialog.tsx`.
- `BadgeGrid` reads the signed-in user with the existing `useAuth()` and `normalizeApiRole(user.role) === "STUDENT"`, and passes `showCheer` down to the tiles and the dialog. Tiles and dialog render the cheer only when `showCheer` is true, so no empty gap is left.
- Deviation from the brief: the brief suggested student pages set a prop, but the journey, dashboard and achievements pages are outside the allowed file list. The role check lives in the allowed component instead. All four call sites were checked: journey page (STUDENT route), student dashboard and achievements (student-only render), child page (PARENT route, gets no cheer).
- Browser checks (test stack): parent child page, en and ar: 0 cheer strings in the DOM (42 known cheer strings checked), dialog has 0. Student journey page, en and ar: 3 sampled cheers present, dialog still shows its cheer.
- Not changed: the dialog label "You earned this." (`badges.youEarned`) still shows to the parent. It is not a cheer and is outside this brief.
- Images: `cheer-gate-parent-en.png`, `cheer-gate-parent-ar.png`, `cheer-gate-student-en.png`, `cheer-gate-student-ar.png`.

## Follow-up 2: Arabic GOALS_ON_TIME_5
- `journey-ar.json` `badges.descriptions.GOALS_ON_TIME_5` changed from "يُمنح عند إتمام 5 أهداف قبل موعدها." to "يُمنح عند إتمام 5 أهداف في موعدها أو قبله." JSON parses.

## Checks after follow-ups
| command | result |
|---|---|
| `npx tsc -b` (frontend) | exit 0 |
| `npm run lint` (frontend) | exit 0, 0 errors, 7 warnings (none in touched files) |
| build with `VITE_API_URL=http://localhost:18089` | exit 0; `grep -rl localhost:8089 /tmp/t12c-dist` empty |
| preview server 4177 | PID 290393 stopped; port closed |

## Follow-up 3: dialog label by role
- `badge-dialog.tsx`: an earned badge shows `badges.youEarned` to the student and the neutral `badges.earned` to everyone else. The flag `showCheer` was renamed to `forStudent` in `badge-grid.tsx` and `badge-dialog.tsx`. No new keys.
- Dialog texts read in the browser (earned badge "Seed of light" / "بذرة النور"):
  - parent, en: "Earned"
  - parent, ar: "تم الحصول عليه"
  - student, en: "You earned this."
  - student, ar: "لقد حصلت عليه."
- Image: `badge-dialog-parent-ar.png`.
- `npx tsc -b`: exit 0. `npm run lint`: 0 errors, 7 warnings. Build with `VITE_API_URL=http://localhost:18089`: exit 0; no `localhost:8089` in `/tmp/t12c-dist`.
- Preview server PID 296762 stopped, port 4177 closed.
