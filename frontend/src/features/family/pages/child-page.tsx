import { ArrowLeftIcon, BookOpenIcon, CalendarCheckIcon, CircleStarIcon, SparklesIcon } from "lucide-react";
import { useEffect, useState } from "react";
import { useTranslation } from "react-i18next";
import { Link, useLocation, useParams } from "react-router-dom";

import { LivingPath } from "@/components/living-path/index.ts";
import { EmptyState } from "@/components/shared/empty-state.tsx";
import { ErrorState } from "@/components/shared/error-state.tsx";
import { PageHeader } from "@/components/shared/page-header.tsx";
import { SectionCard } from "@/components/shared/section-card.tsx";
import { StatCard } from "@/components/shared/stat-card.tsx";
import { Badge } from "@/components/ui/badge.tsx";
import { Button } from "@/components/ui/button.tsx";
import { Skeleton } from "@/components/ui/skeleton.tsx";
import {
  BadgeGrid,
  ChallengeCard,
  StreakCard,
  useEncouragements,
  useJourney,
  useLeaderboard,
  WeekChart,
  type Journey,
} from "@/features/journey";
import { nextBadge } from "@/features/journey/badge-families.ts";
import { useMemorizationByStudent } from "@/features/memorization/hooks/use-memorization.ts";
import type { MemorizationProgressResponse } from "@/features/memorization/types/index.ts";
import { useMyChildren } from "@/features/parent-students/hooks/use-parent-students.ts";
import type { StudentResponse } from "@/features/students/types/index.ts";
import { DEFAULT_LOCALE } from "@/i18n/index.ts";
import { surahName } from "@/lib/quran/surahs.ts";
import { formatDateTime, todayLocalIso } from "@/lib/format/dates.ts";
import { cn } from "@/lib/utils";

import { AttendanceDayList } from "../components/attendance-day-list.tsx";
import { EncourageButton } from "../components/encourage-button.tsx";
import { Motif } from "../components/motifs.tsx";
import { NoChildState } from "../components/no-child.tsx";
import { QueryContent } from "../components/query-content.tsx";
import { addDays, formatDay, mondayOf } from "../lib/dates.ts";
import { isOverdue, useChildAttendance, useChildGoals } from "../lib/queries.ts";

export function ChildPage() {
  const { t } = useTranslation("family");
  const { locale = DEFAULT_LOCALE, studentId } = useParams<{
    locale: string;
    studentId: string;
  }>();
  const children = useMyChildren();

  if (children.data === undefined) {
    return children.isError ? (
      <ErrorState description={t("children.error")} onRetry={() => void children.refetch()} />
    ) : (
      <div className="flex flex-col gap-4">
        <Skeleton className="h-10 w-64" />
        <Skeleton className="h-64 w-full" />
      </div>
    );
  }
  if (children.data.length === 0) return <NoChildState />;

  const child = children.data.find((c) => c.id === studentId);
  // Nothing about an unlinked student is requested, let alone shown.
  if (!child) {
    return (
      <div role="alert">
        <EmptyState
          title={t("child.unlinkedTitle")}
          description={t("child.unlinkedDescription")}
          action={
            <Button asChild>
              <Link to={`/${locale}/dashboard`}>{t("child.backToDashboard")}</Link>
            </Button>
          }
        />
      </div>
    );
  }

  return <ChildDetail key={child.id} child={child} siblings={children.data} />;
}

function ChildDetail({ child, siblings }: { child: StudentResponse; siblings: StudentResponse[] }) {
  const { t, i18n } = useTranslation("family");
  const { locale = DEFAULT_LOCALE } = useParams<{ locale: string }>();
  const { hash } = useLocation();
  const journey = useJourney(child.id);
  const name = child.fullName ?? "";

  useEffect(() => {
    if (hash && journey.data) document.querySelector(hash)?.scrollIntoView();
  }, [hash, journey.data]);

  return (
    <div className="flex flex-col gap-6">
      <div className="flex flex-col gap-3">
        <Button variant="ghost" size="sm" className="-ms-2 self-start" asChild>
          <Link to={`/${locale}/dashboard`}>
            <ArrowLeftIcon data-icon="inline-start" aria-hidden="true" className="rtl:-scale-x-100" />
            {t("child.back")}
          </Link>
        </Button>
        {siblings.length > 1 ? (
          <nav aria-label={t("common.childSwitcher")}>
            <ul className="flex flex-wrap gap-2">
              {siblings.map((sibling) => (
                <li key={sibling.id} className="max-w-full">
                  <Link
                    to={`/${locale}/family/${sibling.id}`}
                    aria-current={sibling.id === child.id ? "page" : undefined}
                    className={cn(
                      "block max-w-full rounded-full border px-4 py-2 text-sm font-semibold wrap-break-word focus-visible:ring-2 focus-visible:ring-ring focus-visible:outline-hidden",
                      sibling.id === child.id
                        ? "border-primary bg-primary text-primary-foreground"
                        : "border-border bg-card hover:bg-muted",
                    )}
                  >
                    <bdi>{sibling.fullName}</bdi>
                  </Link>
                </li>
              ))}
            </ul>
          </nav>
        ) : null}
        <PageHeader
          title={name}
          description={child.mosqueName}
          actions={<EncourageButton studentId={child.id} childName={name} />}
        />
      </div>

      {journey.data ? (
        <Week journey={journey.data} name={name} />
      ) : journey.isError ? (
        <ErrorState
          description={t("card.loadError", { name })}
          onRetry={() => void journey.refetch()}
        />
      ) : (
        <Skeleton className="h-72 w-full" />
      )}

      <div className="grid items-start gap-6 xl:grid-cols-2">
        <div className="flex min-w-0 flex-col gap-6">
          {journey.data ? (
            <SectionCard title={t("child.progressTitle")}>
              <WeekChart history={journey.data.history} />
            </SectionCard>
          ) : null}
          <Attendance studentId={child.id} name={name} />
        </div>
        <div className="flex min-w-0 flex-col gap-6">
          <Goals studentId={child.id} />
          <Recitations studentId={child.id} />
          {journey.data ? (
            journey.data.circles.length === 0 ? (
              <p className="text-sm text-muted-foreground">{t("child.noCircle")}</p>
            ) : (
              journey.data.circles.map((circle) => (
                <Circle key={circle.id} circle={circle} studentId={child.id} />
              ))
            )
          ) : null}
          <Encouragements studentId={child.id} locale={i18n.language} />
        </div>
      </div>

      {journey.data ? (
        <Badges badges={journey.data.badges} />
      ) : null}
    </div>
  );
}

/** Earned badges and the nearest next one; all of them on request. */
function Badges({ badges }: { badges: Journey["badges"] }) {
  const { t } = useTranslation("family");
  const [all, setAll] = useState(false);
  const earned = badges.filter((badge) => badge.earned);
  const next = nextBadge(badges);

  return (
    <SectionCard
      title={t("child.badgesTitle")}
      description={t("child.badgesEarned", { earned: earned.length, total: badges.length })}
      action={
        <Button variant="outline" size="sm" aria-expanded={all} onClick={() => setAll(!all)}>
          {all ? t("child.showFewer") : t("child.showAll")}
        </Button>
      }
    >
      <BadgeGrid badges={all ? badges : next ? [...earned, next] : earned} grouped={all} />
    </SectionCard>
  );
}

/** The serif font's default figures read badly in large counts. */
const LINING = "[&_p]:lining-nums [&_p]:proportional-nums";

function Week({ journey, name }: { journey: Journey; name: string }) {
  const { t } = useTranslation("family");
  const { week, memorizedJuz, totalJuz } = journey;

  return (
    <section aria-label={t("child.weekTitle")} className="flex flex-col gap-3">
      <div className="flex flex-col gap-2">
        <LivingPath
          size="compact"
          completed={memorizedJuz}
          world={journey.pathWorld ?? "VALLEY"}
          label={t("card.pathLabel", { name, done: memorizedJuz, total: totalJuz })}
        />
        <p className="font-serif text-xl font-semibold lining-nums">
          {t("card.juz", { done: memorizedJuz, total: totalJuz })}
        </p>
      </div>
      <h2 className="text-xl">{t("child.weekTitle")}</h2>
      <div className="grid grid-cols-2 gap-3 lg:grid-cols-4">
        <StatCard
          className={LINING}
          icon={CalendarCheckIcon}
          title={t("card.sessions")}
          value={
            week.sessionsScheduled > 0
              ? t("card.sessionsValue", {
                  attended: week.sessionsAttended,
                  scheduled: week.sessionsScheduled,
                })
              : "—"
          }
        />
        <StatCard className={LINING} title={t("card.recitations")} value={week.recitations} icon={BookOpenIcon} />
        <StatCard className={LINING} title={t("card.points")} value={week.points} icon={SparklesIcon} />
        <StreakCard
          className={LINING}
          currentStreak={journey.currentStreak}
          longestStreak={journey.longestStreak}
        />
      </div>
    </section>
  );
}

function Attendance({ studentId, name }: { studentId: string; name: string }) {
  const { t } = useTranslation("family");
  const query = useChildAttendance(studentId);
  const from = addDays(mondayOf(todayLocalIso()), -21);

  return (
    <SectionCard title={t("child.attendanceTitle")}>
      <QueryContent
        query={query}
        empty={t("attendance.empty")}
        isEmpty={(page) => !page.content.some((r) => r.sessionDate >= from)}
      >
        {(page) => (
          <AttendanceDayList
            records={page.content.filter((r) => r.sessionDate >= from)}
            childName={name}
          />
        )}
      </QueryContent>
    </SectionCard>
  );
}

function Goals({ studentId }: { studentId: string }) {
  const { t, i18n } = useTranslation("family");
  const query = useChildGoals(studentId);

  return (
    <div id="goals" className="scroll-mt-20">
      <SectionCard title={t("child.goalsTitle")}>
        <QueryContent
          query={query}
          empty={t("child.noGoals")}
          isEmpty={(page) => page.content.length === 0}
        >
          {(page) => (
            <ul className="divide-y divide-border">
              {[...page.content]
                // Open goals first, by due date; finished ones after.
                .sort(
                  (a, b) =>
                    Number(a.status === "COMPLETED") - Number(b.status === "COMPLETED") ||
                    (a.dueDate ?? "").localeCompare(b.dueDate ?? ""),
                )
                .map((goal) => {
                  const status = isOverdue(goal) ? "OVERDUE" : (goal.status ?? "IN_PROGRESS");
                  const date =
                    status === "COMPLETED" ? goal.completedDate : goal.dueDate;
                  return (
                    <li key={goal.id} className="flex flex-col gap-1.5 py-3">
                      <p className="font-medium wrap-break-word">
                        <bdi>{goal.title}</bdi>
                      </p>
                      <div className="flex flex-wrap items-center gap-2 text-sm text-muted-foreground">
                        <Badge variant={status === "COMPLETED" ? "default" : "outline"}>
                          {t(`goalStatus.${status}`)}
                        </Badge>
                        {date ? (
                          <span>
                            {t(status === "COMPLETED" ? "goalDone" : "card.due", {
                              date: formatDay(date, i18n.language),
                            })}
                          </span>
                        ) : null}
                      </div>
                    </li>
                  );
                })}
            </ul>
          )}
        </QueryContent>
      </SectionCard>
    </div>
  );
}

/** The API also says who logged an entry; the shared type does not list it yet. */
type Recitation = MemorizationProgressResponse & { selfReported?: boolean; verified?: boolean };

function Recitations({ studentId }: { studentId: string }) {
  const { t, i18n } = useTranslation("family");
  const query = useMemorizationByStudent(studentId, {
    page: 0,
    size: 5,
    sort: "sessionDate,desc",
  });

  return (
    <SectionCard title={t("child.recitationsTitle")}>
      <QueryContent
        query={query}
        empty={t("child.noRecitations")}
        isEmpty={(page) => page.content.length === 0}
      >
        {(page) => (
          <ul className="divide-y divide-border">
            {page.content.map((entry: Recitation) => (
              <li key={entry.id} className="flex flex-col gap-1.5 py-3">
                <div className="flex flex-wrap items-start justify-between gap-2">
                  <p className="font-medium">
                    {t("child.surah", {
                      surah: surahName(entry.surahNumber, i18n.language),
                      from: entry.ayahFrom,
                      to: entry.ayahTo,
                    })}
                  </p>
                  <Badge variant="outline">
                    {entry.grade ? t(`grade.${entry.grade}`) : t("child.noGrade")}
                  </Badge>
                </div>
                <p className="text-sm text-muted-foreground">
                  {formatDay(entry.sessionDate, i18n.language)}
                </p>
                {entry.selfReported && !entry.verified ? (
                  <p className="text-sm text-muted-foreground">{t("child.selfReported")}</p>
                ) : null}
                {entry.teacherNotes ? (
                  <p className="rounded-lg bg-muted/60 px-3 py-2 text-sm wrap-break-word">
                    <span className="font-semibold">{t("child.teacherNote")}: </span>
                    <bdi>{entry.teacherNotes}</bdi>
                  </p>
                ) : null}
              </li>
            ))}
          </ul>
        )}
      </QueryContent>
    </SectionCard>
  );
}

function Encouragements({ studentId, locale }: { studentId: string; locale: string }) {
  const { t } = useTranslation("family");
  const query = useEncouragements(studentId);
  const [all, setAll] = useState(false);

  return (
    <SectionCard title={t("child.encouragementsTitle")}>
      <QueryContent
        query={query}
        empty={t("child.noEncouragements")}
        isEmpty={(items) => items.length === 0}
      >
        {(items) => (
          <div className="flex flex-col gap-2">
            <ul className="divide-y divide-border">
              {(all ? items : items.slice(0, 4)).map((item) => (
                <li key={item.id} className="flex items-center gap-3 py-3">
                  <Motif code={item.code} className="text-primary" />
                  <div className="flex min-w-0 flex-col">
                    <p className="font-semibold">{t(`encourage.cards.${item.code}`)}</p>
                    <p className="text-sm wrap-break-word text-muted-foreground">
                      <bdi>{t("child.sentBy", { name: item.parentName })}</bdi>
                      {" · "}
                      <bdi>{formatDateTime(item.createdAt, locale)}</bdi>
                    </p>
                  </div>
                </li>
              ))}
            </ul>
            {items.length > 4 && !all ? (
              <Button variant="ghost" size="sm" className="self-start" onClick={() => setAll(true)}>
                {t("child.showAll")}
              </Button>
            ) : null}
          </div>
        )}
      </QueryContent>
    </SectionCard>
  );
}

function Circle({ circle, studentId }: { circle: Journey["circles"][number]; studentId: string }) {
  const { t } = useTranslation("family");
  const query = useLeaderboard(circle.id, studentId);

  return (
    <div className="flex flex-col gap-3">
      <SectionCard
        title={t("child.circleTitle", { name: circle.name })}
        action={<CircleStarIcon aria-hidden="true" className="size-5 text-primary" />}
      >
        <QueryContent query={query}>
          {(board) => (
            <p className={board.me ? "font-serif text-2xl font-semibold" : "text-sm text-muted-foreground"}>
              {board.me
                ? t("child.rank", { rank: board.me.rank, count: board.participants })
                : t("child.notRanked")}
            </p>
          )}
        </QueryContent>
      </SectionCard>
      {query.data ? <ChallengeCard challenge={query.data.challenge} /> : null}
    </div>
  );
}
