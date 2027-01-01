// T16 fix 3: expired session (profile and refresh answer 401). Logs every main-frame URL.
import { writeFileSync } from "node:fs";

import { loginViaUI } from "../../../../../e2e/helpers/auth.ts";
import { createStudent, uniqueName } from "../../../../../e2e/helpers/flows.ts";
import { expect, test } from "../../../../../e2e/helpers/test.ts";
import { createMosqueAdminWithMosque } from "../../../../../e2e/helpers/users.ts";

const OUT = "/var/lib/t3-code/worktrees/Darb/t3-1b34d669-bce13f12653a3d62/orchestration/living-path/evidence/final/fixes";

test("repro: expired session, profile and refresh 401", async ({ page }) => {
  const admin = await createMosqueAdminWithMosque();
  const student = await createStudent(admin, uniqueName("Expired Session Student"));
  await loginViaUI(page, student.email);

  const UNAUTHORIZED = { status: 401, contentType: "application/json", body: '{"success":false,"message":"Unauthorized"}' };
  await page.route("**/api/v1/me/profile", (route) => route.fulfill(UNAUTHORIZED));
  await page.route("**/api/v1/auth/refresh", (route) => route.fulfill(UNAUTHORIZED));

  const urls: string[] = [];
  page.on("framenavigated", (frame) => {
    if (frame === page.mainFrame()) urls.push(frame.url());
  });
  await page.goto("/en/dashboard");
  await page.waitForTimeout(6000);
  const finalUrl = page.url();
  const onLogin = await page.getByRole("button", { name: "Sign in" }).count();
  const onChooser = await page.getByText("Choose your mosque").count();
  const lines = [...urls, `FINAL ${finalUrl}`, `signin-button=${onLogin} choose-mosque=${onChooser}`];
  writeFileSync(`${OUT}/t16-fix3-401-urls.txt`, lines.join("\n") + "\n");
  console.log("URLS\n" + lines.join("\n"));
  expect(onChooser).toBe(0);
});
