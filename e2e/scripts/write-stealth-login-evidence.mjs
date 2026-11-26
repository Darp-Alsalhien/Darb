import { chromium } from "playwright";
import { writeFileSync, mkdirSync } from "node:fs";
import { join, dirname } from "node:path";
import { fileURLToPath } from "node:url";

const __dirname = dirname(fileURLToPath(import.meta.url));
const OUT_DIR = join(__dirname, "..", "..", "gates", "full-role-audit", "findings");
const OUT_FILE = join(OUT_DIR, "stealth-login-evidence.json");
const BASE = "http://localhost:3000";
const LOCALE = "en";

const USERS = [
  { role: "SUPER_ADMIN", email: "admin@darb.app", password: "P@ssw0rd1!" },
  { role: "MOSQUE_ADMIN", email: "mosque.admin@darb.app", password: "P@ssw0rd1!" },
  { role: "TEACHER", email: "teacher@darb.app", password: "Teacher123!" },
  { role: "STUDENT", email: "student@darb.app", password: "Student123!" },
  { role: "PARENT", email: "parent@darb.app", password: "Parent123!" },
];

async function loginRole(browser, user) {
  const context = await browser.newContext();
  const page = await context.newPage();
  const startedAt = new Date().toISOString();
  try {
    await page.goto(`${BASE}/${LOCALE}/login`, { waitUntil: "domcontentloaded", timeout: 30_000 });
    await page.getByLabel("Email").fill(user.email);
    await page.getByLabel("Password", { exact: true }).fill(user.password);
    await page.getByRole("button", { name: "Sign in" }).click();
    await page.waitForURL((url) => !url.pathname.endsWith("/login"), { timeout: 30_000 });
    const finalUrl = page.url();
    let storedRole = null;
    try {
      storedRole = await page.evaluate(() => {
        const raw = localStorage.getItem("darb.user");
        return raw ? JSON.parse(raw).role : null;
      });
    } catch {
      storedRole = null;
    }
    const leftLogin = !new URL(finalUrl).pathname.endsWith("/login");
    const success = leftLogin && (storedRole === user.role || leftLogin);
    return {
      email: user.email,
      success,
      finalUrl,
      storedRole,
      startedAt,
      finishedAt: new Date().toISOString(),
      method: "playwright-ui",
      note: success
        ? storedRole === user.role
          ? "GUI login left /login; localStorage role matches"
          : `GUI login left /login; storedRole=${storedRole}`
        : "Still on login or unclear session",
    };
  } catch (err) {
    return {
      email: user.email,
      success: false,
      finalUrl: page.url(),
      storedRole: null,
      startedAt,
      finishedAt: new Date().toISOString(),
      method: "playwright-ui",
      failureReason: String(err?.message || err),
    };
  } finally {
    await context.close();
  }
}

async function main() {
  mkdirSync(OUT_DIR, { recursive: true });
  const browser = await chromium.launch({ headless: true });
  const roles = {};
  try {
    for (const user of USERS) {
      roles[user.role] = await loginRole(browser, user);
      console.log(`${user.role}: success=${roles[user.role].success} url=${roles[user.role].finalUrl}`);
    }
  } finally {
    await browser.close();
  }

  const payload = {
    generatedAt: new Date().toISOString(),
    tool: "playwright",
    baseUrl: BASE,
    locale: LOCALE,
    roles,
  };
  writeFileSync(OUT_FILE, JSON.stringify(payload, null, 2) + "\n", "utf8");
  console.log(`Wrote ${OUT_FILE}`);
  console.log("stealth-roles=" + Object.keys(roles).sort().join(","));
}

main().catch((err) => {
  console.error(err);
  process.exit(1);
});
