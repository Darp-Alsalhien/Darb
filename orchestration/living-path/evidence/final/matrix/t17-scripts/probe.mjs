// Probe the hero stage over time (phone, same emulation). Read-only.
import { chromium } from "/var/lib/t3-code/worktrees/Darb/t3-1b34d669-bce13f12653a3d62/e2e/node_modules/playwright/index.mjs";
const [,, url, width] = process.argv;
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));
const browser = await chromium.launch({ headless: true });
const ctx = await browser.newContext({ viewport: { width: Number(width), height: 844 } });
const page = await ctx.newPage();
const cdp = await ctx.newCDPSession(page);
await cdp.send("Network.enable");
await cdp.send("Network.setCacheDisabled", { cacheDisabled: true });
await cdp.send("Network.emulateNetworkConditions", { offline: false, latency: 150, downloadThroughput: 1.6 * 1024 * 1024 / 8, uploadThroughput: 750 * 1024 / 8 });
await cdp.send("Emulation.setCPUThrottlingRate", { rate: 4 });
await page.goto(url, { waitUntil: "load", timeout: 180000 });
const snap = () => page.evaluate(() => {
  const s = document.querySelector(".hero-stage");
  if (!s) return { missing: true };
  const inner = s.firstElementChild;
  const box = inner && inner.firstElementChild;
  const r = (el) => { if (!el) return null; const b = el.getBoundingClientRect(); return [Math.round(b.y), Math.round(b.width), Math.round(b.height)]; };
  const cs = box ? getComputedStyle(box) : null;
  return { stage: s.getAttribute("data-stage"), stageRect: r(s), innerRect: r(inner), boxRect: r(box), boxAspect: cs && cs.aspectRatio, boxTag: box && box.tagName, boxClass: box && box.className.slice(0, 80), fontsStatus: document.fonts.status, loadedFonts: [...document.fonts].filter(f => f.status === "loaded").length, cls: window.__c };
});
for (const t of [0, 600, 1200, 2000, 3500, 6000]) {
  await sleep(t === 0 ? 0 : 0);
  console.log("t", t, JSON.stringify(await snap()));
  await sleep(t === 6000 ? 0 : 1000);
}
await browser.close();
