import { CheckCircle2Icon, TargetIcon } from "lucide-react";
import { useTranslation } from "react-i18next";

import { Badge } from "@/components/ui/badge.tsx";
import { Card } from "@/components/ui/card.tsx";
import { formatDate } from "@/lib/format/dates.ts";
import { surahName } from "@/lib/quran/surahs.ts";

import type { GoalResponse } from "../types/index.ts";

const isOpen = (goal: GoalResponse) =>
  !goal.status || goal.status === "IN_PROGRESS" || goal.status === "OVERDUE";

/** Read-only view for students and parents: open goals first, soonest due date on top. */
export function GoalCards({ goals }: { goals: GoalResponse[] }) {
  const { t, i18n } = useTranslation(["journey", "app"]);
  const byDue = [...goals].sort((a, b) =>
    (a.dueDate ?? "9999").localeCompare(b.dueDate ?? "9999"),
  );
  const groups = [
    { title: t("goals.open"), items: byDue.filter(isOpen) },
    { title: t("goals.finished"), items: byDue.filter((g) => !isOpen(g)) },
  ].filter((group) => group.items.length > 0);

  return (
    <div className="flex flex-col gap-6">
      {groups.map((group) => (
        <section key={group.title} className="flex flex-col gap-3">
          <h2 className="text-xl">{group.title}</h2>
          <ul className="grid gap-3 md:grid-cols-2">
            {group.items.map((goal) => {
              const done = goal.status === "COMPLETED";
              const Icon = done ? CheckCircle2Icon : TargetIcon;
              const targets = [
                goal.targetSurah &&
                  t("goals.surah", { surah: surahName(goal.targetSurah, i18n.language) }),
                goal.targetJuz && t("goals.juz", { number: goal.targetJuz }),
              ].filter(Boolean);
              const date = done && goal.completedDate ? goal.completedDate : goal.dueDate;
              return (
                <li key={goal.id} className="min-w-0">
                  <Card className="h-full flex-row items-start gap-3 p-4">
                    <span
                      aria-hidden="true"
                      className="flex size-10 shrink-0 items-center justify-center rounded-full bg-muted text-primary"
                    >
                      <Icon className="size-5" />
                    </span>
                    <div className="flex min-w-0 flex-1 flex-col items-start gap-1">
                      <h3 className="text-lg leading-snug wrap-break-word">
                        <bdi>{goal.title}</bdi>
                      </h3>
                      {targets.length > 0 ? (
                        <p className="text-sm">{targets.join(" · ")}</p>
                      ) : null}
                      {date ? (
                        <p className="text-sm text-muted-foreground">
                          {t(done && goal.completedDate ? "goals.completedOn" : "goals.due", {
                            date: formatDate(date, i18n.language),
                          })}
                        </p>
                      ) : null}
                      <Badge variant={done ? "default" : "secondary"}>
                        {t(`app:goals.statuses.${goal.status ?? "IN_PROGRESS"}`)}
                      </Badge>
                    </div>
                  </Card>
                </li>
              );
            })}
          </ul>
        </section>
      ))}
    </div>
  );
}
