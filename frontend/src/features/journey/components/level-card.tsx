import { SparklesIcon } from "lucide-react";
import { useTranslation } from "react-i18next";

import { Card } from "@/components/ui/card.tsx";
import { Progress } from "@/components/ui/progress.tsx";

import type { Journey } from "../types/index.ts";

export function LevelCard({ level }: { level: Journey["level"] }) {
  const { t } = useTranslation("journey");
  const text = t("level.progress", {
    current: level.pointsInLevel,
    next: level.pointsForNext,
    level: level.number + 1,
  });

  return (
    <Card className="min-w-0 gap-2 p-4 sm:p-5">
      <div className="flex items-start justify-between gap-3">
        <p className="text-sm font-medium text-muted-foreground">{t("level.title")}</p>
        <span
          aria-hidden="true"
          className="flex size-9 shrink-0 items-center justify-center rounded-lg bg-muted text-primary"
        >
          <SparklesIcon className="size-5" />
        </span>
      </div>
      <p className="font-serif text-3xl leading-tight font-semibold lining-nums">
        {t("level.value", { level: level.number })}
      </p>
      <Progress
        value={(level.pointsInLevel / level.pointsForNext) * 100}
        aria-label={t("level.title")}
        aria-valuetext={text}
        className="*:data-[slot=progress-track]:h-2"
      />
      <p className="text-xs text-muted-foreground">{text}</p>
    </Card>
  );
}
