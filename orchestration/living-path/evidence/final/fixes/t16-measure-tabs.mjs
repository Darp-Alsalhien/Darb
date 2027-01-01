// Measures every bottom tab label (role x locale x width). Prints a JSON table to stdout.
// A label is cut when scrollWidth > clientWidth (the span truncates with an ellipsis).
// Usage: node t16-measure-tabs.mjs <e2e dir> <base url>   (never prints passwords)
import { readFileSync } from "node:fs";
import { createRequire } from "node:module";
import path from "node:path";

const [e2eDir, baseURL] = process.argv.slice(2);
const require = createRequire(path.join(e2eDir, "package.json"));
const { chromium } = require("playwright");

const ROOT = path.resolve(e2eDir, "..");
const accounts = JSON.parse(
  readFileSync(path.join(ROOT, "orchestration/living-path/stack/accounts.json"), "utf8").replace(/^\uFEFF/, ""),
);
const roles = ["super_admin", "mosque_admin", "teacher", "student", "parent"];
const locales = ["en", "ar", "de"];
const widths = [390, 360];

const browser = await chromium.launch();
const rows = [];
try {
  for (const role of roles) {
    const account = accounts.find((a) => a.role === role);
    const context = await browser.newContext({ viewport: { width: 390, height: 844 } });
    const page = await context.newPage();
    await page.goto(`${baseURL}/en/login`);
    await page.getByLabel("Email").fill(account.email);
    await page.getByLabel("Password", { exact: true }).fill(account.password);
    await page.getByRole("button", { name: "Sign in" }).click();
    await page.waitForURL((url) => !url.pathname.endsWith("/login"), { timeout: 30_000 });

    for (const width of widths) {
      await page.setViewportSize({ width, height: 844 });
      for (const locale of locales) {
        await page.goto(`${baseURL}/${locale}/dashboard`);
        const bar = page.locator("nav.fixed.bottom-0");
        await bar.waitFor({ state: "visible", timeout: 30_000 });
        // Let the app settle (profile load, lazy shell) before measuring.
        await page.waitForLoadState("networkidle").catch(() => {});
        const items = await bar.locator("a, button").evaluateAll((els) =>
          els.map((el) => {
            const span = el.querySelector("span");
            return {
              visible: span ? span.getAttribute("class")?.includes("truncate") ?? false : false,
              label: (span?.textContent ?? "").trim(),
              aria: el.getAttribute("aria-label"),
              scrollWidth: span ? span.scrollWidth : 0,
              clientWidth: span ? span.clientWidth : 0,
            };
          }),
        );
        for (const item of items) {
          rows.push({
            role,
            width,
            locale,
            label: item.label,
            aria: item.aria,
            scrollWidth: item.scrollWidth,
            clientWidth: item.clientWidth,
            cut: item.scrollWidth > item.clientWidth,
          });
        }
      }
    }
    await context.close();
  }
} finally {
  await browser.close();
}

console.log(JSON.stringify(rows, null, 1));
