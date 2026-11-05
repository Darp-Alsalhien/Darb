import { chromium } from "playwright";

const cdpUrl = process.env.CDP_URL || "http://127.0.0.1:64968";

const browser = await chromium.connectOverCDP(cdpUrl);
const contexts = browser.contexts();
let page = null;
for (const ctx of contexts) {
  for (const p of ctx.pages()) {
    if (p.url().includes("flow.google.com")) {
      page = p;
      break;
    }
  }
  if (page) break;
}
if (!page) {
  console.log("NO_FLOW_PAGE");
  console.log(
    "PAGES",
    contexts.flatMap((c) => c.pages().map((p) => p.url())).join(" | "),
  );
  process.exit(2);
}

await page.bringToFront();
const btn = page.getByRole("button", { name: "Start generation" });
await btn.waitFor({ state: "visible", timeout: 10000 });
const enabled = await btn.isEnabled();
console.log("ENABLED", enabled);
if (!enabled) {
  process.exit(3);
}

// Real Playwright mouse → typically isTrusted:true
await btn.click({ force: false, timeout: 10000 });
await page.waitForTimeout(2500);

const trustProbe = await page.evaluate(() => {
  const pm = document.querySelector(".ProseMirror");
  const busy =
    document.body.innerText.includes("Generating") ||
    document.body.innerText.includes("Thinking") ||
    !!document.querySelector("[aria-busy=true]");
  return {
    promptLen: pm?.innerText?.length || 0,
    busy,
    bodySnippet: document.body.innerText.slice(0, 400),
  };
});
console.log("AFTER", JSON.stringify(trustProbe));
await browser.close();
