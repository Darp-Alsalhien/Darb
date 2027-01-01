// LCP with the element that produced it, same emulation. Usage: lcp.mjs base runs width lang...
import { chromium } from "/var/lib/t3-code/worktrees/Darb/t3-1b34d669-bce13f12653a3d62/e2e/node_modules/playwright/index.mjs";
const [,, base, runsArg, widthArg, ...langs] = process.argv;
const RUNS = Number(runsArg), width = Number(widthArg);
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));
const INIT = `window.__lcp = 0; window.__el = "";
  new PerformanceObserver((l) => { for (const e of l.getEntries()) { window.__lcp = e.startTime; window.__el = (e.element ? e.element.tagName + "." + (e.element.className && e.element.className.baseVal === undefined ? String(e.element.className).slice(0,40) : "") + " " + (e.element.innerText || "").slice(0,30) : e.url || "?"); } })
  .observe({ type: "largest-contentful-paint", buffered: true });`;
const browser = await chromium.launch({ headless: true });
for (const lang of langs) {
  const vals = [], els = new Set();
  for (let i = 0; i < RUNS; i++) {
    const ctx = await browser.newContext({ viewport: { width, height: 844 } });
    await ctx.addInitScript(INIT);
    const page = await ctx.newPage();
    const cdp = await ctx.newCDPSession(page);
    await cdp.send("Network.enable");
    await cdp.send("Network.setCacheDisabled", { cacheDisabled: true });
    await cdp.send("Network.emulateNetworkConditions", { offline: false, latency: 150, downloadThroughput: 1.6 * 1024 * 1024 / 8, uploadThroughput: 750 * 1024 / 8 });
    await cdp.send("Emulation.setCPUThrottlingRate", { rate: 4 });
    await page.goto(`${base}/${lang}/`, { waitUntil: "load", timeout: 180000 });
    await sleep(5000);
    const m = await page.evaluate(() => ({ lcp: Math.round(window.__lcp), el: window.__el }));
    vals.push(m.lcp); els.add(m.el);
    await ctx.close();
  }
  const s = [...vals].sort((a, b) => a - b);
  console.log(lang, width, "lcp runs", vals.join(","), "median", s[Math.floor(s.length / 2)], "elements", [...els].join(" || "));
}
await browser.close();
