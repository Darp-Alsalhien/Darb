// T16 axe scan: super admin, /admin and /achievements, en/ar/de, 390 and 1440. Writes t16-axe-results.json.
import { readFileSync, writeFileSync } from "node:fs";

import { loginViaUI } from "../../../../../e2e/helpers/auth.ts";
import { expect, test } from "../../../../../e2e/helpers/test.ts";

const OUT = "/var/lib/t3-code/worktrees/Darb/t3-1b34d669-bce13f12653a3d62/orchestration/living-path/evidence/final/fixes";
const AXE = "/tmp/treasury.opy2sg/node_modules/axe-core/axe.min.js";
const superAdmin = (JSON.parse(readFileSync("/var/lib/t3-code/worktrees/Darb/t3-1b34d669-bce13f12653a3d62/orchestration/living-path/stack/accounts.json", "utf8").replace(/^\uFEFF/, "")) as { email: string; password: string; role: string }[]).find((a) => a.role === "super_admin")!;

type Row = { page: string; locale: string; width: number; serious: number; critical: number; ids: string[] };

test("axe super admin pages en ar de at 390 and 1440", async ({ page }) => {
  await loginViaUI(page, superAdmin.email, superAdmin.password);
  const rows: Row[] = [];
  for (const width of [390, 1440]) {
    await page.setViewportSize({ width, height: 900 });
    for (const locale of ["en", "ar", "de"]) {
      for (const path of ["admin", "achievements"]) {
        await page.goto(`/${locale}/${path}`);
        await page.waitForLoadState("networkidle").catch(() => {});
        await page.waitForTimeout(800);
        await page.addScriptTag({ path: AXE });
        const result = await page.evaluate(async () => {
          // eslint-disable-next-line @typescript-eslint/no-explicit-any
          const r = await (window as any).axe.run(document);
          return r.violations.map((v: { id: string; impact: string; nodes: unknown[] }) => ({ id: v.id, impact: v.impact, nodes: v.nodes.length }));
        });
        const serious = result.filter((v: { impact: string }) => v.impact === "serious");
        const critical = result.filter((v: { impact: string }) => v.impact === "critical");
        rows.push({
          page: `/${path}`, locale, width,
          serious: serious.length, critical: critical.length,
          ids: result.map((v: { id: string; impact: string; nodes: number }) => `${v.impact}:${v.id}(${v.nodes})`),
        });
      }
    }
  }
  writeFileSync(`${OUT}/t16-axe-results.json`, JSON.stringify(rows, null, 2) + "\n");
  console.log(rows.map((r) => `${r.width} ${r.locale} ${r.page} serious=${r.serious} critical=${r.critical} ${r.ids.join(" ")}`).join("\n"));
  expect(rows.length).toBe(12);
});
