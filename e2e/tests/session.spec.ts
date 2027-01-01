import { expect, test, type Page } from "../helpers/test.ts";

import { E2E_PASSWORD, loginUser, request } from "../helpers/api.ts";
import { createCircle, createStudent, createTeacher, enrol, uniqueName } from "../helpers/flows.ts";
import { createMosqueAdminWithMosque } from "../helpers/users.ts";

const LOCALE = "en";
const REFRESH_PATH = "/api/v1/auth/refresh";
const REFRESH_GLOB = `**${REFRESH_PATH}`;
const STUDENTS_LIST_GLOB = "**/api/v1/students?**";
const WORLD_PUT_GLOB = "**/api/v1/journey/me/world";
const FIFTEEN_MINUTES_MS = 15 * 60_000;
/** The proactive refresh fires 60 s before a 15-minute access token expires. */
const PROACTIVE_REFRESH_WINDOW_MS = 14 * 60_000 + 30_000;
const PAGE_INSTANCE_FLAG = "__sessionSpecPageInstance";

type Teacher = Awaited<ReturnType<typeof createTeacher>>;

/** Marks the current document. A full page load clears the mark; an in-app rebuild does not. */
async function markPageInstance(page: Page): Promise<void> {
  await page.evaluate((flag) => {
    (window as unknown as Record<string, unknown>)[flag] = true;
  }, PAGE_INSTANCE_FLAG);
}

async function isSamePageInstance(page: Page): Promise<boolean> {
  return page.evaluate(
    (flag) => (window as unknown as Record<string, unknown>)[flag] === true,
    PAGE_INSTANCE_FLAG,
  );
}

/** Reads the stored refresh token. The value is only compared, never printed. */
async function storedRefreshToken(page: Page): Promise<string | null> {
  return page.evaluate(() => localStorage.getItem("darb.refreshToken"));
}

async function hasStoredUser(page: Page): Promise<boolean> {
  return page.evaluate(() => localStorage.getItem("darb.user") !== null);
}

async function refreshLockBusy(page: Page): Promise<boolean> {
  return page.evaluate(async () => {
    const state = await navigator.locks.query();
    return [...(state.held ?? []), ...(state.pending ?? [])].some(
      (lock) => lock.name === "darb.refresh",
    );
  });
}

/** Moves the fake clock forward and waits until the stored refresh token has been replaced. */
async function fastForwardUntilRotated(page: Page, ms: number): Promise<void> {
  const before = await storedRefreshToken(page);
  await page.context().clock.fastForward(ms);
  await expect
    .poll(async () => (await storedRefreshToken(page)) !== before, { timeout: 20_000 })
    .toBe(true);
}

/**
 * Signs in on the login page that is already on screen, without a reload. The workspace profile
 * answer is armed before the click, so a fast answer cannot be missed.
 */
async function signInInPlace(page: Page, email: string): Promise<void> {
  const profileLoaded = page.waitForResponse(
    (res) =>
      res.url().includes("/api/v1/me/profile") && (res.status() === 200 || res.status() === 404),
    { timeout: 15_000 },
  );
  profileLoaded.catch(() => undefined);
  await page.getByLabel("Email").fill(email);
  await page.getByLabel("Password", { exact: true }).fill(E2E_PASSWORD);
  await page.getByRole("button", { name: "Sign in" }).click();
  await page.waitForURL((url) => !url.pathname.endsWith("/login"), { timeout: 30_000 });
  await profileLoaded;
}

/** Opens the login page and signs in there. */
async function signIn(page: Page, email: string): Promise<void> {
  await page.goto(`/${LOCALE}/login`);
  await signInInPlace(page, email);
}

async function signOutViaMenu(page: Page, fullName: string): Promise<void> {
  await page.getByRole("button", { name: fullName }).first().click();
  await page.getByRole("menuitem", { name: "Sign out" }).click();
  await expect(page).toHaveURL(new RegExp(`/${LOCALE}/login$`));
}

async function openStudents(page: Page, visibleStudent: string): Promise<void> {
  await clickStudentsLink(page);
  await expect(page.getByText(visibleStudent)).toBeVisible();
}

async function clickStudentsLink(page: Page): Promise<void> {
  await page.getByRole("link", { name: "Students", exact: true }).first().click();
}

/**
 * Holds this page's next student list requests until the returned function is called. While the
 * list is held, whatever the page shows is what it kept from the previous account.
 */
async function holdStudentsList(page: Page): Promise<() => void> {
  let release: () => void = () => undefined;
  const released = new Promise<void>((resolve) => {
    release = resolve;
  });
  await page.route(STUDENTS_LIST_GLOB, async (route) => {
    await released;
    await route.continue();
  });
  return () => release();
}

/** The account (JWT subject) a Bearer header belongs to. Only decoded, never printed. */
function bearerSubject(header: string | undefined): string | null {
  const payload = header?.replace(/^Bearer /, "").split(".")[1];
  if (!payload) return null;
  const claims = JSON.parse(Buffer.from(payload, "base64url").toString("utf8")) as { sub?: string };
  return claims.sub ?? null;
}

async function setWorld(student: { accessToken: string }, world: string): Promise<void> {
  await request("/api/v1/journey/me/world", {
    method: "PUT",
    token: student.accessToken,
    body: JSON.stringify({ world }),
  });
}

async function worldOf(student: { studentId: string; accessToken: string }): Promise<string | undefined> {
  const response = await request<{ pathWorld: string }>(
    `/api/v1/journey/student/${student.studentId}`,
    { token: student.accessToken },
  );
  return response.data?.pathWorld;
}

async function seedRoster(studentCount: number): Promise<{ teacher: Teacher; circleId: string }> {
  const admin = await createMosqueAdminWithMosque();
  const teacher = await createTeacher(admin, uniqueName("Session Teacher"));
  const circleId = await createCircle(admin, teacher, uniqueName("Session Circle"));
  for (let index = 1; index <= studentCount; index += 1) {
    const student = await createStudent(admin, uniqueName(`Session Student ${index}`));
    await enrol(admin, student, circleId);
  }
  return { teacher, circleId };
}

async function openRoster(page: Page, circleId: string): Promise<void> {
  await page.goto(`/${LOCALE}/attendance/circle/${circleId}`);
  await expect(page.getByRole("button", { name: "All present" })).toBeVisible();
}

async function markAllPresent(page: Page, count: number): Promise<void> {
  await page.getByRole("button", { name: "All present" }).click();
  await expectMarksKept(page, count);
}

/** The roster summary and the row labels both show the unsaved marks. */
async function expectMarksKept(page: Page, count: number): Promise<void> {
  await expect(page.getByText(`Marked ${count} of ${count} · unsaved: ${count}`)).toBeVisible();
  await expect(page.getByText("Not saved", { exact: true })).toHaveCount(count);
}

test.describe("Session isolation and token refresh", () => {
  test("S1 the next admin of another mosque sees only their students after sign-out and sign-in in place", async ({
    page,
  }) => {
    const adminA = await createMosqueAdminWithMosque();
    const studentA = await createStudent(adminA, uniqueName("S1 Student A"));
    const adminB = await createMosqueAdminWithMosque();
    const studentB = await createStudent(adminB, uniqueName("S1 Student B"));

    await signIn(page, adminA.email);
    await openStudents(page, studentA.fullName);
    await markPageInstance(page);

    await signOutViaMenu(page, adminA.fullName);
    await signInInPlace(page, adminB.email);

    expect(await isSamePageInstance(page)).toBe(true);
    const release = await holdStudentsList(page);
    await clickStudentsLink(page);
    // B's list is still loading: nothing of A may be on screen meanwhile.
    await expect(page.getByText(studentA.fullName)).toHaveCount(0);
    release();
    await expect(page.getByText(studentB.fullName)).toBeVisible();
  });

  test("S2 the same after the session expires and the refresh is refused", async ({ page }) => {
    const adminA = await createMosqueAdminWithMosque();
    const studentA = await createStudent(adminA, uniqueName("S2 Student A"));
    const adminB = await createMosqueAdminWithMosque();
    const studentB = await createStudent(adminB, uniqueName("S2 Student B"));

    const context = page.context();
    await context.clock.install();
    await signIn(page, adminA.email);
    await openStudents(page, studentA.fullName);

    // The server refuses the refresh token: the session has expired, and nobody clicked sign out.
    await page.route(REFRESH_GLOB, (route) =>
      route.fulfill({
        status: 401,
        contentType: "application/json",
        body: JSON.stringify({ success: false, message: "Token expired" }),
      }),
    );
    await context.clock.fastForward(FIFTEEN_MINUTES_MS);
    await expect(page).toHaveURL(new RegExp(`/${LOCALE}/login$`));
    await page.unroute(REFRESH_GLOB);

    await signInInPlace(page, adminB.email);
    const release = await holdStudentsList(page);
    await clickStudentsLink(page);
    await expect(page.getByText(studentA.fullName)).toHaveCount(0);
    release();
    await expect(page.getByText(studentB.fullName)).toBeVisible();
  });

  test("S3 a sign-in in one tab leaves the other tab without the first user's data", async ({ page }) => {
    const adminA = await createMosqueAdminWithMosque();
    const studentA = await createStudent(adminA, uniqueName("S3 Student A"));
    const adminB = await createMosqueAdminWithMosque();
    const studentB = await createStudent(adminB, uniqueName("S3 Student B"));

    await signIn(page, adminA.email);
    await openStudents(page, studentA.fullName);

    const secondTab = await page.context().newPage();
    await secondTab.goto(`/${LOCALE}/dashboard`);
    await expect(secondTab).not.toHaveURL(new RegExp(`/${LOCALE}/login$`));
    await openStudents(secondTab, studentA.fullName);

    // Tab 1 signs out, then signs in as the other mosque's admin.
    await signOutViaMenu(page, adminA.fullName);
    await expect(secondTab).toHaveURL(new RegExp(`/${LOCALE}/login$`));
    await signInInPlace(page, adminB.email);

    await expect(secondTab).not.toHaveURL(new RegExp(`/${LOCALE}/login$`));
    const release = await holdStudentsList(secondTab);
    await clickStudentsLink(secondTab);
    await expect(secondTab.getByText(studentA.fullName)).toHaveCount(0);
    release();
    await expect(secondTab.getByText(studentB.fullName)).toBeVisible();
    await secondTab.close();
  });

  test("S4a a token refresh keeps three unsaved marks and does not rebuild the page", async ({ page }) => {
    const { teacher, circleId } = await seedRoster(3);

    await page.context().clock.install();
    await signIn(page, teacher.email);
    await openRoster(page, circleId);
    await markAllPresent(page, 3);
    await markPageInstance(page);

    await fastForwardUntilRotated(page, PROACTIVE_REFRESH_WINDOW_MS);

    await expectMarksKept(page, 3);
    expect(await isSamePageInstance(page)).toBe(true);
  });

  test("S4b the same when the refresh comes from a second tab", async ({ page }) => {
    const { teacher, circleId } = await seedRoster(3);

    const context = page.context();
    await context.clock.install();
    await signIn(page, teacher.email);
    await openRoster(page, circleId);
    await markAllPresent(page, 3);
    await markPageInstance(page);

    const secondTab = await context.newPage();
    await secondTab.goto(`/${LOCALE}/circles`);
    await expect(secondTab).not.toHaveURL(new RegExp(`/${LOCALE}/login$`));

    // The marking tab's own refresh is refused, so the new token can only come from the second tab.
    await page.route(REFRESH_GLOB, (route) => route.abort());
    await fastForwardUntilRotated(page, PROACTIVE_REFRESH_WINDOW_MS);
    await page.unroute(REFRESH_GLOB);

    await expectMarksKept(page, 3);
    expect(await isSamePageInstance(page)).toBe(true);
    await secondTab.close();
  });

  test("S5 two tabs refresh at the same time: one refresh request per cycle, both stay signed in", async ({
    page,
  }) => {
    const admin = await createMosqueAdminWithMosque();
    const context = page.context();
    let refreshRequests = 0;
    context.on("request", (request) => {
      if (new URL(request.url()).pathname === REFRESH_PATH) refreshRequests += 1;
    });

    await context.clock.install();
    await signIn(page, admin.email);
    const secondTab = await context.newPage();
    await secondTab.goto(`/${LOCALE}/admin`);
    await expect(secondTab).not.toHaveURL(new RegExp(`/${LOCALE}/login$`));

    for (let cycle = 1; cycle <= 3; cycle += 1) {
      refreshRequests = 0;
      const before = await storedRefreshToken(page);

      await context.clock.fastForward(FIFTEEN_MINUTES_MS);
      // A round trip to each tab returns only after that tab's timers for this instant have run.
      await Promise.all([page.evaluate(() => 0), secondTab.evaluate(() => 0)]);

      await expect
        .poll(async () => (await storedRefreshToken(page)) !== before, { timeout: 20_000 })
        .toBe(true);
      await expect.poll(() => refreshLockBusy(page)).toBe(false);
      await expect.poll(() => refreshLockBusy(secondTab)).toBe(false);

      expect({ cycle, refreshRequests }).toEqual({ cycle, refreshRequests: 1 });
      expect(await hasStoredUser(page)).toBe(true);
      expect(await hasStoredUser(secondTab)).toBe(true);
      await expect(page).not.toHaveURL(new RegExp(`/${LOCALE}/login$`));
      await expect(secondTab).not.toHaveURL(new RegExp(`/${LOCALE}/login$`));
    }

    await secondTab.close();
  });

  test("S6 a write that got 401 is never repeated for another account after the refresh", async ({
    page,
  }) => {
    const admin = await createMosqueAdminWithMosque();
    const studentA = await createStudent(admin, uniqueName("S6 Student A"));
    const studentB = await createStudent(admin, uniqueName("S6 Student B"));
    const context = page.context();

    // Both students start on the same world, so a change to B's world is visible.
    await setWorld(studentA, "VALLEY");
    await setWorld(studentB, "VALLEY");

    const labelOf = (subject: string | null) =>
      subject === studentA.userId ? "A" : subject === studentB.userId ? "B" : "other";
    const sentBy: string[] = [];
    await page.route(WORLD_PUT_GLOB, async (route) => {
      if (route.request().method() !== "PUT") return route.continue();
      sentBy.push(labelOf(bearerSubject(route.request().headers().authorization)));
      if (sentBy.length === 1) {
        // The first write is refused: the token has expired.
        return route.fulfill({
          status: 401,
          contentType: "application/json",
          body: JSON.stringify({ success: false, message: "Token expired" }),
        });
      }
      return route.continue();
    });

    // The refresh stays pending until the other tab has signed A out and B in.
    let refreshRequested = false;
    let releaseRefresh: () => void = () => undefined;
    const released = new Promise<void>((resolve) => {
      releaseRefresh = resolve;
    });
    await page.route(REFRESH_GLOB, async (route) => {
      refreshRequested = true;
      await released;
      await route.continue();
    });

    await signIn(page, studentA.email);
    await page.goto(`/${LOCALE}/journey`);
    await expect(page.getByRole("radio", { name: "Sea of Light" })).toBeVisible();
    await page.getByRole("radio", { name: "Sea of Light" }).click();
    await expect.poll(() => refreshRequested).toBe(true);

    const secondTab = await context.newPage();
    await secondTab.goto(`/${LOCALE}/dashboard`);
    await expect(secondTab).not.toHaveURL(new RegExp(`/${LOCALE}/login$`));
    await secondTab.getByRole("button", { name: studentA.fullName }).first().click();
    await secondTab.getByRole("menuitem", { name: "Sign out" }).click();
    await expect(secondTab).toHaveURL(new RegExp(`/${LOCALE}/login$`));
    await signInInPlace(secondTab, studentB.email);

    releaseRefresh();
    await expect.poll(() => refreshLockBusy(page)).toBe(false);
    // A round trip to each tab returns after that tab has handled whatever the refresh started.
    await Promise.all([page.evaluate(() => 0), secondTab.evaluate(() => 0)]);

    expect(sentBy).toEqual(["A"]);
    expect(await worldOf(studentB)).toBe("VALLEY");
    await secondTab.close();
  });

  test("S7 a refusal that comes before the new token is visible to this tab signs nobody out", async ({
    page,
  }) => {
    const admin = await createMosqueAdminWithMosque();
    const context = page.context();

    await context.clock.install();
    await signIn(page, admin.email);
    const secondTab = await context.newPage();
    await secondTab.goto(`/${LOCALE}/admin`);
    await expect(secondTab).not.toHaveURL(new RegExp(`/${LOCALE}/login$`));

    // A newer session of the same account. The second tab's storage shows it only after the refusal.
    const newer = await loginUser(admin.email, admin.password);
    // The first tab's own refresh is cut off, so the refused request is the second tab's.
    await page.route(REFRESH_GLOB, (route) => route.abort());
    await secondTab.route(REFRESH_GLOB, async (route) => {
      await route.fulfill({
        status: 401,
        contentType: "application/json",
        body: JSON.stringify({ success: false, message: "Token expired" }),
      });
      await secondTab.evaluate(
        async ([accessToken, refreshToken]) => {
          await new Promise((resolve) => setTimeout(resolve, 100));
          localStorage.setItem("darb.accessToken", accessToken);
          localStorage.setItem("darb.refreshToken", refreshToken);
        },
        [newer.accessToken, newer.refreshToken],
      );
    });

    await context.clock.fastForward(FIFTEEN_MINUTES_MS);
    await expect
      .poll(async () => (await storedRefreshToken(secondTab)) === newer.refreshToken, {
        timeout: 20_000,
      })
      .toBe(true);
    await expect(page).not.toHaveURL(new RegExp(`/${LOCALE}/login$`));
    await expect(secondTab).not.toHaveURL(new RegExp(`/${LOCALE}/login$`));
    expect(await hasStoredUser(page)).toBe(true);
    expect(await hasStoredUser(secondTab)).toBe(true);
    await secondTab.close();
  });
});
