// Sample the hero stage and page state every animation frame from navigation start. Read-only.
import { chromium } from "/var/lib/t3-code/worktrees/Darb/t3-1b34d669-bce13f12653a3d62/e2e/node_modules/playwright/index.mjs";
const [,, url, width] = process.argv;
const browser = await chromium.launch({ headless: true });
const ctx = await browser.newContext({ viewport: { width: Number(width), height: 844 } });
await ctx.addInitScript(() => {
  window.__tl = [];
  let last = "";
  const tick = () => {
    const s = document.querySelector(".hero-stage");
    const box = s && s.firstElementChild && s.firstElementChild.firstElementChild;
    const r = (el) => { if (!el) return "-"; const b = el.getBoundingClientRect(); return `${Math.round(b.x)},${Math.round(b.y)},${Math.round(b.width)}x${Math.round(b.height)}`; };
    const sig = [document.readyState, document.styleSheets.length, document.fonts.status, s ? s.getAttribute("data-stage") : "none", r(s), r(box), box ? box.tagName + ":" + box.className.slice(0, 20) : ""].join("|");
    if (sig !== last) { last = sig; window.__tl.push({ t: Math.round(performance.now()), sig }); }
    requestAnimationFrame(tick);
  };
  requestAnimationFrame(tick);
});
const page = await ctx.newPage();
const cdp = await ctx.newCDPSession(page);
await cdp.send("Network.enable");
await cdp.send("Network.setCacheDisabled", { cacheDisabled: true });
await cdp.send("Network.emulateNetworkConditions", { offline: false, latency: 150, downloadThroughput: 1.6 * 1024 * 1024 / 8, uploadThroughput: 750 * 1024 / 8 });
await cdp.send("Emulation.setCPUThrottlingRate", { rate: 4 });
await page.goto(url, { waitUntil: "load", timeout: 180000 });
await page.waitForTimeout(4000);
const tl = await page.evaluate(() => window.__tl);
for (const row of tl) console.log(row.t, row.sig);
await browser.close();
