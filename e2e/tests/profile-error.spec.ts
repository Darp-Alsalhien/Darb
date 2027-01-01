import { expect, test, type Page } from "../helpers/test.ts";

import { E2E_PASSWORD, registerUser, seedMosqueWithInviteCode, uniqueEmail } from "../helpers/api.ts";
import { loginViaUI } from "../helpers/auth.ts";
import { createLinkedParent, createStudent, uniqueName } from "../helpers/flows.ts";
import { createMosqueAdminWithMosque } from "../helpers/users.ts";

const LOCALE = "en";
const PROFILE_URL = "**/api/v1/me/profile";
const JOURNEY_URL = "**/api/v1/journey/**";
const REFRESH_URL = "**/api/v1/auth/refresh";

const ERROR_TITLE = "Something went wrong";
const RETRY = "Try again";
const SIGN_OUT = "Sign out";
const CHOOSE_MOSQUE = "Choose your mosque";

/** Queries retry twice with backoff before an error is shown, so allow for that. */
const SLOW = { timeout: 20_000 };

/** Asserts the error page for a failed profile load: no redirect, no onboarding, retry recovers. */
async function expectProfileErrorThenRecovery(page: Page, dashboardUrl: string) {
  await expect(page.getByText(ERROR_TITLE)).toBeVisible(SLOW);
  await expect(page.getByRole("button", { name: SIGN_OUT })).toBeVisible();
  expect(new URL(page.url()).pathname).toBe(dashboardUrl);
  await expect(page.getByText(CHOOSE_MOSQUE)).toHaveCount(0);

  await page.unroute(PROFILE_URL);
  await page.getByRole("button", { name: RETRY }).click();

  await expect(page.getByText(ERROR_TITLE)).toHaveCount(0, SLOW);
  await expect(page.getByText(CHOOSE_MOSQUE)).toHaveCount(0);
  await expect(page.getByText(/As-salamu alaykum/)).toBeVisible(SLOW);
}

test.describe("Profile load errors", () => {
  test("i a 500 on the profile shows the error with retry, never onboarding", async ({ page }) => {
    const admin = await createMosqueAdminWithMosque();
    const student = await createStudent(admin, uniqueName("Profile 500 Student"));
    await loginViaUI(page, student.email);

    await page.route(PROFILE_URL, (route) =>
      route.fulfill({
        status: 500,
        contentType: "application/json",
        body: JSON.stringify({ success: false, message: "Server error" }),
      }),
    );
    await page.goto(`/${LOCALE}/dashboard`);

    await expectProfileErrorThenRecovery(page, `/${LOCALE}/dashboard`);
  });

  test("ii an aborted profile request shows the error with retry, never onboarding", async ({ page }) => {
    const admin = await createMosqueAdminWithMosque();
    const student = await createStudent(admin, uniqueName("Profile Abort Student"));
    await loginViaUI(page, student.email);

    await page.route(PROFILE_URL, (route) => route.abort("failed"));
    await page.goto(`/${LOCALE}/dashboard`);

    await expectProfileErrorThenRecovery(page, `/${LOCALE}/dashboard`);
  });

  test("iii a new parent without a child still lands on onboarding", async ({ page }) => {
    const email = uniqueEmail("parent-no-child");
    await registerUser({ email, fullName: "E2E Parent Without Child", role: "parent" });

    await loginViaUI(page, email);

    await expect(page).toHaveURL(new RegExp(`/${LOCALE}/onboarding`), SLOW);
    await expect(page.getByText(ERROR_TITLE)).toHaveCount(0);
  });

  test("iv a 500 on the journey shows the error with retry on My path", async ({ page }) => {
    const admin = await createMosqueAdminWithMosque();
    const student = await createStudent(admin, uniqueName("Journey 500 Student"));
    await loginViaUI(page, student.email);

    await page.route(JOURNEY_URL, (route) =>
      route.fulfill({
        status: 500,
        contentType: "application/json",
        body: JSON.stringify({ success: false, message: "Server error" }),
      }),
    );
    await page.goto(`/${LOCALE}/journey`);

    await expect(page.getByText(ERROR_TITLE)).toBeVisible(SLOW);
    await expect(page.getByText(CHOOSE_MOSQUE)).toHaveCount(0);

    await page.unroute(JOURNEY_URL);
    await page.getByRole("button", { name: RETRY }).click();

    await expect(page.getByText(ERROR_TITLE)).toHaveCount(0, SLOW);
    await expect(page.getByRole("radio", { name: "Lantern Valley" })).toBeVisible(SLOW);
  });

  test("v a 500 on the journey shows the error with retry on the student dashboard", async ({ page }) => {
    const admin = await createMosqueAdminWithMosque();
    const student = await createStudent(admin, uniqueName("Dashboard 500 Student"));
    await loginViaUI(page, student.email);

    await page.route(JOURNEY_URL, (route) =>
      route.fulfill({
        status: 500,
        contentType: "application/json",
        body: JSON.stringify({ success: false, message: "Server error" }),
      }),
    );
    await page.goto(`/${LOCALE}/dashboard`);

    await expect(page.getByText(ERROR_TITLE).first()).toBeVisible(SLOW);
    await expect(page.getByText(CHOOSE_MOSQUE)).toHaveCount(0);

    await page.unroute(JOURNEY_URL);
    await page.getByRole("button", { name: RETRY }).first().click();

    await expect(page.getByText(ERROR_TITLE)).toHaveCount(0, SLOW);
    await expect(page.getByText(/As-salamu alaykum/)).toBeVisible(SLOW);
  });

  test("vi a 500 on the children list shows the error with retry on the parent dashboard", async ({ page }) => {
    const admin = await createMosqueAdminWithMosque();
    const student = await createStudent(admin, uniqueName("Parent Child Student"));
    const parent = await createLinkedParent(admin, student, uniqueName("Parent Of Student"));
    await loginViaUI(page, parent.email);

    const CHILDREN_URL = "**/api/v1/parent-students/my-children";
    await page.route(CHILDREN_URL, (route) =>
      route.fulfill({
        status: 500,
        contentType: "application/json",
        body: JSON.stringify({ success: false, message: "Server error" }),
      }),
    );
    await page.goto(`/${LOCALE}/dashboard`);

    await expect(page.getByText(ERROR_TITLE)).toBeVisible(SLOW);

    await page.unroute(CHILDREN_URL);
    await page.getByRole("button", { name: RETRY }).click();

    await expect(page.getByText(ERROR_TITLE)).toHaveCount(0, SLOW);
    await expect(page.getByText(student.fullName).first()).toBeVisible(SLOW);
  });
  test("vii login while the profile answers 500 shows the error page, then retry reaches the dashboard", async ({ page }) => {
    const admin = await createMosqueAdminWithMosque();
    const student = await createStudent(admin, uniqueName("Login 500 Student"));

    await page.goto(`/${LOCALE}/login`);
    await page.getByLabel("Email").fill(student.email);
    await page.getByLabel("Password", { exact: true }).fill(E2E_PASSWORD);
    await page.route(PROFILE_URL, (route) =>
      route.fulfill({
        status: 500,
        contentType: "application/json",
        body: JSON.stringify({ success: false, message: "Server error" }),
      }),
    );
    await page.getByRole("button", { name: "Sign in" }).click();

    await expect(page.getByText(ERROR_TITLE)).toBeVisible(SLOW);
    expect(new URL(page.url()).pathname).toBe(`/${LOCALE}/dashboard`);
    await expect(page.getByText(CHOOSE_MOSQUE)).toHaveCount(0);

    await page.unroute(PROFILE_URL);
    await page.getByRole("button", { name: RETRY }).click();

    await expect(page.getByText(ERROR_TITLE)).toHaveCount(0, SLOW);
    await expect(page.getByText(/As-salamu alaykum/)).toBeVisible(SLOW);
  });

  test("viii join link while the profile answers 500 shows the error page, then retry reaches onboarding with the code", async ({ page }) => {
    const seeded = await seedMosqueWithInviteCode();
    const code = seeded.studentInviteCode ?? "";
    const email = uniqueEmail("join-500-student");
    await registerUser({ email, fullName: "E2E Join 500 Student", role: "student" });
    await loginViaUI(page, email);

    await page.route(PROFILE_URL, (route) =>
      route.fulfill({
        status: 500,
        contentType: "application/json",
        body: JSON.stringify({ success: false, message: "Server error" }),
      }),
    );
    await page.goto(`/${LOCALE}/join?code=${encodeURIComponent(code)}&role=student`);

    await expect(page.getByText(ERROR_TITLE)).toBeVisible(SLOW);
    await expect(page.getByText(CHOOSE_MOSQUE)).toHaveCount(0);

    await page.unroute(PROFILE_URL);
    await page.getByRole("button", { name: RETRY }).click();

    await expect(page.getByText(ERROR_TITLE)).toHaveCount(0, SLOW);
    await expect(page.getByText(CHOOSE_MOSQUE)).toBeVisible(SLOW);
    await expect(page.locator('input[name="inviteCode"]')).toHaveValue(code, SLOW);
  });

  test("ix an expired session (profile and refresh 401) goes to login, never onboarding", async ({ page }) => {
    const admin = await createMosqueAdminWithMosque();
    const student = await createStudent(admin, uniqueName("Expired Session Student"));
    await loginViaUI(page, student.email);

    const UNAUTHORIZED = { status: 401, contentType: "application/json", body: JSON.stringify({ success: false, message: "Unauthorized" }) };
    await page.route(PROFILE_URL, (route) => route.fulfill(UNAUTHORIZED));
    await page.route("**/api/v1/auth/refresh", (route) => route.fulfill(UNAUTHORIZED));

    const visited: string[] = [];
    page.on("framenavigated", (frame) => {
      if (frame === page.mainFrame()) visited.push(frame.url());
    });
    await page.goto(`/${LOCALE}/dashboard`);

    await expect(page.getByRole("button", { name: "Sign in" })).toBeVisible(SLOW);
    await page.waitForTimeout(1500);
    expect(visited.filter((url) => url.includes("/onboarding"))).toEqual([]);
    expect(new URL(page.url()).pathname).toBe(`/${LOCALE}/login`);
    await expect(page.getByText(CHOOSE_MOSQUE)).toHaveCount(0);

    // The address the user wanted is kept: signing in again returns to it.
    await page.unroute(PROFILE_URL);
    await page.unroute("**/api/v1/auth/refresh");
    await page.getByLabel("Email").fill(student.email);
    await page.getByLabel("Password", { exact: true }).fill(E2E_PASSWORD);
    await page.getByRole("button", { name: "Sign in" }).click();
    await expect(page).toHaveURL(new RegExp(`/${LOCALE}/dashboard`), SLOW);
  });
  test("x profile 401 and refresh 503 shows the error with retry, keeps the tokens, never login", async ({ page }) => {
    const admin = await createMosqueAdminWithMosque();
    const student = await createStudent(admin, uniqueName("Refresh 503 Student"));
    await loginViaUI(page, student.email);

    const UNAUTHORIZED = { status: 401, contentType: "application/json", body: JSON.stringify({ success: false, message: "Unauthorized" }) };
    const UNAVAILABLE = { status: 503, contentType: "application/json", body: JSON.stringify({ success: false, message: "Service unavailable" }) };
    await page.route(PROFILE_URL, (route) => route.fulfill(UNAUTHORIZED));
    await page.route(REFRESH_URL, (route) => route.fulfill(UNAVAILABLE));
    await page.goto(`/${LOCALE}/dashboard`);

    await expect(page.getByText(ERROR_TITLE)).toBeVisible(SLOW);
    expect(new URL(page.url()).pathname).toBe(`/${LOCALE}/dashboard`);
    await expect(page.getByRole("button", { name: "Sign in" })).toHaveCount(0);
    expect(await page.evaluate(() => localStorage.getItem("darb.accessToken") !== null && localStorage.getItem("darb.refreshToken") !== null)).toBe(true);

    await page.unroute(PROFILE_URL);
    await page.unroute(REFRESH_URL);
    await page.getByRole("button", { name: RETRY }).click();

    await expect(page.getByText(ERROR_TITLE)).toHaveCount(0, SLOW);
    await expect(page.getByText(/As-salamu alaykum/)).toBeVisible(SLOW);
  });

  test("xi a refresh request that is aborted shows the error with retry, keeps the tokens, never login", async ({ page }) => {
    const admin = await createMosqueAdminWithMosque();
    const student = await createStudent(admin, uniqueName("Refresh Abort Student"));
    await loginViaUI(page, student.email);

    const UNAUTHORIZED = { status: 401, contentType: "application/json", body: JSON.stringify({ success: false, message: "Unauthorized" }) };
    await page.route(PROFILE_URL, (route) => route.fulfill(UNAUTHORIZED));
    await page.route(REFRESH_URL, (route) => route.abort("failed"));
    await page.goto(`/${LOCALE}/dashboard`);

    await expect(page.getByText(ERROR_TITLE)).toBeVisible(SLOW);
    expect(new URL(page.url()).pathname).toBe(`/${LOCALE}/dashboard`);
    await expect(page.getByRole("button", { name: "Sign in" })).toHaveCount(0);
    expect(await page.evaluate(() => localStorage.getItem("darb.accessToken") !== null && localStorage.getItem("darb.refreshToken") !== null)).toBe(true);

    await page.unroute(PROFILE_URL);
    await page.unroute(REFRESH_URL);
    await page.getByRole("button", { name: RETRY }).click();

    await expect(page.getByText(ERROR_TITLE)).toHaveCount(0, SLOW);
    await expect(page.getByText(/As-salamu alaykum/)).toBeVisible(SLOW);
  });
});
