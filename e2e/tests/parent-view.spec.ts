import { expect, test } from "../helpers/test.ts";

import { loginViaUI } from "../helpers/auth.ts";
import {
  createCircle,
  createLinkedParent,
  createStudent,
  createTeacher,
  enrol,
  recordAttendance,
  signInAs,
  todayIso,
  uniqueName,
} from "../helpers/flows.ts";
import { request } from "../helpers/api.ts";
import { createMosqueAdminWithMosque } from "../helpers/users.ts";

const LOCALE = "en";

const WAITING_TEXT = "Excuse sent, waiting for the teacher";

test.describe("Parent view", () => {
  test("P1 a student's own excuse waits for the teacher, then reads as Excused", async ({ page }) => {
    const admin = await createMosqueAdminWithMosque();
    const teacher = await createTeacher(admin, uniqueName("P1 Teacher"));
    const circleId = await createCircle(admin, teacher, uniqueName("P1 Circle"));
    const student = await createStudent(admin, uniqueName("P1 Student"));
    const enrollmentId = await enrol(admin, student, circleId);
    const parent = await createLinkedParent(admin, student, uniqueName("P1 Parent"));

    const recordId = await recordAttendance(admin.accessToken, {
      enrollmentId,
      circleId,
      status: "ABSENT",
      recordedBy: admin.userId,
    });

    // The student sends the excuse for their own absence through the API.
    await request(`/api/v1/attendance/${recordId}/excuse`, {
      method: "POST",
      token: student.accessToken,
      body: JSON.stringify({ absenceReason: "SICK" }),
    });

    // The parent sees the excuse is waiting, with no button that would send a second one.
    await signInAs(page, parent.email);
    await page.goto(`/${LOCALE}/dashboard`);
    await expect(page.getByText(WAITING_TEXT).first()).toBeVisible();
    await expect(page.getByRole("button", { name: "Submit an excuse" })).toHaveCount(0);

    await page.goto(`/${LOCALE}/family/${student.studentId}`);
    await expect(page.getByText(WAITING_TEXT).first()).toBeVisible();
    await expect(page.getByText("Excused", { exact: true })).toHaveCount(0);

    // The teacher confirms the excuse: a status update clears the self-submitted flag.
    await request(`/api/v1/attendance/${recordId}`, {
      method: "PUT",
      token: admin.accessToken,
      body: JSON.stringify({ status: "EXCUSED" }),
    });

    await page.reload();
    await expect(page.getByText(WAITING_TEXT)).toHaveCount(0);
    await expect(page.getByText("Excused", { exact: true }).first()).toBeVisible();

    await page.goto(`/${LOCALE}/dashboard`);
    await expect(page.getByText(WAITING_TEXT)).toHaveCount(0);
  });

  test("P2 a parent with two children sees each child's name on the awards page", async ({ page }) => {
    const admin = await createMosqueAdminWithMosque();
    const first = await createStudent(admin, uniqueName("P2 First"));
    const second = await createStudent(admin, uniqueName("P2 Second"));
    const parent = await createLinkedParent(admin, first, uniqueName("P2 Parent"));
    await request("/api/v1/parent-students", {
      method: "POST",
      token: admin.accessToken,
      body: JSON.stringify({
        parentUserId: parent.userId,
        studentId: second.studentId,
        relationship: "Father",
      }),
    });

    for (const child of [first, second]) {
      await request("/api/v1/achievements", {
        method: "POST",
        token: admin.accessToken,
        body: JSON.stringify({
          studentId: child.studentId,
          mosqueId: admin.mosqueId,
          type: "MEMORIZATION",
          title: uniqueName("P2 Award"),
          awardedBy: admin.userId,
          awardedDate: todayIso(),
        }),
      });
    }

    await loginViaUI(page, parent.email);
    await page.goto(`/${LOCALE}/achievements`);
    await expect(page.getByText(first.fullName, { exact: true })).toBeVisible();
    await expect(page.getByText(second.fullName, { exact: true })).toBeVisible();
  });
});
