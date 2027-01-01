import { CalendarClockIcon, CalendarXIcon, TargetIcon, type LucideIcon } from "lucide-react";
import { useId, type ReactNode } from "react";
import { useTranslation } from "react-i18next";
import { Link, useParams } from "react-router-dom";

import { Button } from "@/components/ui/button.tsx";
import { useJourney } from "@/features/journey";
import type { StudentResponse } from "@/features/students/types/index.ts";
import { DEFAULT_LOCALE } from "@/i18n/index.ts";

import { formatDay } from "../lib/dates.ts";
import { isOverdue, useChildAttendance, useChildGoals } from "../lib/queries.ts";

function Item({ icon: Icon, text, action }: { icon: LucideIcon; text: string; action: ReactNode }) {
  return (
    <li className="flex flex-col gap-2 py-3 sm:flex-row sm:items-center sm:justify-between sm:gap-4">
      <span className="flex min-w-0 items-start gap-3">
        <Icon aria-hidden="true" className="mt-0.5 size-5 shrink-0 text-primary" />
        <span className="min-w-0 wrap-break-word">{text}</span>
      </span>
      <span className="shrink-0 ps-8 sm:ps-0">{action}</span>
    </li>
  );
}

function ChildAttention({ child }: { child: StudentResponse }) {
  const { t, i18n } = useTranslation("family");
  const { locale = DEFAULT_LOCALE } = useParams<{ locale: string }>();
  const journey = useJourney(child.id);
  const attendance = useChildAttendance(child.id);
  const goals = useChildGoals(child.id);
  const name = child.fullName ?? "";
  const week = journey.data?.week;

  const absences = week
    ? (attendance.data?.content ?? []).filter(
        (r) => r.status === "ABSENT" && r.sessionDate >= week.start && r.sessionDate <= week.end,
      )
    : [];
  // Excused by the student or parent, not yet confirmed by staff: it still counts as open.
  const waiting = week
    ? (attendance.data?.content ?? []).filter(
        (r) =>
          r.status === "EXCUSED" &&
          r.excuseSelfSubmitted === true &&
          r.sessionDate >= week.start &&
          r.sessionDate <= week.end,
      )
    : [];
  const overdue = (goals.data?.content ?? []).filter(isOverdue);
  // An unexcused absence already says it; do not say it twice.
  const noneAttended =
    !!week &&
    !!attendance.data &&
    week.sessionsScheduled > 0 &&
    week.sessionsAttended === 0 &&
    absences.length === 0 &&
    waiting.length === 0;
  const failed = [journey, attendance, goals].filter((q) => q.isError && !q.data);

  const link = (to: string, label: string) => (
    <Button variant="outline" size="sm" asChild>
      <Link to={`/${locale}${to}`}>{label}</Link>
    </Button>
  );

  return (
    <>
      {absences.map((record) => (
        <Item
          key={record.id}
          icon={CalendarXIcon}
          text={t("attention.absence", {
            name,
            date: formatDay(record.sessionDate, i18n.language),
          })}
          action={link(
            `/attendance?child=${child.id}&record=${record.id}`,
            t("attention.submitExcuse"),
          )}
        />
      ))}
      {waiting.map((record) => (
        <Item
          key={record.id}
          icon={CalendarClockIcon}
          text={t("attention.excuseWaiting", {
            name,
            date: formatDay(record.sessionDate, i18n.language),
          })}
          action={null}
        />
      ))}
      {noneAttended ? (
        <Item
          icon={CalendarClockIcon}
          text={t("attention.noneAttended", { name })}
          action={link(`/family/${child.id}`, t("attention.viewWeek"))}
        />
      ) : null}
      {overdue.map((goal) => (
        <Item
          key={goal.id}
          icon={TargetIcon}
          text={t(goal.dueDate ? "attention.overdue" : "attention.overdueUndated", {
            name,
            title: goal.title,
            date: goal.dueDate ? formatDay(goal.dueDate, i18n.language) : "",
          })}
          action={link(`/family/${child.id}#goals`, t("attention.viewGoals"))}
        />
      ))}
      {failed.length > 0 ? (
        <Item
          icon={CalendarClockIcon}
          text={t("attention.checkFailed", { name })}
          action={
            <Button
              variant="outline"
              size="sm"
              onClick={() => failed.forEach((q) => void q.refetch())}
            >
              {t("attention.retry")}
            </Button>
          }
        />
      ) : null}
    </>
  );
}

/** Shown only when at least one child has something to act on. */
export function NeedsAttention({ items }: { items: StudentResponse[] }) {
  const { t } = useTranslation("family");
  const titleId = useId();

  return (
    <section
      aria-labelledby={titleId}
      className="hidden rounded-xl border border-accent/60 bg-accent/10 px-4 py-3 has-[li]:block sm:px-6"
    >
      <h2 id={titleId} className="pt-1 text-xl">
        {t("attention.title")}
      </h2>
      <ul className="divide-y divide-accent/30">
        {items.map((child) => (
          <ChildAttention key={child.id} child={child} />
        ))}
      </ul>
    </section>
  );
}
