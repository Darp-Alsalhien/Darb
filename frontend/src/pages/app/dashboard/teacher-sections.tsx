import { useQueries, useQueryClient } from "@tanstack/react-query";
import { CheckCircle2Icon, HeartHandshakeIcon, UserCheckIcon } from "lucide-react";
import { useTranslation } from "react-i18next";
import { Link, useParams } from "react-router-dom";
import { toast } from "sonner";

import { EmptyState } from "@/components/shared/empty-state.tsx";
import { ErrorState } from "@/components/shared/error-state.tsx";
import { SectionCard } from "@/components/shared/section-card.tsx";
import { Button } from "@/components/ui/button";
import { Skeleton } from "@/components/ui/skeleton";
import { attendanceApi } from "@/features/attendance/api/attendance-api.ts";
import { attendanceKeys } from "@/features/attendance/hooks/attendance-keys.ts";
import {
  useAllCircles,
} from "@/features/circles/hooks/use-circles.ts";
import type { CircleResponse } from "@/features/circles/types/index.ts";
import {
  useAllEnrollments,
} from "@/features/enrollments/hooks/use-enrollments.ts";
import { useLeaderboard } from "@/features/journey/index.ts";
import { memorizationApi } from "@/features/memorization/api/memorization-api.ts";
import { memorizationKeys } from "@/features/memorization/hooks/memorization-keys.ts";
import { useUpdateMemorization } from "@/features/memorization/hooks/use-memorization.ts";
import type { MemorizationProgressResponse } from "@/features/memorization/types/index.ts";
import { useWorkspace } from "@/features/workspace/context/workspace-provider.tsx";
import { DEFAULT_LOCALE } from "@/i18n/index.ts";
import { toMutationError } from "@/lib/errors/map-api-error.ts";
import { formatDate, formatTime, todayLocalIso } from "@/lib/format/dates.ts";
import { formatShortId } from "@/lib/format/ids.ts";
import { surahName } from "@/lib/quran/surahs.ts";
import { cn } from "@/lib/utils.ts";
import { parseDays, todayWeekDay } from "@/lib/format/week-days.ts";
import type { RecitationGrade } from "@/lib/types/api.ts";

const GRADES: RecitationGrade[] = ["EXCELLENT", "VERY_GOOD", "GOOD", "ACCEPTABLE", "POOR"];
const GRADING_SHOWN = 6;
const RECENT = { page: 0, size: 200, sort: "sessionDate,desc" };

/** The first day of the 14-day window that ends today. */
function windowStart(): string {
  const day = new Date();
  day.setDate(day.getDate() - 13);
  return todayLocalIso(day);
}

export function TeacherToday() {
  const { t } = useTranslation("staff");
  const { profile } = useWorkspace();
  const circlesQuery = useAllCircles();
  const enrollmentsQuery = useAllEnrollments();
  const circles = (circlesQuery.data?.content ?? []).filter(
    (circle) => circle.teacherId === profile?.teacherId && circle.status === "ACTIVE",
  );

  const attendance = useQueries({
    queries: circles.map((circle) => ({
      queryKey: attendanceKeys.circle(circle.id, RECENT),
      queryFn: () => attendanceApi.listByCircle(circle.id, RECENT),
    })),
  });
  const recitations = useQueries({
    queries: circles.map((circle) => ({
      queryKey: memorizationKeys.circle(circle.id, RECENT),
      queryFn: () => memorizationApi.listByCircle(circle.id, RECENT),
    })),
  });

  if (circlesQuery.isError || enrollmentsQuery.isError) {
    return (
      <ErrorState
        onRetry={() => {
          void circlesQuery.refetch();
          void enrollmentsQuery.refetch();
        }}
      />
    );
  }
  if (!circlesQuery.data || !enrollmentsQuery.data) {
    return <Skeleton className="h-64 w-full" />;
  }
  if (circles.length === 0) {
    return <EmptyState description={t("teacher.noCircles")} />;
  }

  const enrollments = enrollmentsQuery.data.content.filter((e) => e.status === "ACTIVE");
  const records = attendance.flatMap((query) => query.data?.content ?? []);

  return (
    <div className="flex min-w-0 flex-col gap-3 sm:gap-4">
      <TodaysCircles
        circles={circles}
        enrolled={(circleId) => enrollments.filter((e) => e.circleId === circleId).length}
        recorded={(circleId) =>
          records.filter((r) => r.circleId === circleId && r.sessionDate === todayLocalIso()).length
        }
      />
      <GradingQueue
        isLoading={recitations.some((query) => query.isLoading)}
        isError={recitations.some((query) => query.isError)}
        onRetry={() => recitations.forEach((query) => void query.refetch())}
        items={recitations
          .flatMap((query) => query.data?.content ?? [])
          .filter((item) => item.selfReported && !item.verified)
          .sort((a, b) => a.sessionDate.localeCompare(b.sessionDate))}
        circleName={(circleId) => circles.find((c) => c.id === circleId)?.name ?? ""}
      />
      <SectionCard title={t("teacher.week")}>
        <ul className={cn("grid gap-3 sm:gap-4", circles.length > 1 && "md:grid-cols-2")}>
          {circles.map((circle) => (
            <CircleWeek key={circle.id} circle={circle} />
          ))}
        </ul>
      </SectionCard>
      <KindWord
        isLoading={attendance.some((query) => query.isLoading)}
        isError={attendance.some((query) => query.isError)}
        onRetry={() => attendance.forEach((query) => void query.refetch())}
        items={enrollments.flatMap((enrollment) => {
          const since = windowStart();
          const absences = records.filter(
            (r) => r.enrollmentId === enrollment.id && r.status === "ABSENT" && r.sessionDate >= since,
          ).length;
          return absences >= 2 ? [{ enrollment, absences }] : [];
        })}
      />
    </div>
  );
}

function TodaysCircles({
  circles,
  enrolled,
  recorded,
}: {
  circles: CircleResponse[];
  enrolled: (circleId: string) => number;
  recorded: (circleId: string) => number;
}) {
  const { t, i18n } = useTranslation("staff");
  const { locale = DEFAULT_LOCALE } = useParams<{ locale: string }>();
  const today = todayWeekDay();
  const due = circles
    .filter((circle) => parseDays(circle.daysOfWeek).includes(today))
    .sort((a, b) => (a.startTime ?? "").localeCompare(b.startTime ?? ""));
  const others = circles.filter((circle) => !due.includes(circle));

  const row = (circle: CircleResponse, primary: boolean) => (
    <li
      key={circle.id}
      className="flex flex-col gap-2 rounded-xl border border-border p-3 sm:flex-row sm:items-center sm:justify-between sm:gap-3 sm:p-4"
    >
      <div className="min-w-0">
        <p className="font-medium wrap-break-word">{circle.name}</p>
        <p className="text-sm text-muted-foreground">
          {circle.startTime ? `${formatTime(circle.startTime, i18n.language)} · ` : ""}
          {t("teacher.students", { total: enrolled(circle.id) })}
        </p>
        {recorded(circle.id) > 0 ? (
          <p className="flex items-center gap-1.5 text-sm text-primary">
            <CheckCircle2Icon aria-hidden="true" className="size-4 shrink-0" />
            {t("teacher.attendanceTaken", { done: recorded(circle.id), total: enrolled(circle.id) })}
          </p>
        ) : null}
      </div>
      <Button asChild variant={primary ? "default" : "outline"} className="min-h-11">
        <Link to={`/${locale}/attendance/circle/${circle.id}`}>
          <UserCheckIcon data-icon="inline-start" />
          {t("teacher.takeAttendance")}
        </Link>
      </Button>
    </li>
  );

  return (
    <SectionCard title={t("teacher.today")}>
      <div className="flex flex-col gap-3">
        {due.length ? (
          <ul className="flex flex-col gap-3">{due.map((circle) => row(circle, true))}</ul>
        ) : (
          <p className="text-sm text-muted-foreground">{t("teacher.todayNone")}</p>
        )}
        {others.length ? (
          <>
            <h3 className="pt-2 text-base">{t("teacher.otherCircles")}</h3>
            <ul className="flex flex-col gap-3">{others.map((circle) => row(circle, false))}</ul>
          </>
        ) : null}
      </div>
    </SectionCard>
  );
}

function GradingQueue({
  items,
  isLoading,
  isError,
  onRetry,
  circleName,
}: {
  items: MemorizationProgressResponse[];
  isLoading: boolean;
  isError: boolean;
  onRetry: () => void;
  circleName: (circleId: string) => string;
}) {
  const { t, i18n } = useTranslation(["staff", "app"]);
  const queryClient = useQueryClient();
  const update = useUpdateMemorization();
  const nameOf = (item: MemorizationProgressResponse) => item.studentName ?? formatShortId(item.studentId);

  async function grade(item: MemorizationProgressResponse, value: RecitationGrade) {
    try {
      await update.mutateAsync({ id: item.id, body: { grade: value } });
      // Points, badges and the weekly ranking follow the grade.
      void queryClient.invalidateQueries({ queryKey: ["journey"] });
      toast.success(t("teacher.graded", { name: nameOf(item) }));
    } catch (error) {
      toast.error(toMutationError(error, t).message);
    }
  }

  return (
    <SectionCard title={t("teacher.grading")} description={t("teacher.gradingDescription")}>
      {isError ? (
        <ErrorState onRetry={onRetry} />
      ) : isLoading ? (
        <Skeleton className="h-24 w-full" />
      ) : items.length === 0 ? (
        <p className="text-sm text-muted-foreground">{t("teacher.gradingNone")}</p>
      ) : (
        <div className="flex flex-col gap-3">
          <ul className="flex flex-col gap-3">
            {items.slice(0, GRADING_SHOWN).map((item) => (
              <li key={item.id} className="flex flex-col gap-2 rounded-xl border border-border p-3 sm:gap-3 sm:p-4">
                <div className="min-w-0">
                  <p className="font-medium wrap-break-word">{nameOf(item)}</p>
                  <p className="text-sm text-muted-foreground">
                    {t("teacher.recitation", {
                      surah: surahName(item.surahNumber, i18n.language),
                      from: item.ayahFrom,
                      to: item.ayahTo,
                    })}
                    {" · "}
                    {formatDate(item.sessionDate, i18n.language)}
                    {" · "}
                    {circleName(item.circleId)}
                  </p>
                </div>
                <div
                  role="group"
                  aria-label={t("teacher.gradeFor", { name: nameOf(item) })}
                  className="grid grid-cols-3 gap-1.5 sm:grid-cols-5 sm:gap-2"
                >
                  {GRADES.map((value) => (
                    <Button
                      key={value}
                      variant="outline"
                      size="sm"
                      className="h-auto min-h-11 px-2 whitespace-normal"
                      disabled={update.isPending && update.variables?.id === item.id}
                      onClick={() => void grade(item, value)}
                    >
                      {t(`app:memorization.grades.${value}`)}
                    </Button>
                  ))}
                </div>
              </li>
            ))}
          </ul>
          {items.length > GRADING_SHOWN ? (
            <p className="text-sm text-muted-foreground">
              {t("teacher.more", { shown: GRADING_SHOWN, total: items.length })}
            </p>
          ) : null}
        </div>
      )}
    </SectionCard>
  );
}

function CircleWeek({ circle }: { circle: CircleResponse }) {
  const { t } = useTranslation("staff");
  const board = useLeaderboard(circle.id);
  const challenge = board.data?.challenge;
  const top = (board.data?.all ?? []).filter((entry) => entry.points > 0).slice(0, 3);

  return (
    <li className="flex min-w-0 flex-col gap-2 rounded-xl border border-border p-3 sm:gap-3 sm:p-4">
      <h3 className="text-lg wrap-break-word">{circle.name}</h3>
      {board.isError ? (
        <ErrorState onRetry={() => void board.refetch()} />
      ) : !board.data || !challenge ? (
        <Skeleton className="h-24 w-full" />
      ) : (
        <>
          <div className="flex flex-col gap-1.5">
            <p className="text-sm">
              {t("teacher.challenge", { current: challenge.currentPoints, target: challenge.targetPoints })}
            </p>
            <progress
              className="h-2 w-full overflow-hidden rounded-full bg-muted [&::-moz-progress-bar]:bg-primary [&::-webkit-progress-bar]:bg-muted [&::-webkit-progress-value]:bg-primary"
              aria-label={circle.name}
              value={Math.min(challenge.currentPoints, challenge.targetPoints)}
              max={challenge.targetPoints || 1}
            />
            {challenge.completed ? (
              <p className="text-sm font-medium text-primary">{t("teacher.challengeDone")}</p>
            ) : null}
          </div>
          {top.length ? (
            <ol className="flex flex-col gap-1">
              {top.map((entry) => (
                <li key={entry.studentId} className="flex items-baseline justify-between gap-3 text-sm">
                  <span className="min-w-0 wrap-break-word">
                    <span className="text-muted-foreground tabular-nums">{entry.rank}. </span>
                    <bdi>{entry.fullName}</bdi>
                  </span>
                  <span className="shrink-0 tabular-nums">{t("teacher.points", { points: entry.points })}</span>
                </li>
              ))}
            </ol>
          ) : (
            <p className="text-sm text-muted-foreground">{t("teacher.topNone")}</p>
          )}
        </>
      )}
    </li>
  );
}

function KindWord({
  items,
  isLoading,
  isError,
  onRetry,
}: {
  items: { enrollment: { id: string; studentId: string; studentName?: string; circleName?: string }; absences: number }[];
  isLoading: boolean;
  isError: boolean;
  onRetry: () => void;
}) {
  const { t } = useTranslation("staff");
  const { locale = DEFAULT_LOCALE } = useParams<{ locale: string }>();

  return (
    <SectionCard title={t("teacher.care")} description={t("teacher.careDescription")}>
      {isError ? (
        <ErrorState onRetry={onRetry} />
      ) : isLoading ? (
        <Skeleton className="h-16 w-full" />
      ) : items.length === 0 ? (
        <p className="text-sm text-muted-foreground">{t("teacher.careNone")}</p>
      ) : (
        <ul className="flex flex-col gap-2">
          {items.map(({ enrollment, absences }) => (
            <li key={enrollment.id}>
              <Link
                to={`/${locale}/students/${enrollment.studentId}`}
                className="flex min-h-11 items-center gap-3 rounded-xl border border-border p-3 hover:bg-muted/40"
              >
                <HeartHandshakeIcon aria-hidden="true" className="size-5 shrink-0 text-primary" />
                <span className="min-w-0 flex-1">
                  <span className="block font-medium wrap-break-word">
                    {enrollment.studentName ?? formatShortId(enrollment.studentId)}
                  </span>
                  <span className="block text-sm text-muted-foreground">
                    {enrollment.circleName} · {t("teacher.absences", { total: absences })}
                  </span>
                </span>
              </Link>
            </li>
          ))}
        </ul>
      )}
    </SectionCard>
  );
}
