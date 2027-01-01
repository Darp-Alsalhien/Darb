# Common rules for T12a, T12b, T12c (read completely before you start)

Root: /var/lib/t3-code/worktrees/Darb/t3-1b34d669-bce13f12653a3d62 (called ROOT). Darb is a Quran memorization and mosque circle platform: Spring backend, React web app (frontend/), landing page (landing/), Flutter app (mobile/). ROOT holds much finished, uncommitted work. Never run git commit, push, stash, checkout, restore, reset or clean.

Project rule, verbatim from /root/AGENTS.md:
"For ANY task that touches a covered project — code change, bug hunt, refactor, review, exploration, or question — orient with the graph BEFORE Read/Grep/Glob:
- `graphify query "<task-specific question>"` — scoped subgraph (add `--budget N` to cap output; `--dfs` to trace one chain)
Then Read/Grep only the specific lines the graph pointed at.
- After modifying ANY code file: `cd /root && graphify update .`
- Include this graphify-first rule verbatim in every subagent prompt that explores or modifies project code."
Known fact: the graph has no data for this worktree. Run one query, note it, then read files directly and skip the update.

Background, when needed: ROOT/.opencode/docs/plans/2026-12-30-living-path-ux.md (later amendments win), ROOT/orchestration/living-path/STATE.md, NAMES.md.

## Safety
1. Ports 8089, 8090, 8091, 15432 on this machine are the LIVE site with real accounts. Never contact them. frontend/src/lib/api-client.ts falls back to 8089 when VITE_API_URL is missing, so EVERY web build needs VITE_API_URL=http://localhost:18089. After each build, run: grep -rl "localhost:8089" <outDir> ; expected: no output.
2. Test API: http://localhost:18089 (fictional data). Accounts: ROOT/orchestration/living-path/stack/accounts.json. Guide: stack/README.md. Never print passwords or tokens. Never run stack/reset.sh. Never touch the darb-* containers.
3. Use your own port and build folder from your card. Never write to frontend/dist or landing/dist.
4. The machine is short of memory. Prefix heavy commands with nice -n 10, keep one browser open at a time, close it when done, and do not build while your browser is open.
5. Stop only processes you started, by PID. Never pkill or killall.
6. Two other workers run at the same time. Write only to the files your card allows.
7. No Quran or hadith quotations. No invented numbers: a figure you did not measure is written as "not measured".
8. Do the work yourself, no subagents. Do not end your turn while a command still runs.
9. If blocked: stop that item, write the exact error, finish the other items. Do not invent a replacement.
