import { expect, test } from "@playwright/test";

const STUDENT_ID = "7e4c60f0-0319-46bc-9032-e43eb8f3c557";
const CIRCLE_ID = "f762a47d-74cc-4572-b466-e8b66c22faaf";

async function login(page: import("@playwright/test").Page, email: string, password: string) {
  await page.goto("/en/login");
  await page.getByRole("textbox", { name: "Email" }).fill(email);
  await page.getByRole("textbox", { name: "Password" }).fill(password);
  await page.getByRole("button", { name: "Sign in", exact: true }).click();
  await page.waitForURL(/\/en\/(dashboard|circles|students|memorization)/, {
    timeout: 30_000,
  });
}

test.describe("Tanzil mushaf audit", () => {
  test("teacher half-page flow", async ({ page }) => {
    const tanzil: string[] = [];
    const madinah: string[] = [];
    page.on("request", (req) => {
      const url = req.url();
      if (url.includes("/mushaf/tanzil/")) tanzil.push(url);
      if (url.includes("/api/") && url.includes("madinah")) madinah.push(url);
      if (url.includes("/mushaf/madinah-604") && url.endsWith(".webp")) {
        madinah.push(url);
      }
    });

    await login(page, "teacher@darb.app", "Teacher123!");

    await page.goto(
      `/en/memorization/student/${STUDENT_ID}/page/1/half/A?circleId=${CIRCLE_ID}`,
    );
    await expect(page.getByRole("heading", { name: /Page 1/ })).toBeVisible();
    await expect(page.locator("body")).toContainText("بِسْمِ");

    const toolbar = page.getByText(/Tajweed \d+ · Hifz \d+/);
    const before = await toolbar.innerText();
    await page.getByRole("button", { name: "Tajweed" }).click();
    await page.locator("main ul li button").first().click();
    await expect(toolbar).not.toHaveText(before, { timeout: 5_000 });

    await page.getByRole("button", { name: "Full page" }).click();
    await expect(page.locator("button").filter({ hasText: "1:7" }).first()).toBeVisible();

    await page.getByRole("button", { name: "Back (B)" }).click();
    await page.waitForURL(/half\/B/);

    expect(tanzil.some((u) => u.includes("1.json"))).toBeTruthy();
    expect(madinah).toEqual([]);
  });

  test("juz grid progressbar a11y", async ({ page }) => {
    await login(page, "teacher@darb.app", "Teacher123!");
    await page.goto(`/en/memorization/student/${STUDENT_ID}?circleId=${CIRCLE_ID}`);
    await page.getByRole("link", { name: /Juz 1/i }).first().waitFor();
    const juzLink = page.getByRole("link", { name: /Juz 1/i }).first();
    await expect(juzLink).toBeVisible();
    await expect(juzLink).not.toHaveText(/^x$/i);
  });

  test("student readonly hides teacher toolbar", async ({ page }) => {
    await login(page, "student@darb.app", "Student123!");
    await page.goto(
      `/en/memorization/student/${STUDENT_ID}/page/1/half/A?circleId=${CIRCLE_ID}`,
    );
    await expect(page.getByRole("button", { name: "Save" })).toHaveCount(0);
    await expect(page.getByRole("button", { name: "Tajweed" })).toHaveCount(0);
  });

  test("arabic locale rtl", async ({ page }) => {
    await login(page, "teacher@darb.app", "Teacher123!");
    await page.goto(
      `/ar/memorization/student/${STUDENT_ID}/page/1/half/A?circleId=${CIRCLE_ID}`,
    );
    await expect(page.locator("html")).toHaveAttribute("dir", "rtl");
    await expect(page.locator("body")).toContainText("بِسْمِ");
  });

  test("missing circleId redirects forbidden", async ({ page }) => {
    await login(page, "teacher@darb.app", "Teacher123!");
    await page.goto(`/en/memorization/student/${STUDENT_ID}/page/1/half/A`);
    await page.waitForURL(/forbidden/, { timeout: 10_000 });
  });

  test("mobile mushaf tabs visible", async ({ page }) => {
    await page.setViewportSize({ width: 390, height: 844 });
    await login(page, "teacher@darb.app", "Teacher123!");
    await page.goto(
      `/en/memorization/student/${STUDENT_ID}/page/1/half/A?circleId=${CIRCLE_ID}`,
    );
    await expect(page.getByRole("tab", { name: /Mushaf/i })).toBeVisible();
    await expect(page.getByRole("tab", { name: /Ayahs/i })).toBeVisible();
  });

  test("tanzil attribution visible on hub", async ({ page }) => {
    await login(page, "teacher@darb.app", "Teacher123!");
    await page.goto(`/en/memorization/student/${STUDENT_ID}?circleId=${CIRCLE_ID}`);
    await expect(page.getByRole("link", { name: "Tanzil" })).toBeVisible();
  });
});
