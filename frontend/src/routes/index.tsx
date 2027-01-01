import { createBrowserRouter } from "react-router-dom";

import { GuestRoute } from "./guest-route.tsx";
import { LocaleLayout } from "./locale-layout.tsx";
import { RouteError } from "./route-error.tsx";
import { ProtectedRoute } from "./protected-route.tsx";
import { RoleRoute } from "./role-route.tsx";
import {
  AchievementsPage,
  AdminDashboardPage,
  AttendancePage,
  ChangePasswordPage,
  ChildPage,
  CircleAttendancePage,
  CircleMessagesPage,
  CirclesPage,
  DashboardPage,
  EnrollmentsPage,
  ForbiddenPage,
  JoinRedirectPage,
  JourneyPage,
  LazyPage,
  LoginPage,
  MessagesPage,
  MosqueAdminsPage,
  MosqueDetailPage,
  MosquesPage,
  NotFoundPage,
  NotificationsPage,
  OnboardingPage,
  ParentStudentsPage,
  PaymentsPage,
  ProfilePage,
  ProtectedAppPage,
  RegisterPage,
  ReportsPage,
  RootRedirect,
  StudentDetailPage,
  StudentGoalsPage,
  StudentMemorizationPage,
  StudentsPage,
  TeachersPage,
} from "./route-elements.tsx";

export const router = createBrowserRouter([
  {
    path: "/",
    element: <RootRedirect />,
    errorElement: <RouteError />,
  },
  {
    path: "/:locale",
    element: <LocaleLayout />,
    errorElement: <RouteError />,
    children: [
      {
        // Pathless boundary: errors render inside the locale layout.
        errorElement: <RouteError />,
        children: [
          { index: true, element: <RootRedirect /> },
          {
            path: "login",
            handle: { titleKey: "auth:login.title" },
            element: (
              <GuestRoute>
                <LazyPage>
                  <LoginPage />
                </LazyPage>
              </GuestRoute>
            ),
          },
          {
            path: "register",
            handle: { titleKey: "auth:register.title" },
            element: (
              <GuestRoute>
                <LazyPage>
                  <RegisterPage />
                </LazyPage>
              </GuestRoute>
            ),
          },
          {
            path: "join",
            element: (
              <LazyPage>
                <JoinRedirectPage />
              </LazyPage>
            ),
          },
          {
            path: "onboarding",
            handle: { titleKey: "onboarding.title" },
            element: (
              <ProtectedRoute>
                <LazyPage>
                  <OnboardingPage />
                </LazyPage>
              </ProtectedRoute>
            ),
          },
          {
            path: "forbidden",
            handle: { titleKey: "forbidden.title" },
            element: (
              <ProtectedAppPage>
                <ForbiddenPage />
              </ProtectedAppPage>
            ),
          },
          {
            path: "admin",
            handle: { titleKey: "nav.admin" },
            element: (
              <ProtectedAppPage>
                <RoleRoute allowed={["SUPER_ADMIN", "MOSQUE_ADMIN"]}>
                  <AdminDashboardPage />
                </RoleRoute>
              </ProtectedAppPage>
            ),
          },
          {
            path: "dashboard",
            handle: { titleKey: "auth:dashboard.title" },
            element: (
              <ProtectedAppPage>
                <DashboardPage />
              </ProtectedAppPage>
            ),
          },
          {
            path: "settings/change-password",
            handle: { titleKey: "auth:changePassword.title" },
            element: (
              <ProtectedAppPage>
                <ChangePasswordPage />
              </ProtectedAppPage>
            ),
          },
          {
            path: "students",
            handle: { titleKey: "nav.students" },
            element: (
              <ProtectedAppPage>
                <RoleRoute
                  allowed={["SUPER_ADMIN", "MOSQUE_ADMIN", "TEACHER", "PARENT"]}
                >
                  <StudentsPage />
                </RoleRoute>
              </ProtectedAppPage>
            ),
          },
          {
            path: "students/:id",
            handle: { titleKey: "students.detail" },
            element: (
              <ProtectedAppPage>
                <RoleRoute
                  allowed={["SUPER_ADMIN", "MOSQUE_ADMIN", "TEACHER", "PARENT"]}
                >
                  <StudentDetailPage />
                </RoleRoute>
              </ProtectedAppPage>
            ),
          },
          {
            path: "parent-students",
            handle: { titleKey: "nav.parentStudents" },
            element: (
              <ProtectedAppPage>
                <RoleRoute allowed={["SUPER_ADMIN", "MOSQUE_ADMIN"]}>
                  <ParentStudentsPage />
                </RoleRoute>
              </ProtectedAppPage>
            ),
          },
          {
            path: "circles",
            handle: { titleKey: "nav.circles" },
            element: (
              <ProtectedAppPage>
                <RoleRoute
                  allowed={["SUPER_ADMIN", "MOSQUE_ADMIN", "TEACHER", "STUDENT", "PARENT"]}
                >
                  <CirclesPage />
                </RoleRoute>
              </ProtectedAppPage>
            ),
          },
          {
            path: "enrollments",
            handle: { titleKey: "nav.enrollments" },
            element: (
              <ProtectedAppPage>
                <RoleRoute allowed={["SUPER_ADMIN", "MOSQUE_ADMIN", "TEACHER"]}>
                  <EnrollmentsPage />
                </RoleRoute>
              </ProtectedAppPage>
            ),
          },
          {
            path: "messages",
            handle: { titleKey: "nav.messages" },
            element: (
              <ProtectedAppPage>
                <MessagesPage />
              </ProtectedAppPage>
            ),
          },
          {
            path: "messages/circle/:id",
            handle: { titleKey: "messages.thread" },
            element: (
              <ProtectedAppPage>
                <CircleMessagesPage />
              </ProtectedAppPage>
            ),
          },
          {
            path: "notifications",
            handle: { titleKey: "nav.notifications" },
            element: (
              <ProtectedAppPage>
                <NotificationsPage />
              </ProtectedAppPage>
            ),
          },
          {
            path: "payments",
            handle: { titleKey: "nav.payments" },
            element: (
              <ProtectedAppPage>
                <RoleRoute allowed={["SUPER_ADMIN", "MOSQUE_ADMIN"]}>
                  <PaymentsPage />
                </RoleRoute>
              </ProtectedAppPage>
            ),
          },
          {
            path: "reports",
            handle: { titleKey: "nav.reports" },
            element: (
              <ProtectedAppPage>
                <RoleRoute allowed={["SUPER_ADMIN", "MOSQUE_ADMIN"]}>
                  <ReportsPage />
                </RoleRoute>
              </ProtectedAppPage>
            ),
          },
          {
            path: "attendance",
            handle: { titleKey: "nav.attendance" },
            element: (
              <ProtectedAppPage>
                <RoleRoute allowed={["SUPER_ADMIN", "MOSQUE_ADMIN", "TEACHER", "STUDENT", "PARENT"]}>
                  <AttendancePage />
                </RoleRoute>
              </ProtectedAppPage>
            ),
          },
          {
            path: "attendance/circle/:circleId",
            handle: { titleKey: "nav.attendance" },
            element: (
              <ProtectedAppPage>
                <RoleRoute allowed={["SUPER_ADMIN", "MOSQUE_ADMIN", "TEACHER"]}>
                  <CircleAttendancePage />
                </RoleRoute>
              </ProtectedAppPage>
            ),
          },
          {
            path: "memorization/student/:studentId",
            handle: { titleKey: "memorization.title" },
            element: (
              <ProtectedAppPage>
                <RoleRoute
                  allowed={[
                    "SUPER_ADMIN",
                    "MOSQUE_ADMIN",
                    "TEACHER",
                    "STUDENT",
                    "PARENT",
                  ]}
                >
                  <StudentMemorizationPage />
                </RoleRoute>
              </ProtectedAppPage>
            ),
          },
          {
            path: "goals/student/:studentId",
            handle: { titleKey: "goals.title" },
            element: (
              <ProtectedAppPage>
                <RoleRoute
                  allowed={[
                    "SUPER_ADMIN",
                    "MOSQUE_ADMIN",
                    "TEACHER",
                    "STUDENT",
                    "PARENT",
                  ]}
                >
                  <StudentGoalsPage />
                </RoleRoute>
              </ProtectedAppPage>
            ),
          },
          {
            path: "achievements",
            handle: { titleKey: "nav.achievements" },
            element: (
              <ProtectedAppPage>
                <RoleRoute
                  allowed={["SUPER_ADMIN", "MOSQUE_ADMIN", "TEACHER", "STUDENT", "PARENT"]}
                >
                  <AchievementsPage />
                </RoleRoute>
              </ProtectedAppPage>
            ),
          },
          {
            path: "settings/profile",
            handle: { titleKey: "nav.profile" },
            element: (
              <ProtectedAppPage>
                <ProfilePage />
              </ProtectedAppPage>
            ),
          },
          {
            path: "mosques",
            handle: { titleKey: "nav.mosques" },
            element: (
              <ProtectedAppPage>
                <RoleRoute allowed={["SUPER_ADMIN", "MOSQUE_ADMIN"]}>
                  <MosquesPage />
                </RoleRoute>
              </ProtectedAppPage>
            ),
          },
          {
            path: "mosques/:id",
            handle: { titleKey: "mosques.details" },
            element: (
              <ProtectedAppPage>
                <RoleRoute allowed={["SUPER_ADMIN", "MOSQUE_ADMIN"]}>
                  <MosqueDetailPage />
                </RoleRoute>
              </ProtectedAppPage>
            ),
          },
          {
            path: "mosque-admins",
            handle: { titleKey: "nav.mosqueAdmins" },
            element: (
              <ProtectedAppPage>
                <RoleRoute allowed={["SUPER_ADMIN"]}>
                  <MosqueAdminsPage />
                </RoleRoute>
              </ProtectedAppPage>
            ),
          },
          {
            path: "teachers",
            handle: { titleKey: "nav.teachers" },
            element: (
              <ProtectedAppPage>
                <RoleRoute allowed={["SUPER_ADMIN", "MOSQUE_ADMIN"]}>
                  <TeachersPage />
                </RoleRoute>
              </ProtectedAppPage>
            ),
          },
          {
            path: "journey",
            handle: { titleKey: "journey.title" },
            element: (
              <ProtectedAppPage>
                <RoleRoute allowed={["STUDENT"]}>
                  <JourneyPage />
                </RoleRoute>
              </ProtectedAppPage>
            ),
          },
          {
            path: "family/:studentId",
            handle: { titleKey: "family.childTitle" },
            element: (
              <ProtectedAppPage>
                <RoleRoute allowed={["PARENT"]}>
                  <ChildPage />
                </RoleRoute>
              </ProtectedAppPage>
            ),
          },
          {
            path: "*",
            handle: { titleKey: "notFound.title" },
            element: (
              <LazyPage>
                <NotFoundPage />
              </LazyPage>
            ),
          },
        ],
      },
    ],
  },
]);
