// Measure Source Sans 3 vs Liberation Sans (Arial-compatible) advance widths and vertical metrics in the browser.
import fs from "node:fs";
import { chromium } from "/var/lib/t3-code/worktrees/Darb/t3-1b34d669-bce13f12653a3d62/e2e/node_modules/playwright/index.mjs";
const src = "/tmp/t17-landing-src/src/i18n/locales";
const strings = { en: [], de: [] };
for (const l of ["en", "de"]) {
  const walk = (o) => { for (const v of Object.values(o)) typeof v === "string" ? strings[l].push(v) : v && typeof v === "object" && walk(v); };
  walk(JSON.parse(fs.readFileSync(`${src}/${l}.json`, "utf8")));
}
const browser = await chromium.launch({ headless: true });
const page = await browser.newPage();
await page.goto("http://127.0.0.1:4176/en/", { waitUntil: "load" });
await page.waitForTimeout(3000);
const out = await page.evaluate(async (strings) => {
  await document.fonts.load("400 16px 'Source Sans 3'");
  await document.fonts.load("600 16px 'Source Sans 3'");
  const c = document.createElement("canvas").getContext("2d");
  const measure = (font, text) => { c.font = font; return c.measureText(text); };
  const res = {};
  for (const [label, font] of [["SourceSans400", "400 16px 'Source Sans 3'"], ["SourceSans600", "600 16px 'Source Sans 3'"], ["Liberation", "400 16px 'Liberation Sans'"], ["DejaVuSans(sans-serif)", "400 16px sans-serif"]]) {
    let w = 0, n = 0;
    for (const lang of ["en", "de"]) for (const s of strings[lang]) { w += measure(font, s).width; n += s.length; }
    const m = measure(font, "Hxg");
    res[label] = { avgCharWidthPx: +(w / n).toFixed(3), totalWidthPx: +w.toFixed(1), ascentPx: m.fontBoundingBoxAscent, descentPx: m.fontBoundingBoxDescent };
  }
  return res;
}, strings);
console.log(JSON.stringify(out, null, 1));
const ss = out.SourceSans400.totalWidthPx, lib = out.Liberation.totalWidthPx;
console.log("size-adjust (SS/Liberation, whole en+de corpus):", (ss / lib * 100).toFixed(2) + "%");
console.log("size-adjust (SS600/Liberation):", (out.SourceSans600.totalWidthPx / lib * 100).toFixed(2) + "%");
await browser.close();
