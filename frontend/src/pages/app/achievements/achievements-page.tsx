import { useMemo, useState } from "react";
import { useTranslation } from "react-i18next";
import { useNavigate, useParams } from "react-router-dom";

import { EmptyState } from "@/components/shared/empty-state.tsx";
import { PageHeader } from "@/components/shared/page-header.tsx";
import {
  Select,
  SelectContent,
  SelectItem,
  SelectTrigger,
  SelectValue,
} from "@/components/ui/select.tsx";
import { useAuth } from "@/features/auth/hooks/use-auth.ts";
import {
  useEnrollments,
  useStudentEnrollments,
} from "@/features/enrollments/hooks/use-enrollments.ts";
import { JourneyMapShell } from "@/features/journey-map/components/journey-map-shell.tsx";
import { useStudents } from "@/features/students/hooks/use-students.ts";
import { useWorkspace } from "@/features/workspace/context/workspace-provider.tsx";
import { DEFAULT_LOCALE } from "@/i18n/index.ts";
import { formatShortId } from "@/lib/format/ids.ts";
import { normalizeApiRole } from "@/lib/navigation/app-nav.ts";
import {
  ADMIN_ROLES,
  canManageAchievements,
  hasRole,
} from "@/lib/navigation/role-permissions.ts";

export function AchievementsPage() {
  const { t } = useTranslation("app");
  const navigate = useNavigate();
  const { locale } = useParams<{ locale: string }>();
  const localePrefix = locale ?? DEFAULT_LOCALE;
  const { user } = useAuth();
  const { mosqueId, profile } = useWorkspace();

  const role = user ? normalizeApiRole(user.role) : null;
  const isStudent = role === "STUDENT";
  const isParent = role === "PARENT";
  const isStaff = canManageAchievements(user?.role);
  // Teachers see the map but only admins may change the mosque's world.
  const canPickPack = hasRole(user?.role, ADMIN_ROLES);
  const studentPath = isStudent || isParent;

  const selfStudentId = profile?.studentId ?? "";
  const parentIds = profile?.parentStudentIds ?? [];

  const { data: studentsPage } = useStudents(
    !studentPath && isStaff ? { page: 0, size: 500 } : { page: 0, size: 1 },
  );

  const [selectedStudentId, setSelectedStudentId] = useState<string>("");
  const [selectedCircleId, setSelectedCircleId] = useState<string | null>(null);

  const viewerStudentId = isStudent
    ? selfStudentId
    : isParent
      ? selectedStudentId || parentIds[0] || ""
      : selectedStudentId || studentsPage?.content[0]?.id || "";

  const { data: studentEnrollmentsPage } = useStudentEnrollments(
    viewerStudentId,
    { page: 0, size: 500 },
    { enabled: studentPath && Boolean(viewerStudentId) },
  );
  const { data: staffEnrollmentsPage } = useEnrollments(
    { page: 0, size: 500 },
    { enabled: !studentPath && Boolean(viewerStudentId) },
  );

  const enrolledCircles = useMemo(() => {
    const page = studentPath ? studentEnrollmentsPage : staffEnrollmentsPage;
    return (page?.content ?? [])
      .filter(
        (enrollment) =>
          enrollment.status === "ACTIVE" &&
          enrollment.studentId === viewerStudentId,
      )
      .map((enrollment) => ({
        circleId: enrollment.circleId,
        circleName: enrollment.circleName,
      }));
  }, [
    studentPath,
    studentEnrollmentsPage,
    staffEnrollmentsPage,
    viewerStudentId,
  ]);

  const activeCircleId =
    selectedCircleId ?? enrolledCircles[0]?.circleId ?? "";

  const studentOptions = isParent
    ? parentIds.map((id) => ({
        id,
        label: formatShortId(id),
      }))
    : (studentsPage?.content ?? []).map((student) => ({
        id: student.id,
        label: student.fullName?.trim() || formatShortId(student.id),
      }));

  return (
    <div className="flex flex-col gap-6">
      <PageHeader
        title={t("achievements.title")}
        description={t("journey.description")}
      />

      {!isStudent && studentOptions.length > 0 ? (
        <div className="max-w-xs">
          <Select
            value={viewerStudentId}
            onValueChange={(id) => {
              setSelectedStudentId(id);
              setSelectedCircleId(null);
            }}
          >
            <SelectTrigger>
              <SelectValue placeholder={t("achievements.student")} />
            </SelectTrigger>
            <SelectContent>
              {studentOptions.map((option) => (
                <SelectItem key={option.id} value={option.id}>
                  {option.label}
                </SelectItem>
              ))}
            </SelectContent>
          </Select>
        </div>
      ) : null}

      {enrolledCircles.length > 1 ? (
        <div className="max-w-xs">
          <Select
            value={activeCircleId}
            onValueChange={setSelectedCircleId}
          >
            <SelectTrigger>
              <SelectValue />
            </SelectTrigger>
            <SelectContent>
              {enrolledCircles.map((circle) => (
                <SelectItem key={circle.circleId} value={circle.circleId}>
                  {circle.circleName}
                </SelectItem>
              ))}
            </SelectContent>
          </Select>
        </div>
      ) : null}

      {viewerStudentId && activeCircleId ? (
        <JourneyMapShell
          mosqueId={mosqueId}
          studentId={viewerStudentId}
          circleId={activeCircleId}
          canPickPack={canPickPack}
        />
      ) : (
        <EmptyState
          title={t("journey.needStudentTitle")}
          description={t("journey.needStudentDescription")}
          actionLabel={t("journey.goMemorization")}
          onAction={() => navigate(`/${localePrefix}/memorization`)}
        />
      )}
    </div>
  );
}
