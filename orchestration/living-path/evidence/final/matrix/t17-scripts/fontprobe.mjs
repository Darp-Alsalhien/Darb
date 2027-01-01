// Which text above the hero stage changes height when which web font loads. Read-only.
import { chromium } from "/var/lib/t3-code/worktrees/Darb/t3-1b34d669-bce13f12653a3d62/e2e/node_modules/playwright/index.mjs";
const [,, url, width] = process.argv;
const browser = await chromium.launch({ headless: true });
const ctx = await browser.newContext({ viewport: { width: Number(width), height: 844 } });
await ctx.addInitScript(() => {
  window.__tl = [];
  let last = "";
  const rect = (el) => { if (!el) return "-"; const b = el.getBoundingClientRect(); return `${Math.round(b.y)}+${Math.round(b.height)}`; };
  const tick = () => {
    const h1 = document.querySelector("h1");
    const p = h1 && h1.parentElement && h1.parentElement.nextElementSibling;
    const cta = document.querySelector("section.on-dark a[href*='webapp'], section.on-dark .mt-5.flex");
    const stage = document.querySelector(".hero-stage");
    const loaded = [...document.fonts].filter((f) => f.status === "loaded").map((f) => f.family + " " + f.weight).join(";");
    const sig = ["h1 " + rect(h1), "sub " + rect(p), "cta " + rect(cta), "stage " + rect(stage), "loaded: " + loaded].join(" | ");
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
for (const row of await page.evaluate(() => window.__tl)) console.log(row.t, row.sig);
await browser.close();
