// T17 axe scan. Usage: axe-scan.mjs <landing|web> <outDir>
// landing: http://localhost:4176 (no login). web: http://localhost:4175 (logins through the real form).
// Read-only: GETs and logins only. Counts are axe node counts per impact; per-rule detail goes to axe-findings.json.
import fs from "node:fs";
import path from "node:path";
import { chromium } from "/var/lib/t3-code/worktrees/Darb/t3-1b34d669-bce13f12653a3d62/e2e/node_modules/playwright/index.mjs";

const [,, mode, outDir] = process.argv;
const ROOT = "/var/lib/t3-code/worktrees/Darb/t3-1b34d669-bce13f12653a3d62";
const AXE = "/tmp/treasury.opy2sg/node_modules/axe-core/axe.min.js";
const TAGS = ["wcag2a", "wcag2aa", "wcag21a", "wcag21aa", "wcag22aa"];
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));
const LOG = `${outDir}/axe-scan.log`;
const log = (m) => fs.appendFileSync(LOG, `${new Date().toISOString()} ${m}\n`);
fs.mkdirSync(outDir, { recursive: true });
const accounts = JSON.parse(fs.readFileSync(`${ROOT}/orchestration/living-path/stack/accounts.json`, "utf8").replace(/^\uFEFF/, ""));
const byName = Object.fromEntries(accounts.map((a) => [a.email.split("@")[0], a]));
const pagesCfg = JSON.parse(fs.readFileSync(`${ROOT}/orchestration/living-path/evidence/final/matrix/pages.json`, "utf8").replace(/^\uFEFF/, ""));
const WEB = "http://localhost:4175";
const LAND = "http://localhost:4176";
const LANGS = pagesCfg.langs;

// Build the combination list.
const combos = [];
if (mode === "landing") {
  for (const lang of LANGS) for (const width of [390, 1440]) combos.push({ role: "landing", account: "-", page: "/", lang, width, url: `${LAND}/${lang}/`, needsLogin: false });
} else {
  for (const [role, cfg] of Object.entries(pagesCfg.roles)) {
    if (role === "landing") continue;
    for (const account of cfg.accounts) for (const page of cfg.pages) for (const lang of LANGS) for (const width of pagesCfg.appWidths)
      combos.push({ role, account, page, lang, width, url: `${WEB}/${lang}${page}`, needsLogin: account !== "-" });
  }
  // Extra rows from the card: /onboarding as parent.none, one child page of parent.two (child id found at run time).
  for (const lang of LANGS) for (const width of pagesCfg.appWidths) combos.push({ role: "parent", account: "parent.none", page: "/onboarding", lang, width, url: `${WEB}/${lang}/onboarding`, needsLogin: true, extra: true });
}

const browser = await chromium.launch({ headless: true });
const accountCtx = new Map();

async function loginContext(name) {
  const acct = byName[name];
  const ctx = await browser.newContext({ viewport: { width: 1440, height: 900 } });
  const page = await ctx.newPage();
  for (let attempt = 1; attempt <= 5; attempt++) {
    await page.goto(`${WEB}/en/login`, { waitUntil: "load", timeout: 60000 });
    await page.waitForSelector("#login-email", { timeout: 30000 });
    await page.fill("#login-email", acct.email);
    await page.fill("#login-password", acct.password);
    const resP = page.waitForResponse((r) => r.url().includes("/api/v1/auth/login") && r.request().method() === "POST", { timeout: 30000 }).catch(() => null);
    await page.locator('button[type="submit"]').first().click();
    const res = await resP;
    const status = res ? res.status() : 0;
    log(`login ${name} attempt ${attempt} status ${status}`);
    if (status === 200) {
      await page.waitForURL((u) => !new URL(u).pathname.includes("/login"), { timeout: 20000 }).catch(() => {});
      return ctx;
    }
    if (status === 429) { await sleep(60000); continue; }
    await ctx.close();
    throw new Error(`login ${name} failed with status ${status}`);
  }
  await ctx.close();
  throw new Error(`login ${name} rate-limited`);
}

async function getCtx(name) {
  if (!accountCtx.has(name)) accountCtx.set(name, await loginContext(name));
  return accountCtx.get(name);
}

// Find a child id for parent.two from the dashboard links (read only).
if (mode === "web") {
  const ctx = await getCtx("parent.two");
  const p = await ctx.newPage();
  await p.goto(`${WEB}/en/dashboard`, { waitUntil: "load", timeout: 60000 });
  await p.waitForTimeout(3000);
  const hrefs = await p.$$eval("a[href*='/family/']", (as) => as.map((a) => a.getAttribute("href")));
  await p.close();
  const m = hrefs.map((h) => h.match(/\/family\/([0-9a-f-]{36})/)).find(Boolean);
  if (!m) throw new Error("no /family/ link on parent.two dashboard");
  const childId = m[1];
  log(`parent.two child id ${childId}`);
  for (const c of combos) if (c.extra && c.page === "/onboarding") { /* keep */ }
  for (const lang of LANGS) for (const width of pagesCfg.appWidths)
    combos.push({ role: "parent", account: "parent.two", page: `/family/${childId}`, lang, width, url: `${WEB}/${lang}/family/${childId}`, needsLogin: true, extra: true });
}

const CSV = `${outDir}/axe.csv`;
fs.writeFileSync(CSV, "role,account,page,lang,width,serious,critical,moderate\n");
const findings = [];
const scanErrors = [];
let done = 0;

async function waitLoaded(page) {
  try { await page.waitForSelector("h1, main", { timeout: 15000 }); } catch { /* checked by axe result anyway */ }
  for (let i = 0; i < 40; i++) {
    const n = await page.evaluate(() => [...document.querySelectorAll('[data-slot="skeleton"]')].filter((e) => { const r = e.getBoundingClientRect(); return r.width > 0 && r.height > 0; }).length);
    if (n === 0) break;
    await sleep(500);
  }
  await page.waitForLoadState("networkidle", { timeout: 8000 }).catch(() => {});
  await sleep(1500);
}

for (const c of combos) {
  let row = { serious: "", critical: "", moderate: "" };
  let err = null;
  try {
    const ctx = c.needsLogin ? await getCtx(c.account) : await browser.newContext({ viewport: { width: c.width, height: 900 } });
    const page = await ctx.newPage();
    await page.setViewportSize({ width: c.width, height: 900 });
    try {
      await page.goto(c.url, { waitUntil: "load", timeout: 60000 });
      await waitLoaded(page);
      await page.addScriptTag({ path: AXE });
      const res = await page.evaluate(async (tags) => {
        const r = await window.axe.run(document, { runOnly: { type: "tag", values: tags }, resultTypes: ["violations"] });
        return {
          axeVersion: window.axe.version,
          url: location.href,
          lang: document.documentElement.lang,
          dir: document.documentElement.dir,
          violations: r.violations.map((v) => ({
            id: v.id, impact: v.impact, help: v.help, helpUrl: v.helpUrl, tags: v.tags,
            nodes: v.nodes.map((n) => ({
              target: n.target.map(String).join(" "),
              html: n.html.slice(0, 240),
              summary: (n.failureSummary || "").slice(0, 400),
              contrast: (() => {
                const d = (n.any || []).concat(n.all || []).map((x) => x.data).find((x) => x && x.fgColor);
                return d ? { fg: d.fgColor, bg: d.bgColor, ratio: d.contrastRatio, expected: d.expectedContrastRatio } : null;
              })(),
            })),
          })),
        };
      }, TAGS);
      let s = 0, cr = 0, m = 0;
      for (const v of res.violations) {
        const n = v.nodes.length;
        if (v.impact === "serious") s += n;
        else if (v.impact === "critical") cr += n;
        else if (v.impact === "moderate") m += n;
        for (const node of v.nodes) {
          // Contrast of the same text is one cause; keep all nodes, they are listed per rule.
        }
        if (v.impact === "serious" || v.impact === "critical" || v.impact === "moderate") {
          findings.push({ role: c.role, account: c.account, page: c.page, lang: c.lang, width: c.width, url: c.url, finalUrl: res.url, rule: v.id, impact: v.impact, help: v.help, helpUrl: v.helpUrl, nodeCount: n, nodes: v.nodes });
        }
      }
      row = { serious: s, critical: cr, moderate: m };
      if (res.lang !== c.lang) log(`WARN lang attr ${res.lang} for ${c.url}`);
    } finally {
      await page.close();
      if (!c.needsLogin) await ctx.close();
    }
  } catch (e) {
    err = String(e.message).split("\n")[0];
    scanErrors.push({ ...c, error: err });
    row = { serious: "", critical: "", moderate: "" };
  }
  fs.appendFileSync(CSV, [c.role, c.account, c.page, c.lang, c.width, row.serious, row.critical, row.moderate].join(",") + "\n");
  done += 1;
  log(`row ${done} ${c.role} ${c.account} ${c.page} ${c.lang} ${c.width} serious=${row.serious} critical=${row.critical} moderate=${row.moderate}${err ? " ERROR " + err : ""}`);
}

fs.writeFileSync(`${outDir}/axe-findings.json`, JSON.stringify({ tags: TAGS, rows: combos.length, scanErrors, findings }, null, 1));
await browser.close();
log(`DONE rows=${combos.length} scanErrors=${scanErrors.length}`);
console.log("DONE", combos.length, "rows; scan errors", scanErrors.length);
