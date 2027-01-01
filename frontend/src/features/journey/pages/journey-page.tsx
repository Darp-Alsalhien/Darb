import { useState } from "react";
import { useTranslation } from "react-i18next";
import { Navigate, useParams } from "react-router-dom";

import { ErrorState } from "@/components/shared/error-state.tsx";
import { PageHeader } from "@/components/shared/page-header.tsx";
import { SectionCard } from "@/components/shared/section-card.tsx";
import {
  Select,
  SelectContent,
  SelectItem,
  SelectTrigger,
  SelectValue,
} from "@/components/ui/select.tsx";
import { Skeleton } from "@/components/ui/skeleton.tsx";
import { useAuth } from "@/features/auth/hooks/use-auth.ts";
import { useWorkspace } from "@/features/workspace/context/workspace-provider.tsx";
import { DEFAULT_LOCALE } from "@/i18n/index.ts";
import { normalizeApiRole } from "@/lib/navigation/app-nav.ts";

import { BadgeGrid } from "../components/badge-grid.tsx";
import { ChallengeCard } from "../components/challenge-card.tsx";
import { NextStepCard } from "../components/next-step-card.tsx";
import { PathHero } from "../components/path-hero.tsx";
import { PointsRules } from "../components/points-rules.tsx";
import { RankingCard } from "../components/ranking-card.tsx";
import { StatsRow } from "../components/stats-row.tsx";
import { WeekChart } from "../components/week-chart.tsx";
import { WorldChooser } from "../components/world-chooser.tsx";
import { useJourney, useLeaderboard } from "../hooks/use-journey.ts";
import type { Journey } from "../types/index.ts";

function CircleSection({ circles }: { circles: Journey["circles"] }) {
  const { t } = useTranslation("journey");
  const [selected, setSelected] = useState("");
  const circleId = circles.find((c) => c.id === selected)?.id ?? circles[0]?.id;
  const board = useLeaderboard(circleId);

  return (
    <div className="grid items-start gap-4 lg:grid-cols-2">
      <RankingCard
        leaderboard={board.data}
        isLoading={board.isPending}
        isError={board.isError}
        onRetry={() => void board.refetch()}
        noCircle={!circleId}
        action={
          circles.length > 1 ? (
            <Select value={circleId} onValueChange={setSelected}>
              <SelectTrigger aria-label={t("ranking.circle")} className="max-w-56">
                <SelectValue />
              </SelectTrigger>
              <SelectContent>
                {circles.map((circle) => (
                  <SelectItem key={circle.id} value={circle.id}>
                    {circle.name}
                  </SelectItem>
                ))}
              </SelectContent>
            </Select>
          ) : circles.length === 1 ? (
            <bdi className="text-sm text-muted-foreground">{circles[0].name}</bdi>
          ) : null
        }
      />
      {board.data ? (
        <ChallengeCard challenge={board.data.challenge} />
      ) : board.isError || !circleId ? (
        // The ranking card already reports the failure, with the retry.
        null
      ) : (
        <Skeleton className="h-40 w-full rounded-xl" />
      )}
    </div>
  );
}

export function JourneyPage() {
  const { t } = useTranslation(["journey", "app"]);
  const { user } = useAuth();
  const { profile, isLoading: profileLoading, needsOnboarding } = useWorkspace();
  const { locale = DEFAULT_LOCALE } = useParams<{ locale: string }>();
  const studentId = profile?.studentId ?? undefined;
  const journey = useJourney(studentId);

  if (user && normalizeApiRole(user.role) !== "STUDENT") {
    return <Navigate to={`/${locale}/forbidden`} replace />;
  }

  const header = (
    <PageHeader title={t("app:journey.title")} description={t("myPath.description")} />
  );

  if (!studentId && !profileLoading) {
    return (
      <div className="flex flex-col gap-6">
        {header}
        <NextStepCard needsMosque={needsOnboarding} />
      </div>
    );
  }

  const data = journey.data;

  return (
    <div className="flex min-w-0 flex-col gap-6">
      {header}
      {journey.isError ? (
        <ErrorState onRetry={() => void journey.refetch()} />
      ) : !data ? (
        <div className="flex flex-col gap-4">
          <Skeleton className="aspect-[4/5] w-full rounded-2xl sm:aspect-video" />
          <Skeleton className="h-32 w-full" />
          <Skeleton className="h-52 w-full" />
        </div>
      ) : (
        <>
          <PathHero journey={data} />
          <WorldChooser journey={data} />
          {data.circles.length === 0 ? (
            <NextStepCard journey={data} needsMosque={needsOnboarding} />
          ) : null}
          <StatsRow journey={data} />
          <SectionCard title={t("chart.title")} description={t("chart.description")}>
            <WeekChart history={data.history} />
          </SectionCard>
          <CircleSection circles={data.circles} />
          <SectionCard title={t("badges.all")}>
            <BadgeGrid badges={data.badges} />
          </SectionCard>
        </>
      )}
      <PointsRules />
    </div>
  );
}
