import {
  AwardIcon,
  BookOpenIcon,
  TargetIcon,
  UserCheckIcon,
} from "lucide-react";
import { useTranslation } from "react-i18next";
import { Link, useParams } from "react-router-dom";

import { AddressText } from "@/components/address-text.tsx";
import { ErrorState } from "@/components/shared/error-state.tsx";
import { PageHeader } from "@/components/shared/page-header.tsx";
import { SectionCard } from "@/components/shared/section-card.tsx";
import { Button } from "@/components/ui/button.tsx";
import { Skeleton } from "@/components/ui/skeleton.tsx";
import { useAuth } from "@/features/auth/hooks/use-auth.ts";
import { useCircle } from "@/features/circles/hooks/use-circles.ts";
import {
  BadgeGrid,
  earnedInOrder,
  EncouragementCard,
  nextBadge,
  NextStepCard,
  PathHero,
  RankingCard,
  StatsRow,
  useJourney,
  useLeaderboard,
  type Journey,
} from "@/features/journey/index.ts";
import { useMosque } from "@/features/mosques/hooks/use-mosques.ts";
import { useWorkspace } from "@/features/workspace/context/workspace-provider.tsx";
import { DEFAULT_LOCALE } from "@/i18n/index.ts";

/** The three badges earned most recently on this device, newest first, and the next one. */
function highlightBadges(journey: Journey) {
  const recent = earnedInOrder(journey).slice(-3).reverse();
  const next = nextBadge(journey.badges);
  return [
    ...recent.flatMap((code) => journey.badges.filter((b) => b.code === code)),
    ...(next ? [next] : []),
  ];
}

function MosqueAndTeacher({ circleId }: { circleId?: string }) {
  const { t } = useTranslation("journey");
  const { profile } = useWorkspace();
  const mosqueId = profile?.mosqueId ?? "";
  const mosque = useMosque(mosqueId, { enabled: !!mosqueId });
  const circle = useCircle(circleId ?? "", { enabled: !!circleId });

  return (
    <SectionCard title={t("mosque.title")}>
      {!mosqueId ? (
        <p className="text-sm text-muted-foreground">{t("mosque.none")}</p>
      ) : mosque.isError || circle.isError ? (
        <ErrorState
          onRetry={() => {
            void mosque.refetch();
            if (circleId) void circle.refetch();
          }}
        />
      ) : mosque.isPending || (circleId && circle.isPending) ? (
        <Skeleton className="h-16 w-full" />
      ) : (
        <dl className="grid gap-3 text-sm sm:grid-cols-2">
          <div>
            <dt className="text-muted-foreground">{t("mosque.mosque")}</dt>
            <dd className="font-medium">
              <bdi>{profile?.mosqueName ?? mosque.data.name}</bdi>
              <span className="block font-normal text-muted-foreground">
                <AddressText mosque={mosque.data} />
              </span>
            </dd>
          </div>
          {circle.data?.teacherName ? (
            <div>
              <dt className="text-muted-foreground">{t("mosque.teacher")}</dt>
              <dd className="font-medium">
                <bdi>{circle.data.teacherName}</bdi>
              </dd>
            </div>
          ) : null}
        </dl>
      )}
    </SectionCard>
  );
}

export function StudentDashboard() {
  const { t } = useTranslation("journey");
  const { locale = DEFAULT_LOCALE } = useParams<{ locale: string }>();
  const { user } = useAuth();
  const { profile, isLoading: profileLoading, needsOnboarding } = useWorkspace();
  const studentId = profile?.studentId ?? undefined;
  const journey = useJourney(studentId);
  const data = journey.data;
  const circle = data?.circles[0];
  const board = useLeaderboard(circle?.id);

  const links = studentId
    ? [
        { to: `goals/student/${studentId}`, icon: TargetIcon, label: t("links.goals") },
        { to: `memorization/student/${studentId}`, icon: BookOpenIcon, label: t("links.recitations") },
        { to: "attendance", icon: UserCheckIcon, label: t("links.attendance") },
        { to: "achievements", icon: AwardIcon, label: t("links.achievements") },
      ]
    : [];

  return (
    <div className="flex min-w-0 flex-col gap-6">
      <PageHeader
        title={t("dashboard.greeting", {
          name: user?.fullName.trim().split(/\s+/)[0] ?? "",
        })}
        description={t("dashboard.subtitle")}
      />

      {!studentId && !profileLoading ? (
        <NextStepCard needsMosque={needsOnboarding} />
      ) : journey.isError ? (
        <ErrorState onRetry={() => void journey.refetch()} />
      ) : !data ? (
        <div className="flex flex-col gap-4">
          <Skeleton className="aspect-[4/5] w-full rounded-2xl sm:aspect-video" />
          <Skeleton className="h-28 w-full" />
          <Skeleton className="h-32 w-full" />
        </div>
      ) : (
        <>
          <PathHero
            journey={data}
            action={
              <Button asChild variant="outline">
                <Link to={`/${locale}/journey`}>{t("path.open")}</Link>
              </Button>
            }
          />
          <NextStepCard journey={data} needsMosque={needsOnboarding} />
          <StatsRow journey={data} />
        </>
      )}

      {studentId ? (
        <div className="grid items-start gap-4 lg:grid-cols-2">
          {/* Without the journey there is no circle to rank; its error is shown above. */}
          {!journey.isError ? (
            <RankingCard
              leaderboard={board.data}
              isLoading={!data || board.isPending}
              isError={board.isError}
              onRetry={() => void board.refetch()}
              noCircle={!!data && !circle}
              action={
                circle ? (
                  <bdi className="text-sm text-muted-foreground">{circle.name}</bdi>
                ) : null
              }
            />
          ) : null}
          <EncouragementCard studentId={studentId} />
        </div>
      ) : null}

      {data ? (
        <SectionCard
          title={t("badges.recent")}
          description={
            data.badges.some((b) => b.earned) ? undefined : t("badges.first")
          }
          action={
            <Button asChild variant="link">
              <Link to={`/${locale}/journey`}>{t("badges.all")}</Link>
            </Button>
          }
        >
          <BadgeGrid badges={highlightBadges(data)} grouped={false} />
        </SectionCard>
      ) : null}

      <MosqueAndTeacher circleId={circle?.id} />

      {links.length > 0 ? (
        <nav aria-label={t("links.title")} className="grid grid-cols-2 gap-3 md:grid-cols-4">
          {links.map((link) => (
            <Button key={link.to} asChild variant="outline" size="lg">
              <Link to={`/${locale}/${link.to}`}>
                <link.icon aria-hidden="true" className="size-5 text-primary" />
                {link.label}
              </Link>
            </Button>
          ))}
        </nav>
      ) : null}
    </div>
  );
}
