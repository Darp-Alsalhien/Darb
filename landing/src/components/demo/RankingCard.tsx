import { useState } from "react";
import { useTranslation } from "react-i18next";

import { Button } from "@/components/ui/Button.tsx";
import { Card } from "@/components/ui/Card.tsx";
import { ExampleTag } from "@/components/ui/ExampleTag.tsx";
import { cn } from "@/lib/utils.ts";

const OTHERS = [
  { id: "maryam", points: 96 },
  { id: "yusuf", points: 88 },
  { id: "hamza", points: 76 },
  { id: "omar", points: 72 },
  { id: "aisha", points: 68 },
] as const;

/** Example week: attendance plus the best recitation of each day. */
const OWN_POINTS = 64;
const RECITATION_POINTS = 20;
/** Example circle: 12 active students x 40 points. */
const TARGET = 480;
const CIRCLE_POINTS = 312;

export function RankingCard() {
  const { t } = useTranslation();
  const [recorded, setRecorded] = useState(false);
  const own = OWN_POINTS + (recorded ? RECITATION_POINTS : 0);
  const circle = CIRCLE_POINTS + (recorded ? RECITATION_POINTS : 0);

  const ranked = [...OTHERS, { id: "sara" as const, points: own }]
    .sort((a, b) => b.points - a.points)
    .map((row, _, all) => ({ ...row, rank: all.filter((o) => o.points > row.points).length + 1 }));
  const rows = ranked.filter((row) => row.rank <= 3 || row.id === "sara");

  return (
    <Card title={t("students.ranking.title")} tag={<ExampleTag />}>
      <p className="text-sm text-muted-foreground">{t("students.ranking.body")}</p>

      <ol className="mt-4 space-y-2" aria-live="polite">
        {rows.map((row) => (
          <li
            key={row.id}
            value={row.rank}
            className={cn(
              "flex items-center gap-3 rounded-2xl border px-3 py-2",
              row.id === "sara" ? "border-primary bg-secondary" : "border-border",
              row.rank > 3 && "mt-5",
            )}
          >
            <span className="flex size-8 shrink-0 items-center justify-center rounded-full bg-primary text-sm font-bold text-primary-foreground tabular-nums">
              {row.rank}
            </span>
            <span className="min-w-0 flex-1 text-sm font-semibold text-foreground">
              {t(`names.${row.id}`)}
              {row.id === "sara" && (
                <span className="ms-2 text-xs font-medium text-muted-foreground">
                  {t("students.ranking.you")}
                </span>
              )}
            </span>
            <span className="text-sm text-muted-foreground tabular-nums">
              {t("points", { points: row.points })}
            </span>
          </li>
        ))}
      </ol>

      <div className="mt-5">
        <p className="flex flex-wrap items-baseline justify-between gap-x-3 text-sm font-semibold text-foreground">
          {t("students.ranking.challenge")}
          <bdi dir="ltr" className="text-primary tabular-nums">
            {circle} / {TARGET}
          </bdi>
        </p>
        <div
          role="progressbar"
          aria-label={t("students.ranking.challenge")}
          aria-valuemin={0}
          aria-valuemax={TARGET}
          aria-valuenow={circle}
          className="mt-2 h-3 overflow-hidden rounded-full bg-secondary"
        >
          <div
            className="h-full rounded-full bg-accent transition-[width] duration-500"
            style={{ width: `${(circle / TARGET) * 100}%` }}
          />
        </div>
      </div>

      <div className="mt-auto pt-4">
        <Button
          className="w-full aria-disabled:opacity-70"
          aria-disabled={recorded}
          onClick={() => setRecorded(true)}
        >
          {recorded
            ? t("students.ranking.recorded")
            : t("students.ranking.record", { points: RECITATION_POINTS })}
        </Button>
        {recorded ? (
          <Button variant="ghost" className="mt-1 w-full" onClick={() => setRecorded(false)}>
            {t("reset")}
          </Button>
        ) : (
          <p className="mt-2 text-center text-xs text-muted-foreground">
            {t("students.ranking.fair")}
          </p>
        )}
      </div>
    </Card>
  );
}
