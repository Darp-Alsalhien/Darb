import { expect, type Page } from "@playwright/test";

import {
  E2E_PASSWORD,
  loginUser,
  registerUser,
  request,
  uniqueEmail,
  type RegisterRole,
} from "./api.ts";
import { loginPath, loginViaUI } from "./auth.ts";
import type { MosqueAdminFixture } from "./users.ts";

/** A registered account with its API session. Names are unique so UI labels do not collide. */
export type Member = {
  email: string;
  fullName: string;
  userId: string;
  accessToken: string;
};

export type Student = Member & { studentId: string; enrollmentId?: string };
export type Teacher = Member & { teacherId: string };

export function uniqueName(prefix: string): string {
  return `${prefix} ${Math.random().toString(36).slice(2, 7)}`;
}

/** Local calendar date, the same date the web app uses for "today". */
export function todayIso(offsetDays = 0): string {
  const date = new Date();
  date.setDate(date.getDate() + offsetDays);
  const pad = (value: number) => String(value).padStart(2, "0");
  return `${date.getFullYear()}-${pad(date.getMonth() + 1)}-${pad(date.getDate())}`;
}

async function call<T>(path: string, token: string, method: "POST" | "PUT", body: unknown): Promise<T> {
  const response = await request<T>(path, {
    method,
    token,
    body: JSON.stringify(body),
  });
  if (!response.data) {
    throw new Error(`${method} ${path} returned no data: ${response.message}`);
  }
  return response.data;
}

async function account(role: RegisterRole, fullName: string): Promise<Member> {
  const email = uniqueEmail(role);
  await registerUser({ email, role, fullName });
  const session = await loginUser(email, E2E_PASSWORD);
  return { email, fullName, userId: session.userId, accessToken: session.accessToken };
}

export async function createTeacher(admin: MosqueAdminFixture, fullName: string): Promise<Teacher> {
  const user = await account("teacher", fullName);
  const profile = await call<{ id: string }>("/api/v1/teachers", admin.accessToken, "POST", {
    userId: user.userId,
    mosqueId: admin.mosqueId,
  });
  return { ...user, teacherId: profile.id };
}

export async function createStudent(admin: MosqueAdminFixture, fullName: string): Promise<Student> {
  const user = await account("student", fullName);
  const profile = await call<{ id: string }>("/api/v1/students", admin.accessToken, "POST", {
    userId: user.userId,
    mosqueId: admin.mosqueId,
  });
  return { ...user, studentId: profile.id };
}

export async function createCircle(admin: MosqueAdminFixture, teacher: Teacher, name: string): Promise<string> {
  const circle = await call<{ id: string }>("/api/v1/circles", admin.accessToken, "POST", {
    mosqueId: admin.mosqueId,
    teacherId: teacher.teacherId,
    name,
    level: "MEMORIZATION",
    type: "IN_PERSON",
    status: "ACTIVE",
    capacity: 15,
    daysOfWeek: "MONDAY,TUESDAY,WEDNESDAY,THURSDAY,FRIDAY,SATURDAY,SUNDAY",
    startTime: "17:00",
    endTime: "18:30",
  });
  return circle.id;
}

/** Enrols a student in a circle and returns the enrolment id that attendance points at. */
export async function enrol(admin: MosqueAdminFixture, student: Student, circleId: string): Promise<string> {
  const enrollment = await call<{ id: string }>("/api/v1/enrollments", admin.accessToken, "POST", {
    studentId: student.studentId,
    circleId,
    status: "ACTIVE",
    approvedBy: admin.userId,
    enrolledDate: todayIso(-7),
  });
  return enrollment.id;
}

/** Registers a parent and links the parent to the child with the admin's token. */
export async function createLinkedParent(
  admin: MosqueAdminFixture,
  student: Student,
  fullName: string,
): Promise<Member> {
  const parent = await account("parent", fullName);
  await call("/api/v1/parent-students", admin.accessToken, "POST", {
    parentUserId: parent.userId,
    studentId: student.studentId,
    relationship: "Father",
  });
  return parent;
}

export async function recordAttendance(
  token: string,
  body: {
    enrollmentId: string;
    circleId: string;
    status: "PRESENT" | "LATE" | "ABSENT" | "EXCUSED";
    recordedBy: string;
  },
): Promise<string> {
  const record = await call<{ id: string }>("/api/v1/attendance", token, "POST", {
    ...body,
    sessionDate: todayIso(),
    // The API requires a session start time (the column is NOT NULL); the circle starts at 17:00.
    scheduledStart: "17:00",
  });
  return record.id;
}

/**
 * Signs the browser out and in as another user on the same page. Keeps the per-student
 * celebration memory (darb.journey.seen.*): it belongs to the browser, not to the session.
 */
export async function signInAs(page: Page, email: string, password: string = E2E_PASSWORD): Promise<void> {
  await page.context().clearCookies();
  await page.goto(loginPath());
  await page.evaluate(() => {
    for (const key of Object.keys(localStorage)) {
      if (!key.startsWith("darb.journey.seen.")) localStorage.removeItem(key);
    }
    sessionStorage.clear();
  });
  await loginViaUI(page, email, password);
}

/** The student logs a recitation with the API; the teacher grades it in the web app. */
export async function logRecitationAsStudent(
  student: Student,
  circleId: string,
  teacherId: string,
): Promise<string> {
  const entry = await call<{ id: string }>("/api/v1/memorization/me", student.accessToken, "POST", {
    studentId: student.studentId,
    circleId,
    teacherId,
    surahNumber: 78,
    ayahFrom: 1,
    ayahTo: 8,
    sessionDate: todayIso(),
  });
  return entry.id;
}

/** The "This week" points value on My path, e.g. 20 from "20 points". */
export async function readWeekPoints(page: Page): Promise<number> {
  const card = page.locator("[data-slot='card']").filter({
    has: page.getByText("This week", { exact: true }),
  });
  const value = card.getByText(/^\d+ points?$/);
  await expect(value).toHaveCount(1);
  const text = (await value.textContent()) ?? "";
  return Number.parseInt(text, 10);
}
