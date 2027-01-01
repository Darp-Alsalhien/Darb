// Evidence screenshots for T16 (throwaway, not part of the e2e suite).
import { readFileSync, writeFileSync } from "node:fs";
import { join } from "node:path";

import { E2E_PASSWORD, registerUser, uniqueEmail } from "../../../../../e2e/helpers/api.ts";
import { loginViaUI } from "../../../../../e2e/helpers/auth.ts";
import { createStudent, uniqueName } from "../../../../../e2e/helpers/flows.ts";
import { expect, test } from "../../../../../e2e/helpers/test.ts";
import { createMosqueAdminWithMosque } from "../../../../../e2e/helpers/users.ts";

const superAdmin = (JSON.parse(readFileSync("/var/lib/t3-code/worktrees/Darb/t3-1b34d669-bce13f12653a3d62/orchestration/living-path/stack/accounts.json", "utf8").replace(/^\uFEFF/, "")) as { email: string; password: string; role: string }[]).find((a) => a.role === "super_admin")!;
const OUT = "/var/lib/t3-code/worktrees/Darb/t3-1b34d669-bce13f12653a3d62/orchestration/living-path/evidence/final/fixes";
const PROFILE_URL = "**/api/v1/me/profile";
const ERROR_TITLE = "Something went wrong";
const SLOW = { timeout: 20_000 };

/** Waits for entrance animations (auth-stagger) so the screenshot is not taken at opacity 0. */
async function settle(page: import("../../../../../e2e/helpers/test.ts").Page) {
  await page.evaluate(() => Promise.all(document.getAnimations().map((a) => a.finished)).then(() => undefined));
}

async function profileFails(page: import("../../../../../e2e/helpers/test.ts").Page) {
  await page.route(PROFILE_URL, (route) =>
    route.fulfill({ status: 500, contentType: "application/json", body: '{"success":false,"message":"Server error"}' }),
  );
}

test("error page en 1440", async ({ page }) => {
  const admin = await createMosqueAdminWithMosque();
  const student = await createStudent(admin, uniqueName("Shot Student EN"));
  await loginViaUI(page, student.email);
  await profileFails(page);
  await page.setViewportSize({ width: 1440, height: 900 });
  await page.goto("/en/dashboard");
  await expect(page.getByText(ERROR_TITLE)).toBeVisible(SLOW);
  await settle(page);
  await page.screenshot({ path: join(OUT, "t16-error-en-1440.png") });
});

test("error page ar 390 and de 390", async ({ page }) => {
  const admin = await createMosqueAdminWithMosque();
  const student = await createStudent(admin, uniqueName("Shot Student AR DE"));
  await loginViaUI(page, student.email);
  await profileFails(page);
  await page.setViewportSize({ width: 390, height: 844 });
  await page.goto("/ar/dashboard");
  await expect(page.getByText("حدث خطأ ما")).toBeVisible(SLOW);
  await settle(page);
  await page.screenshot({ path: join(OUT, "t16-error-ar-390.png") });
  await page.goto("/de/dashboard");
  await expect(page.getByText("Etwas ist schiefgelaufen")).toBeVisible(SLOW);
  await settle(page);
  await page.screenshot({ path: join(OUT, "t16-error-de-390.png") });
});

test("onboarding card en 1440 and ar 390, with spacing", async ({ page }) => {
  const email = uniqueEmail("shot-onboarding-student");
  await registerUser({ email, fullName: "E2E Onboarding Shot", role: "student" });
  await loginViaUI(page, email);
  await expect(page).toHaveURL(/\/en\/onboarding/, SLOW);
  await page.setViewportSize({ width: 1440, height: 900 });
  await expect(page.getByText("Choose your mosque")).toBeVisible(SLOW);
  const spacing = await page.evaluate(() => {
    const title = [...document.querySelectorAll('[data-slot="card-title"]')].find(
      (e) => e.textContent?.trim() === "Choose your mosque",
    );
    const header = title!.closest('[data-slot="card-header"]') as HTMLElement;
    const desc = header.querySelector('[data-slot="card-description"]') as HTMLElement;
    const content = header.nextElementSibling as HTMLElement;
    const hb = header.getBoundingClientRect();
    const style = getComputedStyle(header);
    return {
      descriptionToRule: hb.bottom - parseFloat(style.borderBottomWidth) - desc.getBoundingClientRect().bottom,
      ruleToContent: content.getBoundingClientRect().top - hb.bottom,
      headerPaddingBottom: style.paddingBottom,
    };
  });
  writeFileSync(join(OUT, "t16-card-spacing-en-1440.json"), JSON.stringify(spacing, null, 2) + "\n");
  await settle(page);
  await page.screenshot({ path: join(OUT, "t16-onboarding-en-1440.png") });

  await page.goto("/ar/onboarding");
  await page.setViewportSize({ width: 390, height: 844 });
  await expect(page.locator('[data-slot="card-header"]').first()).toBeVisible(SLOW);
  await settle(page);
  await page.screenshot({ path: join(OUT, "t16-onboarding-ar-390.png") });
});

test("super admin tab bar en ar de at 390", async ({ page }) => {
  await loginViaUI(page, superAdmin.email, superAdmin.password);
  await page.setViewportSize({ width: 390, height: 844 });
  for (const locale of ["en", "ar", "de"]) {
    await page.goto(`/${locale}/admin`);
    const bar = page.locator("nav.fixed.bottom-0");
    await bar.waitFor({ state: "visible", timeout: 30_000 });
    await bar.screenshot({ path: join(OUT, `t16-tabbar-superadmin-${locale}-390.png`) });
  }
});
