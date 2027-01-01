// Interleaved A/B LCP: each run alternates the two builds so machine load hits both equally.
// Usage: lcp-ab.mjs runsPerVariant width lang... ; A = 127.0.0.1:4175 (before), B = 127.0.0.1:4176 (after)
import fs from "node:fs";
import { chromium } from "/var/lib/t3-code/worktrees/Darb/t3-1b34d669-bce13f12653a3d62/e2e/node_modules/playwright/index.mjs";
const [,, runsArg, widthArg, ...langs] = process.argv;
const RUNS = Number(runsArg), width = Number(widthArg);
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));
const BASES = { before: "http://127.0.0.1:4175", after: "http://127.0.0.1:4176" };
const INIT = `window.__lcp = 0; new PerformanceObserver((l) => { for (const e of l.getEntries()) window.__lcp = e.startTime; }).observe({ type: "largest-contentful-paint", buffered: true });`;
const browser = await chromium.launch({ headless: true });
const out = [];
async function one(variant, lang) {
  const ctx = await browser.newContext({ viewport: { width, height: 844 } });
  await ctx.addInitScript(INIT);
  const page = await ctx.newPage();
  const cdp = await ctx.newCDPSession(page);
  await cdp.send("Network.enable");
  await cdp.send("Network.setCacheDisabled", { cacheDisabled: true });
  await cdp.send("Network.emulateNetworkConditions", { offline: false, latency: 150, downloadThroughput: 1.6 * 1024 * 1024 / 8, uploadThroughput: 750 * 1024 / 8 });
  await cdp.send("Emulation.setCPUThrottlingRate", { rate: 4 });
  await page.goto(`${BASES[variant]}/${lang}/`, { waitUntil: "load", timeout: 180000 });
  await sleep(4000);
  const lcp = await page.evaluate(() => Math.round(window.__lcp));
  await ctx.close();
  return lcp;
}
for (const lang of langs) for (let i = 0; i < RUNS; i++) {
  const order = i % 2 === 0 ? ["before", "after"] : ["after", "before"];
  for (const v of order) {
    const lcp = await one(v, lang);
    out.push({ lang, width, variant: v, run: i, lcp });
    console.log(lang, width, v, i, lcp);
  }
}
await browser.close();
fs.writeFileSync(`/tmp/t17-lcp-ab-${width}.json`, JSON.stringify(out, null, 1));
console.log("LCPAB_DONE", width);
