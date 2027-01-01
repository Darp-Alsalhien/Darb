import { FlameIcon } from "lucide-react";
import { useId } from "react";
import { useTranslation } from "react-i18next";
import { Link, useParams } from "react-router-dom";

import { LivingPath } from "@/components/living-path/index.ts";
import { ErrorState } from "@/components/shared/error-state.tsx";
import { Button } from "@/components/ui/button.tsx";
import { Card } from "@/components/ui/card.tsx";
import { Skeleton } from "@/components/ui/skeleton.tsx";
import { useJourney, type Journey } from "@/features/journey";
import type { StudentResponse } from "@/features/students/types/index.ts";
import { DEFAULT_LOCALE } from "@/i18n/index.ts";

import { formatDay } from "../lib/dates.ts";
import { EncourageButton } from "./encourage-button.tsx";

function Figure({ label, value }: { label: string; value: string | number }) {
  return (
    <div className="flex min-w-0 flex-col-reverse justify-end gap-0.5 rounded-lg bg-muted/60 px-3 py-2">
      <dt className="text-xs wrap-break-word text-muted-foreground">{label}</dt>
      <dd className="font-serif text-2xl leading-tight font-semibold lining-nums">{value}</dd>
    </div>
  );
}

function WeekSummary({ journey, name }: { journey: Journey; name: string }) {
  const { t, i18n } = useTranslation("family");
  const { week, nextGoal, memorizedJuz, totalJuz, currentStreak } = journey;

  return (
    <>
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
      <div className="flex flex-col gap-2">
        <h3 className="font-sans text-sm font-semibold text-muted-foreground">{t("card.thisWeek")}</h3>
        <dl className="grid grid-cols-3 gap-2">
          <Figure
            label={t("card.sessions")}
            value={
              week.sessionsScheduled > 0
                ? t("card.sessionsValue", {
                    attended: week.sessionsAttended,
                    scheduled: week.sessionsScheduled,
                  })
                : "—"
            }
          />
          <Figure label={t("card.recitations")} value={week.recitations} />
          <Figure label={t("card.points")} value={week.points} />
        </dl>
      </div>
      <p className="flex items-center gap-2 text-sm">
        <FlameIcon aria-hidden="true" className="size-4 shrink-0 text-primary" />
        <span>
          {t("card.streak")}: <strong>{t("card.streakValue", { count: currentStreak })}</strong>
        </span>
      </p>
      <div className="flex flex-col gap-1 border-t border-border pt-3 text-sm">
        <h3 className="font-sans text-sm font-semibold text-muted-foreground">
          {t("card.nextGoal")}
        </h3>
        {nextGoal ? (
          <>
            <p className="wrap-break-word">
              <bdi>{nextGoal.title}</bdi>
            </p>
            {nextGoal.dueDate ? (
              <p className="text-muted-foreground">
                {t("card.due", { date: formatDay(nextGoal.dueDate, i18n.language) })}
              </p>
            ) : null}
          </>
        ) : (
          <p className="text-muted-foreground">{t("card.noGoal")}</p>
        )}
      </div>
    </>
  );
}

export function ChildCard({ child }: { child: StudentResponse }) {
  const { t } = useTranslation("family");
  const { locale = DEFAULT_LOCALE } = useParams<{ locale: string }>();
  const journey = useJourney(child.id);
  const titleId = useId();
  const name = child.fullName ?? "";

  return (
    <Card role="article" aria-labelledby={titleId} className="min-w-0 gap-4 p-4 sm:p-5">
      <div className="flex min-w-0 flex-col gap-1">
        <h2 id={titleId} className="text-2xl leading-snug wrap-break-word">
          <bdi>{name}</bdi>
        </h2>
        <p className="text-sm wrap-break-word text-muted-foreground">
          <bdi>{child.mosqueName}</bdi>
        </p>
      </div>
      {journey.data ? (
        <WeekSummary journey={journey.data} name={name} />
      ) : journey.isError ? (
        <ErrorState
          description={t("card.loadError", { name })}
          onRetry={() => void journey.refetch()}
        />
      ) : (
        <div className="flex flex-col gap-3">
          <Skeleton className="aspect-[3/1] w-full" />
          <Skeleton className="h-16 w-full" />
          <Skeleton className="h-10 w-2/3" />
        </div>
      )}
      <div className="mt-auto grid grid-cols-2 gap-2">
        <Button variant="outline" asChild>
          <Link to={`/${locale}/family/${child.id}`} aria-label={t("card.detailsName", { name })}>
            {t("card.details")}
          </Link>
        </Button>
        <EncourageButton studentId={child.id} childName={name} />
      </div>
    </Card>
  );
}
