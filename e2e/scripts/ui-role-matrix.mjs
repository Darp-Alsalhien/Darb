import { chromium } from "playwright";
import { writeFileSync, mkdirSync } from "node:fs";
import { join } from "node:path";

const OUT = join("..", "gates", "full-role-audit", "findings");
const BASE = "http://localhost:3000";
const API = "http://localhost:8089";
const LOCALE = "en";

const USERS = [
  { role: "SUPER_ADMIN", email: "admin@darb.app", password: "P@ssw0rd1!" },
  { role: "MOSQUE_ADMIN", email: "mosque.admin@darb.app", password: "P@ssw0rd1!" },
  { role: "TEACHER", email: "teacher@darb.app", password: "Teacher123!" },
  { role: "STUDENT", email: "student@darb.app", password: "Student123!" },
  { role: "PARENT", email: "parent@darb.app", password: "Parent123!" },
];

const ROUTES = [
  { path: "/admin", allow: ["SUPER_ADMIN", "MOSQUE_ADMIN"] },
  { path: "/dashboard", allow: ["SUPER_ADMIN", "MOSQUE_ADMIN", "TEACHER", "STUDENT", "PARENT"] },
  { path: "/students", allow: ["SUPER_ADMIN", "MOSQUE_ADMIN", "TEACHER", "PARENT"] },
  { path: "/parent-students", allow: ["SUPER_ADMIN", "MOSQUE_ADMIN"] },
  { path: "/circles", allow: ["SUPER_ADMIN", "MOSQUE_ADMIN", "TEACHER", "STUDENT", "PARENT"] },
  { path: "/enrollments", allow: ["SUPER_ADMIN", "MOSQUE_ADMIN", "TEACHER"] },
  { path: "/attendance", allow: ["SUPER_ADMIN", "MOSQUE_ADMIN", "TEACHER", "STUDENT", "PARENT"] },
  { path: "/reports", allow: ["SUPER_ADMIN", "MOSQUE_ADMIN"] },
  { path: "/mosques", allow: ["SUPER_ADMIN", "MOSQUE_ADMIN"] },
  { path: "/mosque-admins", allow: ["SUPER_ADMIN"] },
  { path: "/teachers", allow: ["SUPER_ADMIN", "MOSQUE_ADMIN"] },
  { path: "/achievements", allow: ["SUPER_ADMIN", "MOSQUE_ADMIN", "TEACHER", "STUDENT", "PARENT"] },
  { path: "/notifications", allow: ["SUPER_ADMIN", "MOSQUE_ADMIN", "TEACHER", "STUDENT", "PARENT"] },
  { path: "/settings/profile", allow: ["SUPER_ADMIN", "MOSQUE_ADMIN", "TEACHER", "STUDENT", "PARENT"] },
  { path: "/messages", allow: [] },
  { path: "/payments", allow: [] },
];

async function apiLogin(email, password) {
  const res = await fetch(`${API}/api/v1/auth/login`, {
    method: "POST",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify({ email, password }),
  });
  const body = await res.json();
  if (!res.ok) throw new Error(`login ${email} ${res.status}`);
  return body.data;
}

async function seedSession(page, data) {
  await page.goto(`${BASE}/${LOCALE}/login`, { waitUntil: "networkidle" });
  await page.evaluate((d) => {
    localStorage.setItem("darb.accessToken", d.accessToken);
    localStorage.setItem("darb.refreshToken", d.refreshToken);
    localStorage.setItem(
      "darb.user",
      JSON.stringify({
        userId: d.userId,
        fullName: d.fullName,
        role: d.role,
        email: d.email,
      })
    );
  }, data);
}

/** Real UI Sign out — localStorage.clear alone leaves React auth hydrated. */
async function logoutViaUI(page) {
  const named = page.getByRole("button", { name: /User|Admin|Teacher|Student|Parent|Super/i });
  if (await named.count()) {
    await named.first().click({ timeout: 5000 });
  } else {
    const trigger = page.locator(
      'header button[data-slot="dropdown-menu-trigger"][aria-label]:not([aria-label="Open notifications"]):not([aria-label^="Language"])',
    );
    await trigger.last().click({ timeout: 5000 });
  }
  await page.getByRole("menuitem", { name: /sign out|log out|logout/i }).click();
  await page.waitForURL(/\/login(?:\?|$)/, { timeout: 20000 });
  try {
    await page.waitForLoadState("networkidle", { timeout: 15000 });
  } catch {
    /* ignore */
  }
}

function classify(finalUrl, requestedPath, expectedAllow) {
  const u = new URL(finalUrl);
  const path = u.pathname.replace(`/${LOCALE}`, "") || "/";
  const onForbidden = path.includes("/forbidden");
  const stillOnTarget = path === requestedPath || path.startsWith(`${requestedPath}/`);
  if (expectedAllow) {
    if (onForbidden) return { actual: "deny", verdict: "HIGH" };
    if (stillOnTarget) return { actual: "allow", verdict: "OK" };
    if (path.includes("/onboarding")) return { actual: "onboarding", verdict: "MED" };
    return { actual: `redirect:${path}`, verdict: "MED" };
  }
  if (onForbidden || !stillOnTarget) return { actual: "deny", verdict: "OK" };
  return { actual: "allow", verdict: "BLOCKER" };
}

async function main() {
  mkdirSync(OUT, { recursive: true });
  const browser = await chromium.launch({ headless: true });
  const page = await browser.newPage();
  const rows = [];
  const guest = [];

  await page.goto(`${BASE}/${LOCALE}/dashboard`, { waitUntil: "domcontentloaded" });
  try {
    await page.waitForLoadState("networkidle", { timeout: 15000 });
  } catch {
    /* ignore */
  }
  guest.push({ case: "guest-dashboard", url: page.url(), ok: page.url().includes("/login") });
  await page.goto(`${BASE}/${LOCALE}/register`, { waitUntil: "networkidle" });
  guest.push({
    case: "register",
    url: page.url(),
    ok: page.url().includes("/register"),
    heading: await page.getByRole("heading").first().textContent().catch(() => null),
  });

  for (const user of USERS) {
    const data = await apiLogin(user.email, user.password);
    await seedSession(page, data);
    await page.goto(`${BASE}/${LOCALE}/dashboard`, { waitUntil: "networkidle", timeout: 30000 });
    rows.push({
      role: user.role,
      path: "(seed-session)",
      expected: "allow",
      actual: page.url(),
      verdict: page.url().includes("/login") ? "BLOCKER" : "OK",
      url: page.url(),
    });
    for (const route of ROUTES) {
      const expectedAllow = route.allow.includes(user.role);
      await page.goto(`${BASE}/${LOCALE}${route.path}`, {
        waitUntil: "domcontentloaded",
        timeout: 30000,
      });
      await page.waitForTimeout(500);
      const cls = classify(page.url(), route.path, expectedAllow);
      const heading = await page.getByRole("heading").first().textContent().catch(() => null);
      rows.push({
        role: user.role,
        path: route.path,
        expected: expectedAllow ? "allow" : "deny",
        actual: cls.actual,
        verdict: cls.verdict,
        url: page.url(),
        heading,
      });
    }
  }

  // locale + real UI logout (not localStorage.clear alone)
  const teacher = await apiLogin("teacher@darb.app", "Teacher123!");
  await seedSession(page, teacher);
  await page.goto(`${BASE}/ar/circles`, { waitUntil: "networkidle" });
  const locale = { url: page.url(), heading: await page.getByRole("heading").first().textContent().catch(() => null) };
  await logoutViaUI(page);
  await page.goto(`${BASE}/${LOCALE}/dashboard`, { waitUntil: "domcontentloaded" });
  try {
    await page.waitForLoadState("networkidle", { timeout: 15000 });
  } catch {
    /* ignore */
  }
  const logout = { url: page.url(), ok: page.url().includes("/login") };

  await browser.close();

  const summary = {
    generatedAt: new Date().toISOString(),
    guest,
    locale,
    logout,
    counts: {
      OK: rows.filter((r) => r.verdict === "OK").length,
      MED: rows.filter((r) => r.verdict === "MED").length,
      HIGH: rows.filter((r) => r.verdict === "HIGH").length,
      BLOCKER: rows.filter((r) => r.verdict === "BLOCKER").length,
    },
    rows,
  };
  writeFileSync(join(OUT, "ui-role-matrix.json"), JSON.stringify(summary, null, 2));
  const md = [
    "# UI role matrix",
    "",
    `Generated: ${summary.generatedAt}`,
    "",
    "## Guest",
    ...guest.map((g) => `- ${g.case}: ok=${g.ok} url=${g.url} heading=${g.heading || ""}`),
    "",
    `## Locale ar/circles: ${locale.url} heading=${locale.heading}`,
    `## Logout blocks dashboard: ok=${logout.ok} url=${logout.url}`,
    "",
    `## Counts OK=${summary.counts.OK} MED=${summary.counts.MED} HIGH=${summary.counts.HIGH} BLOCKER=${summary.counts.BLOCKER}`,
    "",
    "| Role | Path | Expected | Actual | Verdict | Heading |",
    "|------|------|----------|--------|---------|---------|",
    ...rows.map(
      (r) =>
        `| ${r.role} | ${r.path} | ${r.expected} | ${r.actual} | ${r.verdict} | ${(r.heading || "").replace(/\|/g, "/")} |`
    ),
    "",
    "## Non-OK",
    ...rows
      .filter((r) => r.verdict !== "OK")
      .map((r) => `- **${r.verdict}** ${r.role} ${r.path} → ${r.actual} url=${r.url}`),
  ].join("\n");
  writeFileSync(join(OUT, "ui-role-matrix.md"), md);
  console.log(JSON.stringify({ guest, locale, logout, counts: summary.counts }));
  for (const r of rows.filter((x) => x.verdict !== "OK")) {
    console.log(`${r.verdict} ${r.role} ${r.path} ${r.actual} ${r.url}`);
  }
}

main().catch((e) => {
  console.error(e);
  process.exit(1);
});
