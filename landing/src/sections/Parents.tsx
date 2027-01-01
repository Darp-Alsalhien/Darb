import { HeartIcon, UserRoundIcon } from "lucide-react";
import { useState, type CSSProperties } from "react";
import { useTranslation } from "react-i18next";

import { Button } from "@/components/ui/Button.tsx";
import { Card } from "@/components/ui/Card.tsx";
import { ExampleTag } from "@/components/ui/ExampleTag.tsx";
import { Section } from "@/components/ui/Section.tsx";
import { useScrollProgress } from "@/hooks/useScrollProgress.ts";

/** Matches the ranking example: 28 + 26 + 10 = 64 points. */
const WEEK = [
  { day: "monday", attendance: "present", grade: "veryGood", points: 28 },
  { day: "wednesday", attendance: "late", grade: "excellent", points: 26 },
  { day: "thursday", attendance: "present", grade: null, points: 10 },
] as const;

const CARDS = ["mashallah", "proud", "keepGoing", "wellDone", "dua"] as const;
const DAILY_LIMIT = 5;

export function Parents() {
  const { t } = useTranslation();
  const week = useScrollProgress();
  const journey = useScrollProgress();
  const [sent, setSent] = useState<(typeof CARDS)[number][]>([]);
  const full = sent.length >= DAILY_LIMIT;
  const latest = sent[sent.length - 1];

  return (
    <Section
      id="parents"
      tone="muted"
      eyebrow={t("parents.eyebrow")}
      title={t("parents.title")}
      subtitle={t("parents.subtitle")}
    >
      {/* A kind word travels from parent to child as the page scrolls. */}
      <div ref={journey} className="mx-auto mb-10 max-w-3xl" aria-hidden>
        <div className="kind-word-track">
          <svg viewBox="0 0 600 120" preserveAspectRatio="none" className="absolute inset-0 h-full w-full rtl:-scale-x-100">
            <path d="M40 92C180 -6 420 -6 560 92" fill="none" stroke="#b8952b" strokeWidth="2.5" strokeDasharray="3 9" strokeLinecap="round" />
          </svg>
          <span className="kind-word-card">
            <HeartIcon className="size-4 shrink-0 fill-current" />
            {t("parents.send.cards.mashallah")}
          </span>
        </div>
        <div className="flex justify-between text-sm font-semibold text-foreground">
          {[t("parents.parent"), t("names.sara")].map((who, i) => (
            <span key={who} className="flex w-20 flex-col items-center gap-1.5">
              <span className="relative flex size-14 items-center justify-center rounded-full border-2 border-primary bg-card text-primary">
                {/* The child lights up when the card arrives. */}
                {i === 1 && <span className="arrived absolute -inset-1 rounded-full" />}
                <UserRoundIcon className={i === 1 ? "size-6" : "size-8"} />
              </span>
              {who}
            </span>
          ))}
        </div>
      </div>
      <div className="mx-auto grid max-w-md gap-5 lg:max-w-none lg:grid-cols-2">
        <Card title={t("parents.week.title", { name: t("names.sara") })} tag={<ExampleTag />}>
          <ul ref={week} className="divide-y divide-border">
            {WEEK.map((row, index) => (
              <li key={row.day} className="relative flex items-center gap-3 py-3" style={{ "--i": index * 2 } as CSSProperties}>
                <span aria-hidden className="week-bar" style={{ width: `${(row.points / 30) * 100}%` }} />
                <div className="min-w-0 flex-1">
                  <p className="text-sm font-semibold text-foreground">{t(`parents.week.days.${row.day}`)}</p>
                  <p className="text-sm text-muted-foreground">
                    {t(`attendance.${row.attendance}`)}
                    {" · "}
                    {row.grade
                      ? t("parents.week.recitation", { grade: t(`parents.week.grades.${row.grade}`) })
                      : t("parents.week.noRecitation")}
                  </p>
                </div>
                <span className="shrink-0 text-sm font-semibold text-primary tabular-nums">
                  {t("points", { points: row.points })}
                </span>
              </li>
            ))}
          </ul>
          <p className="mt-auto flex items-baseline justify-between gap-3 rounded-2xl bg-secondary/70 px-4 py-3 text-sm font-semibold text-foreground">
            {t("parents.week.total")}
            <span className="text-lg text-primary tabular-nums">{t("points", { points: 64 })}</span>
          </p>
        </Card>

        <Card title={t("parents.send.title")} tag={<ExampleTag />}>
          <p id="send-hint" className="text-sm text-muted-foreground">
            {t("parents.send.body")}
          </p>
          <div className="mt-4 flex flex-wrap gap-2" role="group" aria-describedby="send-hint">
            {CARDS.map((code) => (
              <Button
                key={code}
                variant="secondary"
                className="aria-disabled:opacity-60"
                aria-disabled={full}
                onClick={() => {
                  if (!full) setSent((list) => [...list, code]);
                }}
              >
                {t(`parents.send.cards.${code}`)}
              </Button>
            ))}
          </div>

          <div className="mt-auto pt-5">
            <p className="mb-2 text-sm font-semibold text-foreground">
              {t("parents.send.inbox", { name: t("names.sara") })}
            </p>
            <div role="status" className="min-h-36">
              {latest ? (
                <div
                  key={sent.length}
                  className="card-arrive on-dark mesh-primary rounded-2xl p-5 text-center text-primary-foreground"
                >
                  <p className="font-serif text-3xl font-semibold text-[#ffd666]">
                    {t(`parents.send.cards.${latest}`)}
                  </p>
                  <p className="mt-2 text-sm">{t("parents.send.from")}</p>
                  <p className="mt-2 text-xs font-semibold">
                    <span aria-hidden>✓ </span>
                    {t("parents.send.delivered", { count: sent.length, limit: DAILY_LIMIT })}
                  </p>
                </div>
              ) : (
                <p className="flex min-h-36 items-center justify-center rounded-2xl border border-dashed border-border p-5 text-center text-sm text-muted-foreground">
                  {t("parents.send.empty")}
                </p>
              )}
            </div>
            {full && (
              <div className="mt-2 flex flex-wrap items-center justify-between gap-2">
                <p className="text-sm text-muted-foreground">{t("parents.send.limit")}</p>
                <Button variant="ghost" onClick={() => setSent([])}>
                  {t("reset")}
                </Button>
              </div>
            )}
          </div>
        </Card>
      </div>
    </Section>
  );
}
