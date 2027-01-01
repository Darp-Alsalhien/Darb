# Common card: one Living Path world

GOAL: turn the crude placeholder world into a spectacular, distinct animated 3D scene that makes a student want to light the next station.

Repo (shared checkout, other workers active): /var/lib/t3-code/worktrees/Darb/t3-1b34d669-bce13f12653a3d62
Do the work yourself; no subagents.

## Read first
- frontend/src/components/living-path/worlds/README.md: the contract. Follow it exactly.
- frontend/src/components/living-path/worlds/valley/ : the quality bar and code style.
- Images: orchestration/living-path/evidence/worlds/overview-valley.png, overview-phone.png, film-*.png
- Amendment 2 in .opencode/docs/plans/2026-12-30-living-path-ux.md
- Project rule, verbatim from /root/AGENTS.md: "For ANY task that touches a covered project — code change, bug hunt, refactor, review, exploration, or question — orient with the graph BEFORE Read/Grep/Glob: `graphify query \"<task-specific question>\"` ... Then Read/Grep only the specific lines the graph pointed at. ... After modifying ANY code file: `cd /root && graphify update .`". The graph is known to have no data for this worktree: note it, read files directly, skip the update.

## Must have
- 30 clearly readable stations; lit, next and dim are distinguishable without relying on colour alone (shape, size or height too).
- Visible scenery change at each of 5, 10, 15, 20, 25 and 30, with 30 a true finale. Stage 0 is beautiful too, never bleak.
- Constant gentle motion; a ceremony that suits this world's own idea; an arrival flight that never passes through or is blocked by scenery.
- Its own silhouette, palette and light: it must not look like VALLEY recoloured.
- Good framing at 1440x wide and 390 tall, LTR and mirrored RTL.
- A matching small SVG version in fallback.ts (used by the picker, reduced motion and no WebGL).

## Limits
- Edit ONLY worlds/<your world>/. Need an engine change? Do not make it: report it.
- At most 90 draw calls and 150,000 triangles, including during the ceremony. World chunk at most 12 kB gzip.
- No packages, model/texture/sound files, people, animal faces, text, Quran or hadith. No git commit/push/stash.
- Never contact ports 8089, 8090, 8091 or 15432 (live site). No backend is needed.
- Machine is loaded: nice -n 10, one browser at a time, own mktemp -d for test page, build and shots; stop your server at the end. Leave other processes alone.

## Acceptance (give actual outputs)
a. `npx eslint` on your folder: 0 errors, 0 warnings. `npm run lint` 0 errors, at most 7 warnings; `npm run build` exits 0 (use --outDir in your temp directory and VITE_API_URL=http://localhost:18089; retry if another worker's folder is mid-edit).
b. One labelled sheet: completed 0, 7, 12, 22, 30 at 1440 plus RTL 12. A second at 390px. A third with the SVG version at 0, 12, 30.
c. Filmstrips of arrival and ceremony, 8 frames each.
d. Draw calls and triangles at 0, 12, 30 and the ceremony peak; chunk size gzip.
e. 20 switches VALLEY <-> your world: geometry, texture and program counts return to the start values.
f. View every image yourself, name the three weakest points, fix them, and render again.

IF BLOCKED: stop and write the cause.
DELIVER: files changed, outputs of a-f, absolute image paths, engine requests, limits and anything incomplete.
