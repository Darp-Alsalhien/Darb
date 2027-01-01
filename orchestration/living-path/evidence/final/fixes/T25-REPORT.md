# T25 report: legal pages prepared, operator data empty

Status: done. Pages are built only when the operator data is filled in. Nothing is live yet. No commit was made.

## Files changed (all under landing/)

- `src/config/legal.ts` (new): `legalOperator` (name, address, email, all empty), `privacyReviewed = false`, `isLegalPageEnabled()`.
- `src/lib/legal-route.ts` (new): maps `/<locale>/impressum|privacy` to a page, only if enabled.
- `src/pages/LegalPage.tsx` (new): the imprint and privacy page, one `h1`, same header and footer as the home page.
- `src/entry-server.tsx`: `enabledLegalPages()`; `render()` takes an optional page.
- `src/main.tsx`: renders `LegalPage` for legal URLs, otherwise `LandingPage`.
- `src/components/layout/Header.tsx`, `src/sections/Footer.tsx`: `base` prop so section anchors work on legal pages; footer shows legal links only for enabled pages.
- `src/components/layout/LocaleSwitcher.tsx`, `src/i18n/index.ts`: switching language keeps the visitor on the same legal page.
- `src/i18n/locales/{en,ar,de}.json`: new `legal` block and `footer.legal`. Non-legal content unchanged (288 lines without the new block, same as before).
- `scripts/prerender.mjs`: writes legal pages only when enabled; adds their sitemap entries only when enabled.
- `nginx.conf`: `location ~ ^/(en|ar|de)/(impressum|privacy)/?$` placed before the rule that redirects `/<locale>/…` to the web app.
- `README.md`: short section on the legal pages.

## Checks

1. Empty data (build in /tmp/t25-empty, VITE_API_URL set): build exit 0, "Prerendered en, ar, de; no legal pages (operator data empty)".
   - legal links in HTML: 0; legal page directories: 0; sitemap entries with impressum/privacy: 0; legal footer nav: 0; `localhost:8089` in dist: 0.
   - Result: PASS.
2. Fictional data (copy in /tmp/t25-fict, name "Fictional Test Operator", example.invalid e-mail, privacyReviewed = true), served by python http.server on 127.0.0.1:4176 (PID stopped afterwards):
   - All six pages built (en/ar/de × impressum/privacy). Each has one h1, the right lang and dir (ar = rtl), its own title, canonical and hreflang.
   - Browser check (Playwright, 60 s limit): footer link reaches each page in all three languages, at 320 and 1440 px. Horizontal overflow 0 px in all 12 cases. Page errors and console errors: 0.
   - Language switch from /en/privacy to ar stays on /ar/privacy, dir rtl.
   - Screenshots in evidence/final/legal/ (12 files). Looked at by me: en-privacy-1440, ar-privacy-320, de-impressum-1440. The rest were not viewed by me.
   - Result: PASS.
3. `npx tsc -p tsconfig.app.json --noEmit`: exit 0. `npx tsc -p tsconfig.node.json --noEmit`: exit 0. `npx eslint .`: exit 0, no output (0 errors, 0 warnings). `npm run sync:check`: "src/vendor matches the app (94 files)", exit 0.

## Privacy text: where each fact comes from

- No cookies, analytics, or third-party requests in landing: landing src/index.html grep; no https URLs in vendor; landing only writes `darb-landing-locale` to localStorage (i18n/index.ts, main.tsx).
- Fonts self-hosted: landing src/index.css imports @fontsource; web app main.tsx also self-hosted.
- Web-app storage keys: frontend/src/features/auth/session/storage.ts (`darb.accessToken`, `darb.refreshToken`, `darb.user`; cleared by clearSession, called on sign-out in auth-provider); frontend/src/i18n/index.ts (`darb-locale`); post-auth.ts (join intent in sessionStorage, removed when read); journey use-celebration.ts (localStorage per student); sidebar.tsx (cookie, max-age 7 days); Director.tsx (sessionStorage flag).
- Stored data: backend entities (User, Student, Attendance, MemorizationProgress, Goal, Achievement, Encouragement, Enrollment, ParentStudent, MosqueMemberJoinRequest, Message, Notification, Payment, Report, OverrideAuditLog).
- Passwords: UserService `passwordEncoder.encode`. Refresh tokens: AuthService `sha256Hex` stored as tokenHash.
- Who sees what: security/MosqueAccessService.java `assertCanAccessStudent`, `assertCanAccessParentStudent`, `assertCanAccessMosque`.

## Not proven / not checked

- Mobile apps: not described on the page (stated on the page). Their storage was not checked.
- nginx: the config was not run here (no nginx available). The new location is standard regex precedence, but it is untested on a live server. The `/en/privacy` rewrite uses the same try_files pattern as `location /`.
- "The web server keeps an access log": based on nginx.conf not turning access_log off. Depends on the hosting setup.
- Retention periods: no claim made. Whether the code deletes data on a schedule was not checked.
- Sidebar cookie and join-intent lifetimes: stated as read in code; not exercised in a browser.
- Translations: German and Arabic texts were written by me, not by a native legal translator. Not reviewed.
- Existing `supportEmail: "hello@darb.app"` in src/config/site.ts is not used as the operator contact. legal.ts is empty as required; it was not filled from that value.
- Real-GPU / real-phone behaviour: not relevant to these pages (no 3D on legal pages).

## Questions for the lawyer

1. Which fields must the imprint contain in the target country (for example commercial register, VAT ID, responsible person for content, dispute-resolution notice)? Only name, address and e-mail are in legal.ts.
2. Legal basis and purposes for each data category, especially medical notes and national ID numbers of students.
3. Students may be children. What consent or parental-role rules apply, and is there an age limit?
4. Retention and deletion periods for each category (none are defined in the code).
5. Processors and hosting location (hosting provider, e-mail, payments, notifications); the page names none because none were verified.
6. Whether the mobile apps need their own privacy text or this page should cover them.
7. Rights of data subjects and how requests are handled; the page only gives the contact e-mail.
8. Review of the English, Arabic and German texts by qualified translators.

## To go live (operator)

Fill in `src/config/legal.ts`: name, address, email. Set `privacyReviewed = true` only after the lawyer has reviewed the privacy text. Then build. Nothing else needs to change.
