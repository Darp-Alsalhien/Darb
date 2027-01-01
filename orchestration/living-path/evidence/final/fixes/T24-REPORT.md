# T24 Surah names instead of numbers (web and mobile) — report

No commit was made. Only names and ayah counts are stored in the data modules; no Quran text.

## Data sources and differences

- Primary: quran.com API v4 chapters, `https://api.quran.com/api/v4/chapters` (names and verse counts).
- Cross-check: alquran.cloud, `https://api.alquran.cloud/v1/surah`. Requests sent with a generic user agent, no project data.
- Ayah counts: all 114 agree; total 6236 in both sources.
- Arabic names: differ only in alif/hamza spelling for 5 surahs (1 الفاتحة/ٱلفاتحة, 14 ابراهيم/إبراهيم, 76 الانسان/الإنسان, 82 الإنفطار/الانفطار, 84 الإنشقاق/الانشقاق). quran.com spelling used.
- Latin names: differ in transliteration for 66 surahs (for example Al-Fatihah / Al-Faatiha, Yaseen / Ya-Sin). One style used everywhere: quran.com `name_simple`, the same on web and mobile.
- Note: quran.com writes surah 78 as النبإ (with hamza on the ya). The card's example wrote النبأ. The source spelling is used.

## Changed files (T24 only)

Web (`frontend/`):
- `src/lib/quran/surahs.ts` (new): 114 entries, `findSurah`, `surahName(number, locale)`, `surahOptionLabel`.
- `src/components/shared/surah-select.tsx` (new): picker, native Radix select with all 114 options, labelled by `id`, optional "no surah" item.
- `src/features/memorization/schemas/memorization-create.schema.ts`: ayah-limit check for all three recitation schemas (`ayahTo` above the surah's ayah count gives an error with the maximum).
- Display: `src/features/family/pages/child-page.tsx`, `src/features/memorization/components/recitation-cards.tsx`, `src/features/goals/components/goal-cards.tsx`, `src/pages/app/dashboard/teacher-sections.tsx`, `src/pages/app/goals/student-goals-page.tsx`, `src/pages/app/memorization/student-memorization-page.tsx` (list cell, grading description, recitation form, goal form, `aria-invalid` on `ayah-to`).
- i18n: `src/i18n/locales/journey-{en,ar,de}.json` (`surah` placeholder now `{{surah}}`, `goals.noSurah`, `validation.ayahAboveSurah`), `src/i18n/locales/family-{en,ar,de}.json` (`{{surah}}`). Arabic now reads "سورة {{surah}}" instead of "السورة {{number}}".
- `e2e/tests/flows.spec.ts`: F2 now picks 78 from the list (was typing `#surah`). New F5 (teacher picks 78, parent's child page shows "Surah An-Naba, ayat 1–8"). New F6 (ayah 41 refused with "Surah An-Naba has 40 ayat. Enter a number up to 40.", no request sent).

Mobile (`mobile/`):
- `lib/core/quran/surahs.dart` (new): same 114 entries, `findSurah`, `surahName`, `surahOptionLabel`.
- `lib/core/ui/surah_picker_field.dart` (new): searchable picker built on `EntityPickerField`; `ayahAboveSurahError` shared by both forms.
- `lib/core/l10n/enum_labels.dart`: catalog "Surah N" labels use the name.
- `lib/features/memorization/presentation/create/create_memorization_page.dart` and `.../student/student_recitation_page.dart`: picker instead of text, ayah validator on `ayahTo`.
- `lib/features/goals/presentation/student_goals_page.dart`: target surah picker, name in the goal line.
- Display: `lib/features/family/presentation/child_page.dart`, `lib/features/staff/presentation/student_sections.dart`, `lib/features/staff/presentation/teacher_home.dart`, `lib/features/resources/presentation/catalog_list_row.dart`, `lib/features/resources/presentation/catalog_detail_body.dart`.
- `lib/l10n/app_{en,ar,de}.arb` and the generated `app_localizations*.dart` (regenerated with `gen-l10n`): `surahTitle` and `familySurahAyat` take `surah` (String), new `ayahAboveSurah`, `noSurah`.
- Tests: `test/core/quran/surahs_test.dart` (new, 7 tests). `test/features/family/parent_screens_test.dart`: expectation changed from "Surah 67" to "Surah Al-Mulk". `test/features/journey/student_screens_test.dart`: the recitation test now picks surah 36 from the list instead of typing into a text field.

## Checks (command and result)

| Check | Command | Result |
|---|---|---|
| Web types | `npx tsc -b` (frontend) | exit 0 |
| Web lint | `npm run lint` (frontend) | 0 errors, 7 warnings (baseline was 7) |
| Web build | `VITE_API_URL=http://localhost:18089 npx vite build --outDir /tmp/t24-dist --emptyOutDir` | exit 0 |
| Live-port check | `grep -rl "localhost:8089" /tmp/t24-dist` | no output (clean) |
| Web e2e, full suite | `API_URL=http://localhost:18089 BASE_URL=http://localhost:4177 npx playwright test --reporter=list --output=/tmp/t24-results` (e2e) | 58 passed, 0 failed, exit 0 (final, on the final build) |
| Evidence spec (temporary, in /tmp, not in the repo) | `T24_LOC=ar|de|en npx playwright test --config=/tmp/t24-specs/pw.config.ts` | 3 passed (ar, de, en) |
| Mobile packages | `flutter pub get` | exit 0 (dependencies were not resolved in this worktree) |
| Mobile l10n | `flutter gen-l10n` | exit 0 |
| Mobile analyze | `flutter analyze` | 0 errors, 0 warnings; 13 info issues, all in files I did not change (the run exits 1 because of the infos) |
| Mobile module test | `flutter test test/core/quran/surahs_test.dart` | 7 passed |
| Mobile full suite | `flutter test --dart-define=API_BASE_URL=http://127.0.0.1:18089` (mobile) | 592 passed, 0 failed, exit 0 (final run) |

Failures during the work, said plainly:
- The first full Flutter run had 2 failures caused by this change (the "Surah 67" expectation and the recitation test typing into a field that no longer exists). Both were updated as described above; the final run is clean.
- The first screenshot spec hung (about 10 minutes, selectors tied to English text). It was stopped, moved out of `e2e/tests` to `/tmp/t24-specs`, and rewritten with language-neutral selectors; it then passed for each language.

## Evidence

`orchestration/living-path/evidence/final/surah/` (web, 390 px):
- `child-page-{ar,en,de}-390.png`: parent's child page, shows "سورة النبإ، الآيات 1–8", "Surah An-Naba, ayat 1–8", "Sure An-Naba, Verse 1–8".
- `recitation-form-{ar,en,de}-390.png`: recitation form with surah picked and ayah 8 entered.
- `recitation-form-error-{ar,en,de}-390.png`: ayah 41 refused with the maximum in that language.
- I looked at the English and Arabic error images and the German child page.

Overflow (document scroll width vs client width, from the temporary spec output):
- 390 px, form and child page: 390 / 390 (no horizontal overflow).
- 320 px with text scaled 160%: 320 / 320 (no horizontal overflow).

## Not proven / not done

- Mobile screenshots (child page and recitation form at 390, ar/en/de) were NOT taken. No device or emulator was used.
- Text scale 1.6 was approximated in Chrome by setting the root font size to 160%, not by the operating system text scale. Mobile was not measured at 320 px.
- Screen readers and axe were not run on the new picker or the error messages.
- The mobile picker has no "clear" option. The goal form on mobile is create-only, so this only matters if a surah was chosen by mistake; the web goal form has a "No surah" item.
- The ayah limit is checked only when entering a recitation; stored records that break it still display, and the backend is unchanged.
- The 13 info issues in `flutter analyze` and the 7 web lint warnings were already there; not addressed here.
- The worktree holds other workers' uncommitted changes. This report lists only T24 files. `flutter pub get` ran; `pubspec.lock` shows no change.
- The graphify update was skipped, as the card says the graph has no data for this worktree.
- Nothing was committed.

## Follow-up: silently truncated lists (web and mobile)

### Web: shared helper

- `frontend/src/lib/api/pagination.ts`: `fetchAllPages(path, params, {signal})` reads page after page (500 rows per page, cap of 1000 pages). It stops on `last`, an empty page, or `totalPages`; sorts by the caller's sort then `id,asc`; drops duplicate ids; throws `errors.server` when a page fails or fewer rows arrive than `totalElements`. It never returns a partial list.
- `frontend/src/lib/hooks/use-all-pages.ts`: `useAllPages(queryKey, fetchAll, enabled)` adds an `"all"` segment to the key, so "all" queries never share a cache entry with one-page queries.
- Each API module has a `listAll` (or a `...All` variant where a narrower endpoint exists). Hooks use those.

### Web: places changed (page size was 100 to 2000, or a single page was used for "all")

| Place | Before | After |
| --- | --- | --- |
| `features/circles/components/circles-table.tsx` | one page of circles when filtering by circle ids | `useAllCircles` when filtering by ids; paged otherwise |
| `features/circles/components/circle-form-dialog.tsx` | one page of mosques and teachers | `useAllMosques`, `useAllTeachers` |
| `features/mosque-admins/components/mosque-admin-form-dialog.tsx` | one page | `useAllMosques`, `useAllUsers` |
| `features/teachers/components/teacher-form-dialog.tsx` | one page of mosques | `useAllMosques` |
| `features/students/components/student-form-dialog.tsx` | one page of mosques | `useAllMosques` |
| `features/parent-students/components/parent-student-form-dialog.tsx` | one page of students | `useAllStudents` |
| `pages/app/attendance/circle-attendance-page.tsx` | enrollments and attendance, one page | `useAllEnrollments`, `useAllAttendanceByCircle` (`/attendance/circle/{id}`) |
| `pages/app/circles/circles-page.tsx` (student view) | one page of enrollments | `useAllStudentEnrollments` (`/enrollments/student/{id}`) |
| `pages/app/circles/parent-circles-view.tsx` | one page of enrollments | `enrollmentsApi.listByStudentAll` |
| `pages/app/goals/student-goals-page.tsx` | one page of enrollments | `useAllStudentEnrollments` |
| `pages/app/memorization/student-memorization-page.tsx` | one page of enrollments | `useAllStudentEnrollments` |
| `pages/app/achievements/achievements-page.tsx` | one page of mosques and students | `useAllMosques`, `useAllStudents` |
| `pages/app/payments/payments-page.tsx` | one page each of mosques, students, circles | `useAllMosques`, `useAllStudents`, `useAllCircles` |
| `pages/app/reports/reports-page.tsx` | one page of mosques | `useAllMosques` |
| `pages/app/admin/admin-dashboard-page.tsx` | one page of enrollments and payments | `enrollmentsApi.listAll`, `getAllPayments`, `getAllMosquePayments` |
| `pages/app/dashboard/teacher-sections.tsx` | one page of circles and enrollments | `useAllCircles`, `useAllEnrollments`. The memorization list stays at 200 (see "left") |
| `features/family/lib/queries.ts` (goals) | one page of goals | `useAllGoalsByStudent` (`/goals/student/{id}`) |

Query keys: all-rows queries use `[...list key, "all"]` (or the student/circle/mosque key plus `"all"`), so they differ from the one-page keys.

### Web: left as they are, and why

- `pages/app/dashboard/teacher-sections.tsx` memorization list, size 200: a "recent" view by design.
- `features/family/lib/queries.ts` attendance, size 200: a fixed 4-week window, deliberate.
- Size-1 count queries in the admin dashboard and the student/circle counts: they read only `totalElements`.

### Mobile: helper and changes

- `mobile/lib/core/network/all_pages.dart` (new): `fetchAllPageMaps(dio, path, {query, size})`. It sends sort `[caller sort, id,asc]`, reads until `last` or empty, dedupes by id, and throws `ServerFailure` at 1000 pages. It has no silent 50-page stop.
- `mobile/lib/core/network/mutation_client.dart` `getListAll`: now uses the helper. Its old loop stopped silently at 50 pages and had no sort. Callers: goals page, staff_repository (circles, enrollments, attendance per circle, students, mosque-admin join requests, stuck work), messages circle thread, attendance create page.
- `mobile/lib/features/lookups/data/datasources/lookup_remote_datasource.dart`: `_maps` now uses the helper (it already looped, with no sort).
- `mobile/lib/features/messages/data/messages_remote_datasource.dart`, `mobile/lib/features/resources/data/datasources/resources_remote_datasource.dart`: `_getAllMaps` now uses the helper.
- `mobile/lib/features/onboarding/data/onboarding_remote_datasource.dart`: mosque search loop now uses the helper.
- `mobile/lib/features/family/data/family_repository.dart`: goals and awards now read all rows (awards was size 50).

### Mobile: left as they are, and why

- `staff_repository` `_recent`, size 200: a recent view.
- `family_repository` attendance, size 100: a newest-first window, deliberate.
- `family_repository` recitations, size 5: a "recent" view.
- Size-5 family counts: a preview.

### Tests

- `e2e/tests/flows.spec.ts` F12 (new): a circle roster read in small pages. The admin's mosque has 3 enrollments, so the route serves them 2 per page. The third student is on page 2, and the test asserts that the page made more than one request. The first version assumed several hundred rows, but a new admin's mosque has only 3, so it failed. It was fixed to use the small page size, with no records created.
- F6 (attendance, super admin audit) is green on the present database.
- `mobile/test/core/network/all_pages_test.dart` (new, 4 tests): reads all pages in order, id is the last sort key, duplicate rows kept once, throws when the list never ends.
- `mobile/test/core/ui/surah_picker_field_test.dart` (new): "No surah" choice, pick, clear.

### Mobile goal form: "No surah"

- `SurahPickerField` has `emptyLabel`; when set, the first option clears the surah. `student_goals_page.dart` sets `emptyLabel: l10n.noSurah`. Strings in en, ar, de (`app_*.arb`, regenerated).

### Checks (final run, this worktree)

- Web `npx tsc -b`: exit 0.
- Web `npm run lint`: 0 errors, 7 warnings (the baseline warnings).
- Web build to `/tmp/t24-dist` with `VITE_API_URL=http://localhost:18089`: grep for `localhost:8089` clean (from the earlier build; no web source changed since).
- E2E `tsc --noEmit`: exit 0.
- Full e2e on port 4177 (`--timeout=60000`): 59 passed, 0 failed (`/tmp/t24-e2e-r3.log`).
- `flutter analyze`: 0 errors, 0 warnings, 13 infos, all pre-existing in files not touched here (`/tmp/t24-analyze-final.log`).
- Full `flutter test --dart-define=API_BASE_URL=http://127.0.0.1:18089`: 597 passed, 0 failed (`/tmp/t24-flutter-r3.log`).

### Not done

- Mobile screenshots were not taken (no device or emulator).
- Nothing was committed.
