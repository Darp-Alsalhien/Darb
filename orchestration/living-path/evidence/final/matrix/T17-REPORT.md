# T17 report: landing layout shift and axe scan

Scope: landing page layout shift (PART 1) and the axe scan of the web app and the landing page (PART 2). Ports used: 4175 (web app, and for a short time a temporary landing "before" build), 4176 (landing). Folders: `/tmp/t17-*`. Test API `http://localhost:18089` only; the live site was never contacted.

## Summary

- **Cause (proven by logged entries and a timeline):** the body font Source Sans 3 loads late and replaces a wider fallback font. The subhead shrinks from 4 lines to 3 lines, which pulls the CTA row and the hero stage up. Those two elements are the layout-shift sources.
- **Fix:** a metric-matched fallback in `landing/src/index.css` (one `@font-face` with `size-adjust: 94%`, and the body sans stack now lists it). Nothing is hidden, removed or delayed.
- **Result:** median CLS is below 0.02 for all six language/width pairs (was 0.0025 to 0.106). Acceptance (a) and the aim of 0.05 are met.
- **LCP:** no pair is more than 100 ms worse in the median, but the 1440 pooled medians are 52 to 62 ms worse. See "Unproven".
- **Axe:** 690 rows (684 web app, 6 landing). Landing: 0 serious, 0 critical, 0 moderate. Web app: 15 serious and 6 critical, in two causes, both in the frontend (not edited, as required). 0 moderate.

## PART 1: layout shift

### Method

- Same emulation as the T12b script `speed.mjs`: headless Chromium, CPU x4, 1.6 Mbit/s down, 750 kbit/s up, 150 ms latency, cache disabled. Waited 5 s after load.
- Script: `t17-scripts/cls.mjs`. Buffered `layout-shift` observer with `hadRecentInput` filtered out. Every entry is logged with value, start time, and for each source the element selector, text, and previous and current rectangles (in `t17-cls-before.json` and `t17-cls-after.json`).
- Widths 390 and 1440, languages en/ar/de, 3 runs each.
- The "before" build is the landing source as it was when I started (only `landing/src/index.css` changed afterwards). Note: `getBoundingClientRect` in the probe scripts is not clipped, but the CLS `previousRect`/`currentRect` values are clipped by the `overflow-hidden` section, so the probe scripts are used for geometry.

### Cause, with proof

1. **Logged sources (before, en 390, run 1):** shift 0.1063 at 1210 ms with two sources: the hero stage (`div.hero-stage`, text "Example") and the CTA row (`div.mt-5.flex`, text "Start on the web / See how it motivates"). The CTA row moved from y 351 to 325, and the stage moved from y 448 to 366 (clipped rectangle). Same sources in de-390 (CTA row and stage).
2. **Timeline** (`t17-scripts/timeline.mjs`, `fontprobe.mjs`, before the fix, en 390). Each sample is `y+height`, in px:

| t (ms) | event | subhead `p` | CTA row | hero stage |
|---|---|---|---|---|
| 635 | first sample, fallback font | 219+250 | 369+100 | 493+448 |
| 1158 | Source Sans 3 600 loaded | 219+194 | 369+44 | 437+448 |
| 1206 | Source Sans 3 400/500/700 loaded | 219+168 | 343+44 | 411+448 |
| 1250+ | Cormorant loaded | 219+168 | 343+44 | 411+448 |

   The heading (`h1`) is 78 px tall in every sample, so Cormorant is not the cause. The subhead loses one line per font weight step, and everything below it moves up.
3. **Not the 3D swap:** `data-stage` changes from `static` to `live` at about 2248 ms, but the stage rectangle is unchanged (411, 448). The LivingPath swap is not a cause.
4. **Why the fallback is wider:** on this Linux machine the body font fallback is DejaVu Sans or Liberation Sans. Measured with canvas, the Source Sans 3 advance widths are 94.0% of Liberation Sans over the en and de copy (`t17-scripts/metrics.mjs`). The wider fallback wraps the subhead to more lines.

### Fix

File: `landing/src/index.css` (the only file changed by this task):

```css
@font-face {
  font-family: "Source Sans 3 Fallback";
  src: local("Arial"), local("ArialMT"), local("Liberation Sans");
  size-adjust: 94%;
}
/* ... */
--font-sans: "Source Sans 3", "Source Sans 3 Fallback", "Noto Naskh Arabic", ui-sans-serif, system-ui, sans-serif;
```

Effect after the fix (`fontprobe.mjs`, en 390): the subhead stays 168 px, the CTA row stays at 343 px, and the stage stays at 411 px through every font swap. The fix changes no text, hides nothing, and does not delay the heading's paint. `landing/src/index.css` also has other uncommitted changes in this worktree (for example `--accent-text`) that were there before I started. Those are not mine and are not part of this fix.

### Table 1: layout shift (every single run, before and after)

| Language | Width | CLS before (3 runs) | median before | CLS after (3 runs) | median after |
|---|---|---|---|---|---|
| en | 390 | 0.1063, 0.1063, 0.114 | 0.1063 | 0.0003, 0.0003, 0.0003 | 0.0003 |
| ar | 390 | 0.0036, 0.0036, 0.0036 | 0.0036 | 0.0036, 0.0036, 0.0036 | 0.0036 |
| de | 390 | 0.0896, 0.0896, 0.0896 | 0.0896 | 0.0189, 0.0189, 0.0189 | 0.0189 |
| en | 1440 | 0.015, 0.0155, 0.0155 | 0.0155 | 0.0005, 0.0006, 0.0006 | 0.0006 |
| ar | 1440 | 0.0041, 0.0041, 0.0041 | 0.0041 | 0.0042, 0.0042, 0.0041 | 0.0042 |
| de | 1440 | 0.0025, 0.0025, 0.0019 | 0.0025 | 0.0005, 0.0004, 0.0009 | 0.0005 |

Residual at de 390 (0.0189): in the after run, the German subhead goes from 3 lines to 4 lines when Source Sans 3 loads (168 → 194 px, measured with `fontprobe.mjs` on `/de/`). The CTA row then moves 26 px. The 94% value is calibrated on en and de text together; a German-only value would remove this, but I did not add one.

ar 390 and ar 1440 stayed the same after the fix (the Arabic body uses Noto Naskh, not the sans stack). Their residual cause was not investigated; the value is under the limit.

### Table 2: largest contentful paint (landing, ms)

Two methods, same emulation. Sequential: before and after were each run as a block, 5 runs per language per width in each of 2 rounds (10 runs). Interleaved: before and after alternate run by run, 8 runs each (`lcp-ab.mjs`). Pooled: both sets together.

| Language | Width | sequential before (10) | sequential after (10) | interleaved before (8) | interleaved after (8) | pooled median before | pooled median after | pooled diff |
|---|---|---|---|---|---|---|---|---|
| en | 390 | 718 | 704 | 744 | 722 | 728 | 708 | -20 |
| ar | 390 | 744 | 764 | 786 | 718 | 768 | 754 | -14 |
| de | 390 | 736 | 788 | 962 | 756 | 764 | 782 | +18 |
| en | 1440 | 700 | 738 | 706 | 794 | 702 | 764 | +62 |
| ar | 1440 | 794 | 868 | 990 | 874 | 822 | 874 | +52 |
| de | 1440 | 726 | 820 | 790 | 800 | 746 | 802 | +56 |

Every single LCP value is in `t17-lcp-sequential.log` and `t17-lcp-interleaved-*.json`. The LCP element is the `h1` at 1440 and the subhead at 390. Single cells on this shared machine ranged from 684 to 1984 ms, so these medians are noisy.

### Acceptance checks for PART 1

- (a) Median CLS below 0.1 for all six pairs, after: yes (max 0.0189). Aim 0.05: met.
- (b) LCP not more than 100 ms worse in the median: yes by pooled median (max +62 ms), by sequential median (max +94 ms, de 1440) and by interleaved median (max +88 ms, en 1440).
- (c) Gates (from `landing/`): `npm run lint` exit 0; `npx tsc -b` exit 0; full `npm run build` (with prerender en/ar/de) exit 0 in the copy; `npm run sync:check` exit 0, "src/vendor matches the app (94 files)". Lint and tsc ran in `/tmp/t17-landing-src` (an identical copy of the sources). The sync check runs from ROOT because it reads `../frontend`. Logs: `t17-lint.log`, `t17-tsc.log`, `t17-sync.log`.
- (e) Images (viewed with the Read tool): `t17-before-en-1440.png` and `t17-after-en-1440.png`, `t17-before-ar-390.png` and `t17-after-ar-390.png`. Layout, text, header, CTA positions and the stage are identical. The only visible difference is the animated stars and lantern glow, which move on every load.

## PART 2: axe

### Method

- axe-core 4.14.1 (`/tmp/treasury.opy2sg/node_modules/axe-core/axe.min.js`), tags `wcag2a, wcag2aa, wcag21a, wcag21aa, wcag22aa`. Script: `t17-scripts/axe-scan.mjs`.
- Web app: built with `VITE_API_URL=http://localhost:18089` to `/tmp/t17-web`. `grep -rl localhost:8089` found nothing; `localhost:18089` found 1 file. Served on 4175.
- Each page: load, wait for no visible `[data-slot="skeleton"]`, wait for network idle (8 s max), wait 1.5 s, then run axe on the document.
- Counts: axe **nodes** per impact (not rules). `moderate` is listed separately.
- Spot checks: `spot.mjs` confirmed the pages render (h1 and text present) and that axe runs passing checks on them (24 to 29 passes per page). The two causes below reproduce on a second run.
- Axe sanity check: `axe-sanity.mjs` injected an `img` without alt and a low-contrast paragraph into the landing page. axe reported `image-alt` (critical) and `color-contrast` (serious). So the zeros below are not because axe did not run.

### Combinations

Calculated from `pages.json`: student 3 accounts × 8 pages; parent 2 × 8; teacher 3 × 9; mosque_admin 2 × 14; super_admin 1 × 15; signed_out 1 × 2 (`/login`, `/register`, so the card's login and register rows are inside this group); each × 3 languages × 2 widths = 672. Plus `/onboarding` as parent.none (6), one child page `/family/<child>` of parent.two (6, parent.two has 2 children, one scanned), and the landing page `/` at 390 and 1440 in 3 languages (6). Total **690 rows**, which matches `axe.csv` (690 data rows).

### Table 3: counts by language and width (from axe.csv)

| Language | Width | rows | rows with any serious/critical/moderate |
|---|---|---|---|
| en | 390 | 115 | 1 |
| en | 1440 | 115 | 1 |
| ar | 390 | 115 | 1 |
| ar | 1440 | 115 | 1 |
| de | 390 | 115 | 15 |
| de | 1440 | 115 | 1 |

Totals: serious 15, critical 6, moderate 0. Landing (6 rows): 0 / 0 / 0. Contrast findings: none in any row.

### Findings for the web app, grouped by cause

Both causes are in `frontend/` (report only, not edited, as required).

**Cause A: label-content-name-mismatch (serious), 15 rows.**
- Role/account: super_admin / superadmin. Language: de. Width: 390. Pages: all 15 super admin pages (`/admin`, `/mosques`, `/mosque-admins`, `/teachers`, `/students`, `/parent-students`, `/circles`, `/enrollments`, `/attendance`, `/achievements`, `/messages`, `/notifications`, `/payments`, `/reports`, `/settings/profile`).
- Selector: `a[aria-label="Moschee-Administratoren"]` (href `/de/mosque-admins`). axe also lists a second node, `.text-primary`, which I did not identify.
- Measured: the accessible name is "Moschee-Administratoren", but the visible text is "Admin". Axe: "Text inside the element is not included in the accessible name".
- Probable source: `frontend/src/components/app-shell/tab-bar.tsx:36` uses `item.tabAriaKey ?? item.labelKey`. For the mosque-admins tab, `frontend/src/lib/navigation/app-nav.ts:70` sets `tabAriaKey: "nav.mosqueAdminsTabAria"`, which is "Moschee-Administratoren" in `frontend/src/i18n/locales/app-de.json:8`. The visible short label is `nav.mosqueAdminsShort` = "Admin" (`app-de.json:7`).
- Fix direction (for the frontend owner): make the aria-label contain the visible text, for example "Admin: Moschee-Administratoren", or drop the aria-label.

**Cause B: button-name (critical), 6 rows.**
- Role/account: super_admin / superadmin. Page: `/achievements`. Languages: en, ar, de. Widths: 390 and 1440 (de 390 is also counted in cause A).
- Selector: `button[role="combobox"][data-slot="select-trigger"]` (class `h-10`). No inner text, no `aria-label`, no `aria-labelledby`, no `title`.
- Probable source: `frontend/src/pages/app/achievements/achievements-page.tsx:243-247`. The mosque picker `FieldLabel` has no `htmlFor`, and its `SelectTrigger` has no `id`. The two other triggers on the page (lines 368 and 390) have ids and labels. The picker is rendered only when `showMosquePicker` is true. In the scan, no other role showed this finding on `/achievements`; I did not check which roles see the picker.
- Fix direction: give the trigger an `id` and link the `FieldLabel` with `htmlFor`, or add `aria-label`.

Rows: `axe.csv` rows for `/achievements` (critical 1 at en/ar/de 390 and 1440, and de 390 has serious 1 from cause A too).

## Unproven

- **Device coverage of the CLS fix.** The fallback applies only where Arial or Liberation Sans is installed locally (Windows, macOS, iOS). On a phone without Arial (many Android devices), the fallback is not used and the shift is not expected to change. Nothing was measured on a real device, and the emulation uses headless Chromium on Linux with no GPU.
- **Cause of the 0.019 residual at de 390:** measured (the German subhead gains one line) but not fixed. A German-only `size-adjust` value would probably remove it.
- **LCP:** the 1440 pooled medians are +52 to +62 ms worse, in all three languages. That is inside the 100 ms limit, but I did not isolate a cause (the `local()` lookup is a suspect, not tested). The interleaved 1440 results were mixed (ar -116, en +88, de +10), so the noise is larger than the effect.
- **ar CLS (0.004):** cause not investigated; under the limit.
- **Axe scope:** automated rules only (axe covers part of WCAG; manual checks are still needed). Only the states listed were scanned: no open menus, dialogs, validation errors or hover and focus states. Counts are nodes, not rules. Best-practice rules are excluded (tags above). `incomplete` results were not counted. One child of parent.two (of two) was scanned. The landing page was scanned at 390 and 1440 only, as the card asked (pages.json lists 320 and 768 too).
- **Graph:** the graphify query returned no data for this worktree (it matched an unrelated backup and a migration script), so files were read directly, as the card allows.

## Files

Changed by this task:
- `landing/src/index.css`: the `@font-face` block and the `--font-sans` line (two hunks; see the fix above).

Written to `evidence/final/matrix/`:
- `T17-REPORT.md` (this file)
- `axe.csv` (690 data rows)
- `axe-findings.json` (21 findings with node detail, the two causes, and scan errors: 0)
- `t17-before-en-1440.png`, `t17-after-en-1440.png`, `t17-before-ar-390.png`, `t17-after-ar-390.png`
- `t17-cls-before.json`, `t17-cls-after.json` (every layout-shift entry with sources and rectangles)
- `t17-lcp-sequential.log`, `t17-lcp-interleaved-390.json`, `t17-lcp-interleaved-1440.json`
- `t17-tables.md` (tables generated from the raw data)
- `t17-axe-web-scan.log`, `t17-lint.log`, `t17-tsc.log`, `t17-sync.log`
- `t17-scripts/` (all measurement and scan scripts)

Not changed: `frontend/`, `e2e/`, `backend/`, `mobile/`, `landing/src/vendor/`, `landing/index.html`, `landing/scripts/`, and ROOT `landing/dist/` (the build ran in `/tmp/t17-landing-src`).

Ports: 4175 and 4176 were stopped after the work; their processes were identified by PID and stopped individually. No browser is left open.

## Correction: Arabic glyphs in the sans fallback (unicode-range)

**Problem.** Arial on Windows and macOS contains Arabic letters. Source Sans 3 does not, so the fallback `Source Sans 3 Fallback` could draw Arabic words that sit in the sans stack (for example "العربية" in the language menu on the English page) in Arial, permanently. Arabic body text uses `--font-arabic` and is not affected. This cannot be seen on this machine, because Liberation Sans has no Arabic letters.

**Change (landing/src/index.css only, in the `@font-face` block):**

```css
unicode-range: U+0000-00FF, U+0100-017F, U+2000-206F, U+20A0-20CF;
```

Covers basic Latin and Latin-1 (U+0000-00FF), Latin Extended-A (U+0100-017F), general punctuation (U+2000-206F) and currency signs (U+20A0-20CF). It overlaps none of the Arabic blocks (U+0600-06FF, U+0750-077F, U+08A0-08FF, U+FB50-FDFF, U+FE70-FEFF). The comment got one extra sentence giving the reason.

**Character check.** Every non-ASCII character in `en.json` and `de.json`, in the prerendered `en` and `de` HTML, and in the TSX source was tested against the range.
- `en.json` and `de.json` (text): all characters inside the range; 0 Arabic characters.
- Prerendered HTML, en and de: all Latin characters inside the range. Outside the range, and not Arabic: ✓ (U+2713, 4 times on each page), ✕ (U+2715, once) and ◔ (U+25D4, twice). Arabic (21 characters per page) is the language menu and the Arabic locale's names.
- TSX source: outside the range only ✓, ✕ and ◔ (in code). 7 Arabic characters, in code.

Exceptions, and why they are unchanged: a canvas test (`t17-scripts/glyphs.mjs`) measured each symbol with Source Sans 3 in front of two different fallbacks. Width changed with the fallback for ✓ (9.63 vs 13 px) and ✕ (9.63 vs 13 px), and by a small amount for ◔ (9.63 vs 9.66 px). So Source Sans 3 does not draw them, and they still use the same fallback chain as before. Latin "A" in the same test is 9 px with both fallbacks, as expected.

**Layout shift** (same script, `t17-scripts/cls.mjs`, 3 runs, 390 px; full six-cell run, en and de shown as required; values in `t17-cls-unicode-range.json`):

| Language | Width | CLS runs (after this correction) | median | CLS before this correction (earlier "after" run) |
|---|---|---|---|---|
| en | 390 | 0.0003, 0.0003, 0.0003 | 0.0003 | 0.0003 |
| de | 390 | 0.0189, 0.0189, 0.0189 | 0.0189 | 0.0189 |

Both medians are below 0.05. The values are unchanged, as expected: the range only changes which font draws non-Latin characters, and the measured pages have no Arabic text in the sans stack.

**Checks.**
- Full `npm run build` (with prerender) in `/tmp/t17-landing-src`: exit 0.
- `npm run lint` in the copy: exit 0 (`t17-lint-range.log`).
- `npx tsc -b` in the copy: exit 0 (`t17-tsc-range.log`).
- Nothing else changed. Only `landing/src/index.css` was edited for this correction.

**Not verified here.** That Arial on Windows and macOS now draws Arabic through the Noto Naskh fallback instead of Arial. This needs a machine with Arial; the Linux machine here has Liberation Sans, which has no Arabic letters. The mechanism is the `unicode-range` itself, which excludes all Arabic blocks, so Arabic characters cannot match this face.
