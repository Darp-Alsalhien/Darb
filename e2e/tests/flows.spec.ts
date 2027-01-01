import { expect, test } from "../helpers/test.ts";

import { loginViaUI } from "../helpers/auth.ts";
import {
  createCircle,
  createLinkedParent,
  createStudent,
  createTeacher,
  enrol,
  logRecitationAsStudent,
  readWeekPoints,
  recordAttendance,
  signInAs,
  uniqueName,
} from "../helpers/flows.ts";
import { superAdminCredentials } from "../helpers/super-admin.ts";
import { createMosqueAdminWithMosque } from "../helpers/users.ts";

const LOCALE = "en";

/** Points for one EXCELLENT recitation: 10 + 2 x 5 (backend JourneyScoring.recitationPoints). */
const EXCELLENT_POINTS = 20;

const ARABIC_REASON = "تصحيح سجل الحضور لأغراض الاختبار الآلي";

test.describe("Redesigned flows", () => {
  test("F1 student's chosen world is still selected after a reload", async ({ page }) => {
    const admin = await createMosqueAdminWithMosque();
    const student = await createStudent(admin, uniqueName("F1 Student"));

    await loginViaUI(page, student.email);
    await page.goto(`/${LOCALE}/journey`);

    await expect(page.getByRole("radio", { name: "Lantern Valley" })).toBeChecked();

    const saved = page.waitForResponse(
      (res) => res.request().method() === "PUT" && res.url().includes("/api/v1/journey/me/world") && res.ok(),
    );
    // click(), not check(): check() verifies the state once, right after the click, while the
    // controlled radio group is still settling. toBeChecked() below retries until the choice holds.
    await page.getByRole("radio", { name: "Sky of Stars" }).click();
    await saved;
    await expect(page.getByRole("radio", { name: "Sky of Stars" })).toBeChecked();

    await page.reload();

    await expect(page.getByRole("radio", { name: "Sky of Stars" })).toBeChecked();
    await expect(page.getByRole("radio", { name: "Lantern Valley" })).not.toBeChecked();
  });

  test("F2 teacher grades the student's recitation and the student's points rise", async ({ page }) => {
    const admin = await createMosqueAdminWithMosque();
    const teacher = await createTeacher(admin, uniqueName("F2 Teacher"));
    const circleId = await createCircle(admin, teacher, uniqueName("F2 Circle"));
    const student = await createStudent(admin, uniqueName("F2 Student"));
    await enrol(admin, student, circleId);

    await loginViaUI(page, student.email);
    await page.goto(`/${LOCALE}/journey`);
    const before = await readWeekPoints(page);

    await page.goto(`/${LOCALE}/memorization/student/${student.studentId}?log=1`);
    const logDialog = page.getByRole("dialog");
    await expect(logDialog).toBeVisible();
    await page.locator("#surah").click();
    await page.getByRole("option", { name: /^78 · / }).click();
    await expect(page.locator("#surah")).toContainText("An-Naba");
    await page.locator("#ayah-from").fill("1");
    await page.locator("#ayah-to").fill("8");
    const logged = page.waitForResponse(
      (res) => res.request().method() === "POST" && res.url().includes("/api/v1/memorization/me") && res.ok(),
    );
    await logDialog.getByRole("button", { name: "Save", exact: true }).click();
    await logged;

    await signInAs(page, teacher.email);
    await page.goto(`/${LOCALE}/dashboard`);
    const grading = page.getByRole("group", { name: `Grade for ${student.fullName}` });
    await expect(grading).toBeVisible();
    const graded = page.waitForResponse(
      (res) => res.request().method() === "PUT" && res.url().includes("/api/v1/memorization/") && res.ok(),
    );
    await grading.getByRole("button", { name: "Excellent", exact: true }).click();
    await graded;
    await expect(page.getByText(`Graded ${student.fullName}.`)).toBeVisible();

    await signInAs(page, student.email);
    await page.goto(`/${LOCALE}/journey`);
    const after = await readWeekPoints(page);

    console.log(`F2 week points: before ${before}, after ${after}`);
    expect(after, `points before ${before}, after ${after}`).toBeGreaterThan(before);
    expect(after - before).toBe(EXCELLENT_POINTS);
  });

  test("F10 teacher picks surah 78 by name, and the parent's child page shows its name", async ({ page }) => {
    const admin = await createMosqueAdminWithMosque();
    const teacher = await createTeacher(admin, uniqueName("F5 Teacher"));
    const circleId = await createCircle(admin, teacher, uniqueName("F5 Circle"));
    const student = await createStudent(admin, uniqueName("F5 Student"));
    await enrol(admin, student, circleId);
    const parent = await createLinkedParent(admin, student, uniqueName("F5 Parent"));

    await signInAs(page, teacher.email);
    await page.goto(`/${LOCALE}/memorization/student/${student.studentId}?log=1`);
    const logDialog = page.getByRole("dialog");
    await expect(logDialog).toBeVisible();
    await page.locator("#surah").click();
    await page.getByRole("option", { name: "78 · النبإ / An-Naba" }).click();
    await page.locator("#ayah-from").fill("1");
    await page.locator("#ayah-to").fill("8");
    await page.locator("#grade").click();
    await page.getByRole("option", { name: "Excellent", exact: true }).click();
    const stored = page.waitForResponse(
      (res) => res.request().method() === "POST" && res.url().includes("/api/v1/memorization") && res.ok(),
    );
    await logDialog.getByRole("button", { name: "Save", exact: true }).click();
    await stored;
    await expect(page.getByRole("cell", { name: "Surah An-Naba", exact: true })).toBeVisible();

    await signInAs(page, parent.email);
    await page.goto(`/${LOCALE}/family/${student.studentId}`);
    await expect(page.getByText("Surah An-Naba, ayat 1–8")).toBeVisible();
  });

  test("F11 an ayah above the surah's count is refused with the allowed maximum and not sent", async ({ page }) => {
    const admin = await createMosqueAdminWithMosque();
    const teacher = await createTeacher(admin, uniqueName("F6 Teacher"));
    const circleId = await createCircle(admin, teacher, uniqueName("F6 Circle"));
    const student = await createStudent(admin, uniqueName("F6 Student"));
    await enrol(admin, student, circleId);

    await signInAs(page, teacher.email);
    await page.goto(`/${LOCALE}/memorization/student/${student.studentId}?log=1`);
    const logDialog = page.getByRole("dialog");
    await expect(logDialog).toBeVisible();
    await page.locator("#surah").click();
    await page.getByRole("option", { name: "78 · النبإ / An-Naba" }).click();
    await page.locator("#ayah-from").fill("1");
    await page.locator("#ayah-to").fill("41");
    await page.locator("#grade").click();
    await page.getByRole("option", { name: "Excellent", exact: true }).click();

    let sent = false;
    page.on("request", (req) => {
      if (req.method() === "POST" && req.url().includes("/api/v1/memorization")) sent = true;
    });
    await logDialog.getByRole("button", { name: "Save", exact: true }).click();
    await expect(page.getByText("Surah An-Naba has 40 ayat. Enter a number up to 40.")).toBeVisible();
    await expect(page.locator("#ayah-to")).toHaveAttribute("aria-invalid", "true");
    expect(sent, "no recitation request should be sent").toBe(false);
  });

  test("F12 a circle roster read in small pages is complete, not cut at the first page", async ({ page }) => {
    const admin = await createMosqueAdminWithMosque();
    const teacher = await createTeacher(admin, uniqueName("F12 Teacher"));
    const circleId = await createCircle(admin, teacher, uniqueName("F12 Circle"));
    const students = [
      await createStudent(admin, uniqueName("F12 Ali")),
      await createStudent(admin, uniqueName("F12 Bilal")),
      await createStudent(admin, uniqueName("F12 Chana")),
    ];
    for (const student of students) await enrol(admin, student, circleId);

    // The app asks for 500 rows per page. This admin's mosque holds only the three rows
    // created here, so the server is asked for 2 rows per page instead: the three rows
    // then need two pages, and the page must read both to show all three students.
    let enrollmentPages = 0;
    await page.route(/\/api\/v1\/enrollments\?/, (route) => {
      const url = new URL(route.request().url());
      if (url.searchParams.get("size") === "500") {
        url.searchParams.set("size", "2");
        enrollmentPages += 1;
        void route.continue({ url: url.toString() });
      } else {
        void route.continue();
      }
    });

    await signInAs(page, admin.email);
    await page.goto(`/${LOCALE}/attendance/circle/${circleId}`);
    for (const student of students) {
      await expect(page.getByRole("group", { name: `Attendance for ${student.fullName}` })).toBeVisible();
    }
    expect(enrollmentPages, "the list must have been read page by page").toBeGreaterThan(1);
  });

  test("F3 parent's kind word shows on the child's account with the same words", async ({ page }) => {
    const admin = await createMosqueAdminWithMosque();
    const student = await createStudent(admin, uniqueName("F3 Child"));
    const parent = await createLinkedParent(admin, student, uniqueName("F3 Parent"));

    await loginViaUI(page, parent.email);
    await page.goto(`/${LOCALE}/family/${student.studentId}`);
    await page.getByRole("button", { name: `Encourage ${student.fullName}` }).click();

    const dialog = page.getByRole("dialog");
    const sent = page.waitForResponse(
      (res) => res.request().method() === "POST" && res.url().includes("/api/v1/encouragements") && res.ok(),
    );
    await dialog.getByRole("button", { name: "Well done", exact: true }).click();
    await sent;
    await expect(dialog.getByText(`Sent to ${student.fullName}`)).toBeVisible();
    await expect(dialog.getByText("“Well done” is on its way.")).toBeVisible();

    await signInAs(page, student.email);
    await page.goto(`/${LOCALE}/dashboard`);

    await expect(page.getByText("Well done", { exact: true })).toBeVisible();
    await expect(page.getByText(`From ${parent.fullName}`)).toBeVisible();
  });

  test("F4 parent's excuse waits for the teacher and becomes Excused after confirmation", async ({ page }) => {
    const admin = await createMosqueAdminWithMosque();
    const teacher = await createTeacher(admin, uniqueName("F4 Teacher"));
    const circleId = await createCircle(admin, teacher, uniqueName("F4 Circle"));
    const student = await createStudent(admin, uniqueName("F4 Child"));
    const enrollmentId = await enrol(admin, student, circleId);
    const parent = await createLinkedParent(admin, student, uniqueName("F4 Parent"));
    const absenceId = await recordAttendance(teacher.accessToken, {
      enrollmentId,
      circleId,
      status: "ABSENT",
      recordedBy: teacher.userId,
    });

    await loginViaUI(page, parent.email);
    await page.goto(`/${LOCALE}/family/${student.studentId}`);
    const row = page.locator(`#session-${absenceId}`);
    await expect(row).toContainText("Absent");
    await row.getByRole("button", { name: /^Submit an excuse/ }).click();

    const dialog = page.getByRole("dialog");
    await dialog.getByLabel("Reason").selectOption("SICK");
    const sent = page.waitForResponse(
      (res) => res.request().method() === "POST" && res.url().includes(`/api/v1/attendance/${absenceId}/excuse`) && res.ok(),
    );
    await dialog.getByRole("button", { name: "Send excuse" }).click();
    await sent;
    await expect(page.getByText("The excuse was sent.")).toBeVisible();

    await page.reload();
    await expect(page.locator(`#session-${absenceId}`)).toContainText("Excuse sent, waiting for the teacher");
    await expect(page.locator(`#session-${absenceId}`)).toContainText("Reason: Sick");

    await signInAs(page, teacher.email);
    await page.goto(`/${LOCALE}/attendance/circle/${circleId}`);
    const roster = page.getByRole("group", { name: `Attendance for ${student.fullName}` });
    await expect(roster.getByRole("button", { name: "Excused", exact: true, pressed: true })).toBeVisible();
    await expect(page.getByText("Excuse sent by the family, waiting for you")).toBeVisible();

    // Confirming saves the record directly (confirmExcuse -> saveRow); no separate Save is needed.
    const confirmed = page.waitForResponse(
      (res) => res.request().method() === "PUT" && res.url().includes(`/api/v1/attendance/${absenceId}`) && res.ok(),
    );
    await page.getByRole("button", { name: "Confirm excuse" }).click();
    await confirmed;

    await signInAs(page, parent.email);
    await page.goto(`/${LOCALE}/family/${student.studentId}`);
    await expect(page.locator(`#session-${absenceId}`)).toContainText("Excused");
    await expect(page.locator(`#session-${absenceId}`)).toContainText("Reason: Sick");
    await expect(page.locator(`#session-${absenceId}`)).not.toContainText("Excuse sent, waiting for the teacher");
  });

  test("F5 teacher saves attendance for three students and every status survives a reload", async ({ page }) => {
    const admin = await createMosqueAdminWithMosque();
    const teacher = await createTeacher(admin, uniqueName("F5 Teacher"));
    const circleId = await createCircle(admin, teacher, uniqueName("F5 Circle"));
    const students = [
      await createStudent(admin, uniqueName("F5 Ali")),
      await createStudent(admin, uniqueName("F5 Bilal")),
      await createStudent(admin, uniqueName("F5 Chana")),
    ];
    for (const student of students) await enrol(admin, student, circleId);

    const plan = [
      { student: students[0], button: "Present" },
      { student: students[1], button: "Late" },
      { student: students[2], button: "Absent" },
    ];

    await loginViaUI(page, teacher.email);
    await page.goto(`/${LOCALE}/attendance/circle/${circleId}`);
    for (const { student, button } of plan) {
      await page
        .getByRole("group", { name: `Attendance for ${student.fullName}` })
        .getByRole("button", { name: button, exact: true })
        .click();
    }
    await page.getByRole("button", { name: "Save attendance", exact: true }).click();
    await expect(page.getByText("Attendance saved. Records: 3")).toBeVisible();

    await page.reload();
    for (const { student, button } of plan) {
      await expect(
        page
          .getByRole("group", { name: `Attendance for ${student.fullName}` })
          .getByRole("button", { name: button, exact: true, pressed: true }),
      ).toBeVisible();
    }
  });

  test("F6 super admin changes one attendance record with an Arabic reason, asked once", async ({ page }) => {
    const admin = await createMosqueAdminWithMosque();
    const teacher = await createTeacher(admin, uniqueName("F6 Teacher"));
    const circleId = await createCircle(admin, teacher, uniqueName("F6 Circle"));
    const students = [
      await createStudent(admin, uniqueName("F6 Ali")),
      await createStudent(admin, uniqueName("F6 Bilal")),
      await createStudent(admin, uniqueName("F6 Chana")),
    ];
    const enrollments = [];
    for (const student of students) enrollments.push(await enrol(admin, student, circleId));
    const changed = await recordAttendance(teacher.accessToken, {
      enrollmentId: enrollments[0],
      circleId,
      status: "PRESENT",
      recordedBy: teacher.userId,
    });
    await recordAttendance(teacher.accessToken, { enrollmentId: enrollments[1], circleId, status: "LATE", recordedBy: teacher.userId });
    await recordAttendance(teacher.accessToken, { enrollmentId: enrollments[2], circleId, status: "PRESENT", recordedBy: teacher.userId });

    // Counts each distinct element that ever carried role="dialog" on this page.
    await page.addInitScript(() => {
      const seen = new Set<Element>();
      const note = () => document.querySelectorAll('[role="dialog"]').forEach((el) => seen.add(el));
      // Runs before <html> exists, so observe the document itself.
      new MutationObserver(note).observe(document, { childList: true, subtree: true });
      Object.defineProperty(window, "__dialogsSeen", { get: () => seen.size });
    });

    const superAdmin = superAdminCredentials();
    await loginViaUI(page, superAdmin.email, superAdmin.password);
    await page.goto(`/${LOCALE}/attendance/circle/${circleId}`);

    const puts: { url: string; body: string }[] = [];
    page.on("request", (req) => {
      if (req.method() === "PUT" && req.url().includes("/api/v1/attendance/")) {
        puts.push({ url: req.url(), body: req.postData() ?? "" });
      }
    });

    await page
      .getByRole("group", { name: `Attendance for ${students[0].fullName}` })
      .getByRole("button", { name: "Absent", exact: true })
      .click();
    await page.getByRole("button", { name: "Save attendance", exact: true }).click();

    const dialog = page.getByRole("dialog");
    await expect(dialog.getByText("Why are you making this change?")).toBeVisible();
    await dialog.getByLabel("Reason for this change").fill(ARABIC_REASON);
    await dialog.getByRole("button", { name: "Save attendance", exact: true }).click();

    await expect(page.getByText("Attendance saved. Records: 1")).toBeVisible();
    await expect(page.getByRole("dialog")).toHaveCount(0);
    expect(await page.evaluate(() => (window as unknown as { __dialogsSeen: number }).__dialogsSeen)).toBe(1);

    console.log(`F6 audit dialogs opened: ${await page.evaluate(() => (window as unknown as { __dialogsSeen: number }).__dialogsSeen)}, PUT requests: ${puts.length}`);
    expect(puts).toHaveLength(1);
    expect(puts[0].url).toContain(`/api/v1/attendance/${changed}`);
    const body = JSON.parse(puts[0].body) as { status: string; auditReason: string };
    expect(body.status).toBe("ABSENT");
    expect(body.auditReason).toBe(ARABIC_REASON);

    await page.reload();
    await expect(
      page
        .getByRole("group", { name: `Attendance for ${students[0].fullName}` })
        .getByRole("button", { name: "Absent", exact: true, pressed: true }),
    ).toBeVisible();
  });

  test("F7 a newly earned badge is celebrated once", async ({ page }) => {
    const admin = await createMosqueAdminWithMosque();
    const teacher = await createTeacher(admin, uniqueName("F7 Teacher"));
    const circleId = await createCircle(admin, teacher, uniqueName("F7 Circle"));
    const student = await createStudent(admin, uniqueName("F7 Student"));
    await enrol(admin, student, circleId);

    // First visit: this browser learns the student's path. Nothing is celebrated yet.
    await loginViaUI(page, student.email);
    await page.goto(`/${LOCALE}/journey`);
    await expect(page.getByRole("radio", { name: "Lantern Valley" })).toBeVisible();
    await expect(page.getByText("New badge: Echo of light")).toHaveCount(0);

    await logRecitationAsStudent(student, circleId, teacher.teacherId);
    await signInAs(page, teacher.email);
    await page.goto(`/${LOCALE}/dashboard`);
    const graded = page.waitForResponse(
      (res) => res.request().method() === "PUT" && res.url().includes("/api/v1/memorization/") && res.ok(),
    );
    await page
      .getByRole("group", { name: `Grade for ${student.fullName}` })
      .getByRole("button", { name: "Good", exact: true })
      .click();
    await graded;

    await signInAs(page, student.email);
    await page.goto(`/${LOCALE}/journey`);
    await expect(page.getByText("New badge: Echo of light")).toBeVisible();

    await page.reload();
    await expect(page.getByRole("radio", { name: "Lantern Valley" })).toBeVisible();
    await expect(page.getByText("New badge: Echo of light")).toHaveCount(0);
  });
});
