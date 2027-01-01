// T17 layout-shift measurement for the landing page. Same emulation as T12b speed.mjs
// (CPU x4, 1.6 Mbit/s down, 750 kbit/s up, 150 ms latency). Logs every layout-shift entry
// with its value, time, and for each source: selector, text, and rectangles before/after.
import fs from "node:fs";
import { chromium } from "/var/lib/t3-code/worktrees/Darb/t3-1b34d669-bce13f12653a3d62/e2e/node_modules/playwright/index.mjs";

const [,, base, outFile, labelArg] = process.argv;
const LANGS = ["en", "ar", "de"];
const WIDTHS = [390, 1440];
const RUNS = 3;
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));
const median = (xs) => { const s = [...xs].sort((a, b) => a - b); return s[Math.floor(s.length / 2)]; };

const INIT = `
  window.__lcp = 0; window.__cls = 0; window.__shifts = [];
  new PerformanceObserver((l) => { for (const e of l.getEntries()) window.__lcp = e.startTime; })
    .observe({ type: "largest-contentful-paint", buffered: true });
  const selPath = (el) => {
    if (!el || !el.tagName) return "(none)";
    const parts = [];
    let n = el;
    for (let i = 0; n && i < 6 && n.nodeType === 1; i++) {
      let s = n.tagName.toLowerCase();
      if (n.id) s += "#" + n.id;
      else if (typeof n.className === "string" && n.className.trim()) s += "." + n.className.trim().split(/\\s+/).slice(0, 2).join(".");
      parts.unshift(s);
      n = n.parentElement;
    }
    return parts.join(" > ");
  };
  const rect = (r) => r ? { x: Math.round(r.x), y: Math.round(r.y), w: Math.round(r.width), h: Math.round(r.height) } : null;
  new PerformanceObserver((l) => {
    for (const e of l.getEntries()) {
      if (e.hadRecentInput) continue;
      window.__cls += e.value;
      window.__shifts.push({
        value: Number(e.value.toFixed(5)),
        startMs: Math.round(e.startTime),
        cumulative: Number(window.__cls.toFixed(5)),
        sources: (e.sources || []).map((s) => ({
          node: selPath(s.node),
          text: s.node && s.node.innerText ? s.node.innerText.trim().slice(0, 60) : "",
          previousRect: rect(s.previousRect),
          currentRect: rect(s.currentRect),
        })),
      });
    }
  }).observe({ type: "layout-shift", buffered: true });
`;

async function runOnce(browser, url, width) {
  const ctx = await browser.newContext({ viewport: { width, height: 844 } });
  await ctx.addInitScript(INIT);
  const page = await ctx.newPage();
  const cdp = await ctx.newCDPSession(page);
  await cdp.send("Network.enable");
  await cdp.send("Network.setCacheDisabled", { cacheDisabled: true });
  await cdp.send("Network.emulateNetworkConditions", {
    offline: false, latency: 150, downloadThroughput: 1.6 * 1024 * 1024 / 8, uploadThroughput: 750 * 1024 / 8,
  });
  await cdp.send("Emulation.setCPUThrottlingRate", { rate: 4 });
  await page.goto(url, { waitUntil: "load", timeout: 180000 });
  await sleep(5000);
  const m = await page.evaluate(() => ({
    lcp: Math.round(window.__lcp), cls: Number(window.__cls.toFixed(4)), shifts: window.__shifts,
    fontsReady: document.fonts.status,
  }));
  await ctx.close();
  return m;
}

const browser = await chromium.launch({ headless: true });
const result = { label: labelArg || "", base, profile: "emulated: CPU x4, 1.6 Mbit/s down, 750 kbit/s up, 150 ms latency, cache disabled", cells: {} };
for (const width of WIDTHS) for (const lang of LANGS) {
  const key = `${lang}-${width}`;
  const runs = [];
  for (let i = 0; i < RUNS; i++) {
    const r = await runOnce(browser, `${base}/${lang}/`, width);
    runs.push(r);
    console.log(key, "run", i + 1, "cls", r.cls, "lcp", r.lcp, "shifts", r.shifts.length);
  }
  result.cells[key] = {
    clsRuns: runs.map((r) => r.cls),
    medianCls: Number(median(runs.map((r) => r.cls)).toFixed(4)),
    lcpRuns: runs.map((r) => r.lcp),
    medianLcp: median(runs.map((r) => r.lcp)),
    shifts: runs.map((r) => r.shifts),
  };
}
await browser.close();
fs.writeFileSync(outFile, JSON.stringify(result, null, 2));
console.log("wrote", outFile);
