import type { ReactNode } from "react";
import { useTranslation } from "react-i18next";

import { ErrorState } from "@/components/shared/error-state.tsx";
import { SectionCard } from "@/components/shared/section-card.tsx";
import { Skeleton } from "@/components/ui/skeleton.tsx";
import { cn } from "@/lib/utils.ts";

import type { Leaderboard, LeaderboardEntry } from "../types/index.ts";

function Row({ entry }: { entry: LeaderboardEntry }) {
  const { t } = useTranslation("journey");

  return (
    <li
      className={cn(
        "flex items-center gap-3 rounded-lg border px-3 py-2",
        entry.isMe ? "border-primary bg-primary/10" : "border-border",
      )}
    >
      <span
        className={cn(
          "flex size-8 shrink-0 items-center justify-center rounded-full text-sm font-semibold tabular-nums",
          entry.rank === 1 ? "bg-accent text-accent-foreground" : "bg-muted",
        )}
      >
        <span className="sr-only">{t("ranking.rank", { rank: entry.rank })}</span>
        <span aria-hidden="true">{entry.rank}</span>
      </span>
      <span className="min-w-0 flex-1 font-medium wrap-break-word">
        <bdi>{entry.displayName || t("ranking.you")}</bdi>
        {entry.isMe && entry.displayName ? (
          <span className="ms-2 rounded-full bg-primary px-2 py-0.5 text-xs text-primary-foreground">
            {t("ranking.you")}
          </span>
        ) : null}
      </span>
      <span className="shrink-0 text-sm text-muted-foreground tabular-nums">
        {t("points.count", { count: entry.points })}
      </span>
    </li>
  );
}

/** Top three plus the student's own place; never how far down the list that is. */
export function RankingCard({
  leaderboard,
  isLoading,
  isError,
  onRetry,
  noCircle,
  action,
  className,
}: {
  leaderboard: Leaderboard | undefined;
  isLoading: boolean;
  isError: boolean;
  onRetry: () => void;
  noCircle?: boolean;
  action?: ReactNode;
  className?: string;
}) {
  const { t } = useTranslation("journey");
  const me = leaderboard?.me;
  const meInTop = leaderboard?.top.some((entry) => entry.isMe);

  return (
    <SectionCard
      className={className}
      title={t("ranking.title")}
      description={t("ranking.description")}
      action={action}
    >
      {noCircle ? (
        <p className="text-sm text-muted-foreground">{t("ranking.noCircle")}</p>
      ) : isError ? (
        <ErrorState onRetry={onRetry} />
      ) : isLoading || !leaderboard ? (
        <div className="flex flex-col gap-2">
          {[0, 1, 2].map((i) => (
            <Skeleton key={i} className="h-12 w-full" />
          ))}
        </div>
      ) : (
        <div className="flex flex-col gap-3">
          {leaderboard.top.length > 0 ? (
            <ol className="flex flex-col gap-2">
              {leaderboard.top.map((entry, index) => (
                <Row key={index} entry={entry} />
              ))}
            </ol>
          ) : null}
          {me && !meInTop ? (
            <ul className="border-t border-dashed border-border pt-3">
              <Row entry={{ ...me, displayName: "", isMe: true }} />
            </ul>
          ) : null}
          {!me ? (
            <p className="rounded-lg bg-muted px-3 py-3 text-sm">{t("ranking.unranked")}</p>
          ) : null}
        </div>
      )}
    </SectionCard>
  );
}
