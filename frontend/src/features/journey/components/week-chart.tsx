import { useTranslation } from "react-i18next";

import { formatDate } from "@/lib/format/dates.ts";
import { cn } from "@/lib/utils.ts";

import type { JourneyHistoryPoint } from "../types/index.ts";

/** Points per week, oldest first. Card content only: wrap it in a SectionCard. */
export function WeekChart({ history }: { history: JourneyHistoryPoint[] }) {
  const { t, i18n } = useTranslation("journey");
  const max = Math.max(...history.map((h) => h.points), 0);

  if (max === 0) {
    return <p className="text-sm text-muted-foreground">{t("chart.empty")}</p>;
  }

  const short = (date: string) =>
    formatDate(date, i18n.language, { day: "numeric", month: "numeric" });

  return (
    <figure className="m-0">
      <div aria-hidden="true" className="flex h-44 items-stretch gap-1.5 sm:gap-3">
        {history.map((week, index) => (
          <div key={week.weekStart} className="flex min-w-0 flex-1 flex-col items-center gap-1">
            <div className="flex w-full flex-1 flex-col items-center justify-end gap-1">
              <span className="text-xs font-medium tabular-nums">{week.points}</span>
              {/* At most 80% so the value above the tallest bar still fits. */}
              <div
                className={cn(
                  "w-full max-w-12 rounded-t-md",
                  index === history.length - 1 ? "bg-primary" : "bg-primary/45",
                )}
                style={{ height: `${Math.max((week.points / max) * 80, 2)}%` }}
              />
            </div>
            <span className="text-[0.6875rem] whitespace-nowrap text-muted-foreground tabular-nums">
              <bdi>{short(week.weekStart)}</bdi>
            </span>
          </div>
        ))}
      </div>
      <ul className="sr-only">
        {history.map((week) => (
          <li key={week.weekStart}>
            {t("chart.item", {
              date: formatDate(week.weekStart, i18n.language),
              count: week.points,
            })}
          </li>
        ))}
      </ul>
    </figure>
  );
}
