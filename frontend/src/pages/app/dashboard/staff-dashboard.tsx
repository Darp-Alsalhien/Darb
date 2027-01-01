import { CircleDot, ClipboardList, MessageSquare, UserCheck, Users } from "lucide-react";
import { useTranslation } from "react-i18next";
import { useParams } from "react-router-dom";

import { useAuth } from "@/features/auth/hooks/use-auth.ts";
import { DEFAULT_LOCALE } from "@/i18n/index.ts";
import { normalizeApiRole } from "@/lib/navigation/app-nav.ts";

import { DashboardLayout, MyMosqueCard, type DashboardLink } from "./dashboard-parts.tsx";
import { TeacherToday } from "./teacher-sections.tsx";

/** Teachers, mosque admins and super admins. */
export function StaffDashboard() {
  const { t } = useTranslation("app");
  const { locale } = useParams<{ locale: string }>();
  const localePrefix = locale ?? DEFAULT_LOCALE;
  const { user } = useAuth();
  const isTeacher = normalizeApiRole(user?.role ?? "") === "TEACHER";

  const links: DashboardLink[] = [
    { to: `/${localePrefix}/circles`, icon: CircleDot, title: t("nav.circles"), description: t("circles.description") },
    { to: `/${localePrefix}/students`, icon: Users, title: t("nav.students"), description: t("students.description") },
    ...(isTeacher
      ? [{ to: `/${localePrefix}/enrollments`, icon: ClipboardList, title: t("nav.enrollments"), description: t("enrollments.description") }]
      : []),
    { to: `/${localePrefix}/attendance`, icon: UserCheck, title: t("nav.attendance"), description: t("attendance.description") },
    { to: `/${localePrefix}/messages`, icon: MessageSquare, title: t("nav.messages"), description: t("messages.description") },
  ];

  return (
    <DashboardLayout links={links} lead={isTeacher ? <TeacherToday /> : null}>
      {isTeacher && <MyMosqueCard />}
    </DashboardLayout>
  );
}
