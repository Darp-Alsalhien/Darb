// Screenshot the landing page after it has settled (same emulation as cls.mjs). Usage: shot.mjs base lang width out.png
import { chromium } from "/var/lib/t3-code/worktrees/Darb/t3-1b34d669-bce13f12653a3d62/e2e/node_modules/playwright/index.mjs";
const [,, base, lang, width, out] = process.argv;
const browser = await chromium.launch({ headless: true });
const ctx = await browser.newContext({ viewport: { width: Number(width), height: 844 } });
const page = await ctx.newPage();
const cdp = await ctx.newCDPSession(page);
await cdp.send("Network.enable");
await cdp.send("Network.setCacheDisabled", { cacheDisabled: true });
await cdp.send("Network.emulateNetworkConditions", { offline: false, latency: 150, downloadThroughput: 1.6 * 1024 * 1024 / 8, uploadThroughput: 750 * 1024 / 8 });
await cdp.send("Emulation.setCPUThrottlingRate", { rate: 4 });
await page.goto(`${base}/${lang}/`, { waitUntil: "load", timeout: 180000 });
await page.waitForTimeout(6000);
await page.evaluate(() => document.fonts.ready);
await page.screenshot({ path: out, fullPage: false, animations: "disabled" });
await browser.close();
console.log("saved", out);
