import {
  E2E_PASSWORD,
  joinParentByInviteCode,
  joinStudentByInviteCode,
  joinTeacherByInviteCode,
  loginUser,
  onboardMosque,
  registerUser,
  uniqueEmail,
  type AuthSession,
} from "./api.ts";

export type TestUser = {
  email: string;
  password: string;
  fullName: string;
  role: string;
  userId: string;
  accessToken: string;
};

export type MosqueAdminFixture = TestUser & {
  mosqueId: string;
  teacherInviteCode?: string;
  studentInviteCode?: string;
};

export type LinkedParentFixture = TestUser & {
  mosqueId: string;
  studentId: string;
  linkedStudentEmail: string;
};

/** Demo SUPER_ADMIN — public register cannot create this role. */
const SUPER_ADMIN_EMAIL =
  process.env.E2E_SUPER_ADMIN_EMAIL ?? "admin@darb.app";
const SUPER_ADMIN_PASSWORD =
  process.env.E2E_SUPER_ADMIN_PASSWORD ?? E2E_PASSWORD;

/**
 * Resolve the seeded platform SUPER_ADMIN (local demo account).
 * Override with E2E_SUPER_ADMIN_EMAIL / E2E_SUPER_ADMIN_PASSWORD if needed.
 */
export async function createSuperAdmin(): Promise<TestUser> {
  const session = await loginUser(SUPER_ADMIN_EMAIL, SUPER_ADMIN_PASSWORD);
  if (session.role !== "SUPER_ADMIN") {
    throw new Error(
      `Expected SUPER_ADMIN for ${SUPER_ADMIN_EMAIL}, got ${session.role}`,
    );
  }

  return {
    email: SUPER_ADMIN_EMAIL,
    password: SUPER_ADMIN_PASSWORD,
    fullName: session.fullName ?? "Darb Super Admin",
    role: session.role,
    userId: session.userId,
    accessToken: session.accessToken,
  };
}

export async function createMosqueAdminWithMosque(): Promise<MosqueAdminFixture> {
  const email = uniqueEmail("mosque-admin");
  const fullName = "E2E Mosque Admin";

  await registerUser({ email, fullName, role: "mosque_admin" });
  const session = await loginUser(email);

  const { mosqueId, teacherInviteCode, studentInviteCode } = await onboardMosque(
    session.accessToken,
    {
      name: `E2E Mosque ${Date.now()}`,
      city: "Riyadh",
      addressState: "Riyadh Province",
    },
  );

  return {
    email,
    password: E2E_PASSWORD,
    fullName,
    role: session.role,
    userId: session.userId,
    accessToken: session.accessToken,
    mosqueId,
    teacherInviteCode,
    studentInviteCode,
  };
}

export async function createTeacherForMosque(
  admin: MosqueAdminFixture,
): Promise<TestUser> {
  if (!admin.teacherInviteCode) {
    throw new Error("Mosque admin fixture is missing teacherInviteCode");
  }

  const email = uniqueEmail("teacher");
  const fullName = "E2E Teacher";

  await registerUser({ email, fullName, role: "teacher" });
  const session = await loginUser(email);

  await joinTeacherByInviteCode(session.accessToken, admin.teacherInviteCode);

  return {
    email,
    password: E2E_PASSWORD,
    fullName,
    role: session.role,
    userId: session.userId,
    accessToken: session.accessToken,
  };
}

export async function createStudentForMosque(
  admin: MosqueAdminFixture,
): Promise<TestUser & { studentId: string; parentInviteCode?: string }> {
  if (!admin.studentInviteCode) {
    throw new Error("Mosque admin fixture is missing studentInviteCode");
  }

  const email = uniqueEmail("student");
  const fullName = "E2E Student";

  await registerUser({ email, fullName, role: "student" });
  const session = await loginUser(email);

  const seated = await joinStudentByInviteCode(
    session.accessToken,
    admin.studentInviteCode,
  );

  return {
    email,
    password: E2E_PASSWORD,
    fullName,
    role: session.role,
    userId: session.userId,
    accessToken: session.accessToken,
    studentId: seated.id,
    parentInviteCode: seated.parentInviteCode,
  };
}

/**
 * PARENT registered and linked to a seated student in the admin's mosque
 * via the student's parentInviteCode.
 */
export async function createLinkedParentForMosque(
  admin: MosqueAdminFixture,
): Promise<LinkedParentFixture> {
  const student = await createStudentForMosque(admin);
  if (!student.parentInviteCode) {
    throw new Error("Seated student is missing parentInviteCode");
  }

  const email = uniqueEmail("parent");
  const fullName = "E2E Parent";

  await registerUser({ email, fullName, role: "parent" });
  const session = await loginUser(email);

  await joinParentByInviteCode(session.accessToken, student.parentInviteCode);

  return {
    email,
    password: E2E_PASSWORD,
    fullName,
    role: session.role,
    userId: session.userId,
    accessToken: session.accessToken,
    mosqueId: admin.mosqueId,
    studentId: student.studentId,
    linkedStudentEmail: student.email,
  };
}

/** Student account without a mosque profile — triggers onboarding in the UI. */
export async function createBareStudent(): Promise<TestUser> {
  const email = uniqueEmail("student-bare");
  const fullName = "E2E Bare Student";

  await registerUser({ email, fullName, role: "student" });
  const session: AuthSession = await loginUser(email);

  return {
    email,
    password: E2E_PASSWORD,
    fullName,
    role: session.role,
    userId: session.userId,
    accessToken: session.accessToken,
  };
}
