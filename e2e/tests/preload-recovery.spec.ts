import { expect, test, type Page } from "../helpers/test.ts";

/**
 * A new release replaces the hashed chunks. A page still running the old version reports a missing
 * lazy chunk as `vite:preloadError`; the app reloads once to fetch the new version.
 */
const LAZY_CHUNK_GLOB = /\/assets\/(?!index-).+\.js(\?.*)?$/;
const LOGIN_PATH = "/en/login";
const EMAIL_FIELD = 'input[type="email"]';
const NOTICE = "#preload-reload-notice";
const SETTLE_MS = 6_000;

/**
 * Counts document requests of the main frame. A reload can cut a page off before its load event,
 * so counting load events would miss it.
 */
function countDocumentLoads(page: Page): { count: () => number } {
  let loads = 0;
  page.on("request", (request) => {
    if (request.resourceType() === "document" && request.frame() === page.mainFrame()) loads += 1;
  });
  return { count: () => loads };
}

test("a missing lazy chunk reloads the page once, then the new version loads", async ({ page }) => {
  let failedOnce = false;
  await page.route(LAZY_CHUNK_GLOB, (route) => {
    if (!failedOnce) {
      failedOnce = true;
      return route.fulfill({ status: 404, body: "" });
    }
    return route.continue();
  });
  const loads = countDocumentLoads(page);

  await page.goto(LOGIN_PATH);

  await expect(page.locator(EMAIL_FIELD)).toBeVisible();
  expect(failedOnce).toBe(true);
  expect(loads.count()).toBe(2);
});

test("a chunk that stays missing reloads once and does not loop", async ({ page }) => {
  await page.route(LAZY_CHUNK_GLOB, (route) => route.fulfill({ status: 404, body: "" }));
  const loads = countDocumentLoads(page);

  await page.goto(LOGIN_PATH);
  await page.waitForTimeout(SETTLE_MS);

  expect(loads.count()).toBe(2);
});

test("unsaved input keeps the page and shows a reload notice instead of reloading", async ({ page }) => {
  await page.goto(LOGIN_PATH);
  const email = page.locator(EMAIL_FIELD);
  await expect(email).toBeVisible();
  await email.fill("typed.before.release@example.invalid");
  const loads = countDocumentLoads(page);

  await page.evaluate(() => {
    window.dispatchEvent(new Event("vite:preloadError", { cancelable: true }));
  });

  await expect(page.locator(NOTICE)).toBeVisible();
  await page.waitForTimeout(1_000);
  expect(loads.count()).toBe(0);
  await expect(email).toHaveValue("typed.before.release@example.invalid");
});
