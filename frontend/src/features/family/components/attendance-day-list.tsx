import {
  CalendarOffIcon,
  CheckIcon,
  ClockIcon,
  FileCheckIcon,
  XIcon,
  type LucideIcon,
} from "lucide-react";
import { useState } from "react";
import { useTranslation } from "react-i18next";

import { Button } from "@/components/ui/button.tsx";
import type { AttendanceResponse } from "@/features/attendance/types/index.ts";
import { formatDate, formatTime } from "@/lib/format/dates.ts";
import type { AttendanceStatus } from "@/lib/types/api.ts";
import { cn } from "@/lib/utils";

import { formatDay, mondayOf } from "../lib/dates.ts";
import { ExcuseDialog } from "./excuse-dialog.tsx";

const STATUS: Record<AttendanceStatus, { icon: LucideIcon; className: string }> = {
  PRESENT: { icon: CheckIcon, className: "border-primary/40 bg-primary/10" },
  LATE: { icon: ClockIcon, className: "border-accent/60 bg-accent/15" },
  ABSENT: { icon: XIcon, className: "border-destructive/50 bg-destructive/10" },
  EXCUSED: { icon: FileCheckIcon, className: "border-border bg-muted" },
  HOLIDAY: { icon: CalendarOffIcon, className: "border-dashed border-border" },
};

export function StatusLabel({ status, label }: { status: AttendanceStatus; label?: string }) {
  const { t } = useTranslation("app");
  const { icon: Icon, className } = STATUS[status];
  return (
    <span
      className={cn(
        "inline-flex items-center gap-1.5 rounded-full border px-2.5 py-1 text-xs font-semibold text-foreground",
        label ? "max-w-full wrap-break-word" : "shrink-0",
        className,
      )}
    >
      <Icon aria-hidden="true" className="size-3.5 shrink-0" />
      {label ?? t(`attendance.statuses.${status}`)}
    </span>
  );
}

type AttendanceDayListProps = {
  records: AttendanceResponse[];
  childName: string;
  /** Record to mark, e.g. the one an "excuse" link points at. */
  highlightId?: string | null;
};

/** Sessions grouped by week, newest first. */
export function AttendanceDayList({ records, childName, highlightId }: AttendanceDayListProps) {
  const { t, i18n } = useTranslation(["family", "app"]);
  const [excusing, setExcusing] = useState<AttendanceResponse | null>(null);

  const sorted = [...records].sort((a, b) =>
    `${b.sessionDate} ${b.scheduledStart ?? ""}`.localeCompare(
      `${a.sessionDate} ${a.scheduledStart ?? ""}`,
    ),
  );
  const weeks = new Map<string, AttendanceResponse[]>();
  for (const record of sorted) {
    const week = mondayOf(record.sessionDate);
    weeks.set(week, [...(weeks.get(week) ?? []), record]);
  }

  return (
    <>
      <div className="flex flex-col gap-5">
        {[...weeks].map(([week, rows]) => (
          <div key={week} className="flex flex-col gap-1">
            <h3 className="font-sans text-sm font-semibold text-muted-foreground">
              {t("attendance.weekOf", {
                date: formatDate(week, i18n.language, { day: "numeric", month: "long" }),
              })}
            </h3>
            <ul className="divide-y divide-border">
              {rows.map((record) => (
                <li
                  key={record.id}
                  id={`session-${record.id}`}
                  className={cn(
                    "flex flex-col gap-2 py-3",
                    record.id === highlightId && "-mx-2 rounded-lg bg-accent/10 px-2",
                  )}
                >
                  <div className="flex items-start justify-between gap-3">
                    <div className="flex min-w-0 flex-col gap-0.5">
                      <span className="font-medium">
                        {formatDay(record.sessionDate, i18n.language)}
                      </span>
                      <span className="text-sm wrap-break-word text-muted-foreground">
                        <bdi>{record.circleName}</bdi>
                        {record.scheduledStart ? (
                          <>
                            {" · "}
                            <bdi>{formatTime(record.scheduledStart, i18n.language)}</bdi>
                          </>
                        ) : null}
                      </span>
                      {record.absenceReason &&
                      (record.status === "ABSENT" || record.status === "EXCUSED") ? (
                        <span className="text-sm text-muted-foreground">
                          {t("attendance.reason", {
                            reason: t(`app:attendance.absenceReasons.${record.absenceReason}`),
                          })}
                        </span>
                      ) : null}
                    </div>
                    <StatusLabel
                      status={record.status}
                      label={
                        record.status === "EXCUSED" && record.excuseSelfSubmitted
                          ? t("attendance.excuseWaiting")
                          : undefined
                      }
                    />
                  </div>
                  {record.status === "ABSENT" ? (
                    <Button
                      variant="outline"
                      size="sm"
                      className="self-start"
                      aria-label={t("attendance.excuseFor", {
                        date: formatDay(record.sessionDate, i18n.language),
                      })}
                      onClick={() => setExcusing(record)}
                    >
                      {t("excuse.title")}
                    </Button>
                  ) : null}
                </li>
              ))}
            </ul>
          </div>
        ))}
      </div>
      <ExcuseDialog record={excusing} childName={childName} onClose={() => setExcusing(null)} />
    </>
  );
}
