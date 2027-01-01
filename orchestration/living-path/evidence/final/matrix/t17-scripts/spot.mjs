// Spot check: page has content and axe runs passing checks (read only). Usage: spot.mjs <url> <statePath> <width>
import { chromium } from "/var/lib/t3-code/worktrees/Darb/t3-1b34d669-bce13f12653a3d62/e2e/node_modules/playwright/index.mjs";
const [,, url, state, width] = process.argv;
const browser = await chromium.launch({ headless: true });
const ctx = await browser.newContext({ viewport: { width: Number(width), height: 900 }, storageState: state || undefined });
const page = await ctx.newPage();
await page.goto(url, { waitUntil: "load", timeout: 60000 });
await page.waitForSelector("h1, main", { timeout: 15000 }).catch(() => {});
await page.waitForTimeout(2000);
await page.addScriptTag({ path: "/tmp/treasury.opy2sg/node_modules/axe-core/axe.min.js" });
const r = await page.evaluate(async () => {
  const x = await window.axe.run(document, { runOnly: { type: "tag", values: ["wcag2a", "wcag2aa", "wcag21a", "wcag21aa", "wcag22aa"] } });
  const n = (t) => x[t].reduce((a, v) => a + v.nodes.length, 0);
  return { url: location.pathname, h1: document.querySelector("h1")?.innerText?.slice(0, 60) ?? null, textLen: document.body.innerText.length, skeletons: document.querySelectorAll('[data-slot="skeleton"]').length, passes: x.passes.length, violations: x.violations.map((v) => `${v.id}/${v.impact}/${v.nodes.length}`), incomplete: n("incomplete") };
});
console.log(JSON.stringify(r));
await browser.close();
