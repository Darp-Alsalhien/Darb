import { useQueries } from "@tanstack/react-query";
import { CircleDotIcon } from "lucide-react";
import { useTranslation } from "react-i18next";

import { EmptyState } from "@/components/shared/empty-state.tsx";
import { ErrorState } from "@/components/shared/error-state.tsx";
import { PageHeader } from "@/components/shared/page-header.tsx";
import { SectionCard } from "@/components/shared/section-card.tsx";
import { Badge } from "@/components/ui/badge.tsx";
import { Skeleton } from "@/components/ui/skeleton.tsx";
import { circlesApi } from "@/features/circles/api/circles-api.ts";
import { circleKeys } from "@/features/circles/hooks/query-keys.ts";
import type { CircleResponse } from "@/features/circles/types/index.ts";
import { enrollmentsApi } from "@/features/enrollments/api/enrollments-api.ts";
import { enrollmentKeys } from "@/features/enrollments/hooks/query-keys.ts";
import { useMyChildren } from "@/features/parent-students/hooks/use-parent-students.ts";
import { formatDate, formatTime } from "@/lib/format/dates.ts";

/** 1 January 2024 was a Monday. */
const WEEKDAYS = ["MONDAY", "TUESDAY", "WEDNESDAY", "THURSDAY", "FRIDAY", "SATURDAY", "SUNDAY"];

function formatDays(days: string | null | undefined, locale: string): string {
  if (!days) return "—";
  const names = days.split(",").map((day) => {
    const index = WEEKDAYS.indexOf(day.trim().toUpperCase());
    return index < 0
      ? day.trim()
      : formatDate(`2024-01-0${index + 1}`, locale, { weekday: "long" });
  });
  return new Intl.ListFormat(locale, { type: "unit", style: "short" }).format(names);
}

function CircleCard({ circle, students }: { circle: CircleResponse; students: string[] }) {
  const { t, i18n } = useTranslation(["family", "app"]);
  const rows = [
    [t("app:circles.level"), t(`app:enums.circleLevel.${circle.level}`)],
    [t("app:circles.type"), t(`app:enums.circleType.${circle.type}`)],
    [t("circles.days"), formatDays(circle.daysOfWeek, i18n.language)],
    [
      t("circles.time"),
      circle.startTime && circle.endTime
        ? `${formatTime(circle.startTime, i18n.language)} – ${formatTime(circle.endTime, i18n.language)}`
        : "—",
    ],
    [t("circles.students"), students.join(t("circles.separator"))],
  ];

  return (
    <SectionCard
      title={circle.name}
      action={
        <Badge variant={circle.status === "ACTIVE" ? "default" : "outline"}>
          {t(`app:enums.circleStatus.${circle.status}`)}
        </Badge>
      }
    >
      <dl className="flex flex-col gap-2 text-sm">
        {rows.map(([label, value]) => (
          <div key={label} className="flex justify-between gap-4">
            <dt className="shrink-0 text-muted-foreground">{label}</dt>
            <dd className="min-w-0 text-end font-medium wrap-break-word">
              <bdi>{value}</bdi>
            </dd>
          </div>
        ))}
      </dl>
    </SectionCard>
  );
}

type ParentCirclesViewProps = {
  parentStudentIds: string[];
};

export function ParentCirclesView({ parentStudentIds }: ParentCirclesViewProps) {
  const { t } = useTranslation(["family", "app"]);
  const children = useMyChildren();

  const enrollmentQueries = useQueries({
    queries: parentStudentIds.map((studentId) => ({
      // Every enrollment of the child, same key as useAllStudentEnrollments.
      queryKey: [...enrollmentKeys.students(), studentId, "all"],
      queryFn: ({ signal }: { signal: AbortSignal }) =>
        enrollmentsApi.listByStudentAll(studentId, {}, signal),
    })),
  });

  // circle id -> names of the children attending it
  const attending = new Map<string, string[]>();
  enrollmentQueries.forEach((query, index) => {
    const child = children.data?.find((c) => c.id === parentStudentIds[index]);
    for (const enrollment of query.data?.content ?? []) {
      if (enrollment.status !== "ACTIVE") continue;
      attending.set(enrollment.circleId, [
        ...(attending.get(enrollment.circleId) ?? []),
        child?.fullName ?? "",
      ]);
    }
  });

  const circleQueries = useQueries({
    queries: [...attending.keys()].map((circleId) => ({
      queryKey: circleKeys.detail(circleId),
      queryFn: () => circlesApi.getById(circleId),
    })),
  });

  const all = [...enrollmentQueries, ...circleQueries];
  const loading = children.isLoading || all.some((query) => query.isLoading);
  const failed = all.filter((query) => query.isError);
  const circles = circleQueries.flatMap((query) => (query.data ? [query.data] : []));

  return (
    <div className="flex flex-col gap-6">
      <PageHeader title={t("app:circles.title")} description={t("circles.description")} />
      {failed.length > 0 ? (
        <ErrorState
          description={t("circles.error")}
          onRetry={() => failed.forEach((query) => void query.refetch())}
        />
      ) : null}
      <div className="grid gap-4 md:grid-cols-2 2xl:grid-cols-3">
        {circles.map((circle) => (
          <CircleCard key={circle.id} circle={circle} students={attending.get(circle.id) ?? []} />
        ))}
      </div>
      {loading ? <Skeleton className="h-48 w-full" /> : null}
      {!loading && failed.length === 0 && circles.length === 0 ? (
        <EmptyState
          icon={<CircleDotIcon />}
          title={t("circles.empty")}
          description={t("circles.emptyDescription")}
        />
      ) : null}
    </div>
  );
}
