import { CalendarDaysIcon } from "lucide-react";
import { useTranslation } from "react-i18next";

import { StatCard } from "@/components/shared/stat-card.tsx";

import type { Journey } from "../types/index.ts";
import { LevelCard } from "./level-card.tsx";
import { StreakCard } from "./streak-card.tsx";

export function StatsRow({ journey }: { journey: Journey }) {
  const { t } = useTranslation("journey");
  const { week } = journey;

  return (
    <div className="grid gap-4 md:grid-cols-3">
      <StreakCard
        currentStreak={journey.currentStreak}
        longestStreak={journey.longestStreak}
      />
      <LevelCard level={journey.level} />
      <StatCard
        className="[&>p]:[font-variant-numeric:lining-nums]"
        title={t("week.title")}
        value={t("points.count", { count: week.points })}
        description={t("week.details", {
          attended: week.sessionsAttended,
          scheduled: week.sessionsScheduled,
          recitations: week.recitations,
        })}
        icon={CalendarDaysIcon}
      />
    </div>
  );
}
