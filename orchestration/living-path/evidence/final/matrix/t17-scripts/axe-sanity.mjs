import { chromium } from "/var/lib/t3-code/worktrees/Darb/t3-1b34d669-bce13f12653a3d62/e2e/node_modules/playwright/index.mjs";
const browser = await chromium.launch({ headless: true });
const page = await browser.newPage();
await page.goto("http://localhost:4176/en/", { waitUntil: "load" });
await page.waitForTimeout(2000);
await page.addScriptTag({ path: "/tmp/treasury.opy2sg/node_modules/axe-core/axe.min.js" });
const r = await page.evaluate(async () => {
  const bad = document.createElement("div");
  bad.innerHTML = '<img src="data:image/gif;base64,R0lGODlhAQABAAAAACw=" style="width:20px;height:20px"><p style="color:#aaa;background:#fff;font-size:14px">Low contrast sample text</p>';
  document.body.appendChild(bad);
  const x = await window.axe.run(document, { runOnly: { type: "tag", values: ["wcag2a", "wcag2aa", "wcag21a", "wcag21aa", "wcag22aa"] }, resultTypes: ["violations"] });
  return x.violations.map((v) => `${v.id}:${v.impact}:${v.nodes.length}`);
});
console.log("injected violations detected:", r.join(", "));
await browser.close();
