import { PartyPopperIcon } from "lucide-react";
import { useEffect, useState, type ReactNode } from "react";
import { useTranslation } from "react-i18next";

import { LivingPath } from "@/components/living-path/index.ts";

import { useCelebration } from "../hooks/use-celebration.ts";
import type { Journey } from "../types/index.ts";
import { TreasureUnlocks } from "./treasure-unlocks.tsx";

/** The student's own path, with the one-time celebration. */
export function PathHero({
  journey,
  action,
}: {
  journey: Journey;
  action?: ReactNode;
}) {
  const { t } = useTranslation("journey");
  const { key, news } = useCelebration(journey);
  const pathGrew = !!(news?.juz || news?.level);
  // Treasures wait for the path's ceremony, at most 10 s.
  const [ceremonyOver, setCeremonyOver] = useState(false);
  if (!pathGrew && ceremonyOver) setCeremonyOver(false);
  useEffect(() => {
    if (!pathGrew) return;
    const timer = window.setTimeout(() => setCeremonyOver(true), 10_000);
    return () => window.clearTimeout(timer);
  }, [pathGrew]);
  const world = journey.pathWorld ?? "VALLEY";
  // The world changes at every fifth juz; only mention it when it is close.
  const toChange = 5 - (journey.memorizedJuz % 5);
  const changeIsNear = journey.memorizedJuz < journey.totalJuz && toChange <= 3;
  const values = { done: journey.memorizedJuz, total: journey.totalJuz };

  const message = !news
    ? ""
    : news.juz
      ? t("celebrate.juz", { done: news.juz })
      : news.level
        ? t("celebrate.level", { level: news.level })
        : t("celebrate.badge", {
            name: t(`badges.names.${news.badges[0]}`, { defaultValue: t("badges.unknown") }),
          });

  return (
    <div className="flex min-w-0 flex-col gap-3">
      <LivingPath
        completed={journey.memorizedJuz}
        label={t("path.label", values)}
        celebrate={pathGrew}
        onCelebrateEnd={() => setCeremonyOver(true)}
        world={world}
        streak={journey.currentStreak}
      />
      {/* Always mounted so screen readers pick the message up when it appears. */}
      <div role="status" aria-live="polite">
        {message ? (
          <p className="flex items-center gap-2 rounded-xl border border-accent bg-accent/15 px-4 py-3 font-semibold">
            <PartyPopperIcon aria-hidden="true" className="size-5 shrink-0" />
            {message}
          </p>
        ) : null}
      </div>
      {news && news.badges.length > 0 ? (
        <TreasureUnlocks
          key={key}
          badges={news.badges}
          hold={pathGrew && !ceremonyOver}
        />
      ) : null}
      <div className="flex flex-wrap items-center justify-between gap-x-4 gap-y-2">
        <p className="font-serif text-2xl font-semibold lining-nums">
          {t("path.juz", values)}
        </p>
        {action}
      </div>
      {changeIsNear ? (
        <p className="text-sm text-muted-foreground">
          {t(`worlds.milestone.${world}`, { count: toChange })}
        </p>
      ) : null}
    </div>
  );
}
