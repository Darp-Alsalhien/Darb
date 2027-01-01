import { FlameIcon } from "lucide-react";
import { useTranslation } from "react-i18next";

import { StatCard } from "@/components/shared/stat-card.tsx";
import { cn } from "@/lib/utils.ts";

export function StreakCard({
  currentStreak,
  longestStreak,
  className,
}: {
  currentStreak: number;
  longestStreak: number;
  className?: string;
}) {
  const { t } = useTranslation("journey");

  return (
    <StatCard
      className={cn("[&>p]:[font-variant-numeric:lining-nums]", className)}
      title={t("streak.title")}
      value={t("streak.value", { count: currentStreak })}
      description={
        longestStreak > 0
          ? t("streak.longest", { count: longestStreak })
          : t("streak.none")
      }
      icon={FlameIcon}
      accent="gold"
    />
  );
}
