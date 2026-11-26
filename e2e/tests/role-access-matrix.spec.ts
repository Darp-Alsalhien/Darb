import { test } from "@playwright/test";

import {
  assertGuestRedirectsToLogin,
  assertRouteAccess,
  loginViaUI,
  logoutViaUI,
  waitForAssignedProfile,
} from "../helpers/auth.ts";
import {
  createLinkedParentForMosque,
  createMosqueAdminWithMosque,
  createStudentForMosque,
  createSuperAdmin,
  createTeacherForMosque,
  type TestUser,
} from "../helpers/users.ts";

const LOCALE = "en";

type SeedRole =
  | "super_admin"
  | "mosque_admin"
  | "teacher"
  | "student"
  | "parent";

type RouteExpectation = {
  path: string;
  allowed: boolean;
  heading?: string;
};

type RoleAccessRow = {
  role: SeedRole;
  prepare: () => Promise<TestUser>;
  cases: RouteExpectation[];
};

/**
 * Mirrors RoleRoute `allowed` in frontend/src/routes/index.tsx.
 * Extend this table when new role-gated routes are added.
 */
const ROLE_ACCESS_MATRIX: RoleAccessRow[] = [
  {
    role: "super_admin",
    prepare: () => createSuperAdmin(),
    cases: [
      { path: "/mosque-admins", allowed: true, heading: "Mosque admins" },
      { path: "/mosques", allowed: true },
    ],
  },
  {
    role: "mosque_admin",
    prepare: () => createMosqueAdminWithMosque(),
    cases: [
      { path: "/admin", allowed: true, heading: "Mosque command center" },
      { path: "/mosque-admins", allowed: false },
      { path: "/payments", allowed: false },
      { path: "/messages", allowed: false },
    ],
  },
  {
    role: "teacher",
    prepare: async () => {
      const admin = await createMosqueAdminWithMosque();
      return createTeacherForMosque(admin);
    },
    cases: [
      { path: "/circles", allowed: true, heading: "Study circles" },
      { path: "/parent-students", allowed: false },
      { path: "/payments", allowed: false },
      { path: "/messages", allowed: false },
    ],
  },
  {
    role: "student",
    prepare: async () => {
      const admin = await createMosqueAdminWithMosque();
      return createStudentForMosque(admin);
    },
    cases: [
      { path: "/dashboard", allowed: true, heading: "Dashboard" },
      { path: "/admin", allowed: false },
      { path: "/messages", allowed: false },
    ],
  },
  {
    role: "parent",
    prepare: async () => {
      const admin = await createMosqueAdminWithMosque();
      return createLinkedParentForMosque(admin);
    },
    cases: [
      { path: "/students", allowed: true, heading: "Students" },
      { path: "/parent-students", allowed: false },
      { path: "/admin", allowed: false },
    ],
  },
];

test.describe("Role access matrix", () => {
  for (const { role, prepare, cases } of ROLE_ACCESS_MATRIX) {
    test.describe(role, () => {
      for (const routeCase of cases) {
        const label = routeCase.allowed ? "allows" : "forbids";

        test(`${label} ${routeCase.path}`, async ({ page }) => {
          const user = await prepare();
          await loginViaUI(page, user.email, user.password, LOCALE);
          await waitForAssignedProfile(page);

          await assertRouteAccess(page, {
            locale: LOCALE,
            path: routeCase.path,
            allowed: routeCase.allowed,
            heading: routeCase.heading,
          });
        });
      }
    });
  }

  test.describe("guest / logout harness", () => {
    test("guest /dashboard redirects to login after networkidle", async ({
      page,
    }) => {
      await assertGuestRedirectsToLogin(page, {
        locale: LOCALE,
        path: "/dashboard",
      });
    });

    test("real Sign out then protected route redirects to login", async ({
      page,
    }) => {
      const admin = await createMosqueAdminWithMosque();
      await loginViaUI(page, admin.email, admin.password, LOCALE);
      await waitForAssignedProfile(page);

      await page.goto(`/${LOCALE}/admin`);
      await logoutViaUI(page, { accountName: admin.fullName });

      await assertGuestRedirectsToLogin(page, {
        locale: LOCALE,
        path: "/dashboard",
      });
    });
  });
});
