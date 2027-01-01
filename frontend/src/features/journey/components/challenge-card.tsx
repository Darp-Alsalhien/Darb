import { UsersIcon } from "lucide-react";
import { useTranslation } from "react-i18next";

import { SectionCard } from "@/components/shared/section-card.tsx";
import { Progress } from "@/components/ui/progress.tsx";

import type { LeaderboardChallenge } from "../types/index.ts";

export function ChallengeCard({
  challenge,
  className,
}: {
  challenge: LeaderboardChallenge;
  className?: string;
}) {
  const { t } = useTranslation("journey");
  const { targetPoints, currentPoints, completed } = challenge;
  const percent =
    targetPoints > 0 ? Math.min(100, (currentPoints / targetPoints) * 100) : 0;

  return (
    <SectionCard
      className={className}
      title={t("challenge.title")}
      description={t("challenge.description")}
      action={<UsersIcon aria-hidden="true" className="size-5 text-primary" />}
    >
      {targetPoints > 0 ? (
        <div className="flex flex-col gap-2">
          <p className="font-serif text-2xl font-semibold lining-nums">
            {t("challenge.progress", { current: currentPoints, target: targetPoints })}
          </p>
          <Progress
            value={percent}
            aria-label={t("challenge.title")}
            aria-valuetext={t("challenge.progress", {
              current: currentPoints,
              target: targetPoints,
            })}
            className="*:data-[slot=progress-track]:h-3"
          />
          <p className="text-sm text-muted-foreground">
            {completed ? t("challenge.done") : t("challenge.keepGoing")}
          </p>
        </div>
      ) : (
        <p className="text-sm text-muted-foreground">{t("challenge.empty")}</p>
      )}
    </SectionCard>
  );
}
