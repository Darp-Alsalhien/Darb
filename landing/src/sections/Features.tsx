import { CheckIcon } from "lucide-react";
import { useState, type CSSProperties } from "react";
import { useTranslation } from "react-i18next";

import { Button } from "@/components/ui/Button.tsx";
import { Card } from "@/components/ui/Card.tsx";
import { ExampleTag } from "@/components/ui/ExampleTag.tsx";
import { Section } from "@/components/ui/Section.tsx";
import { useScrollProgress } from "@/hooks/useScrollProgress.ts";

const PUPILS = ["sara", "maryam", "yusuf", "hamza", "omar", "aisha"] as const;
/** The app's five grades. */
const GRADES = ["EXCELLENT", "VERY_GOOD", "GOOD", "ACCEPTABLE", "POOR"] as const;
const ITEMS = ["one", "two", "three", "four"] as const;
const CIRCLES = [50, 150, 250];

const step = (index: number) => ({ "--i": index }) as CSSProperties;

function List({ role }: { role: "teacher" | "admin" }) {
  const { t } = useTranslation();
  return (
    <ul className="mt-6 space-y-2">
      {ITEMS.map((item) => (
        <li key={item} className="flex gap-3 text-sm leading-relaxed text-muted-foreground">
          <CheckIcon className="mt-1 size-4 shrink-0 text-primary" aria-hidden />
          {t(`features.${role}.items.${item}`)}
        </li>
      ))}
    </ul>
  );
}

/** Attendance fills name by name with the scroll; then one tap grades. */
function Teacher() {
  const { t } = useTranslation();
  const [grade, setGrade] = useState<(typeof GRADES)[number] | null>(null);
  const scroll = useScrollProgress();

  return (
    <Card title={t("features.teacher.title")} tag={<ExampleTag />}>
      <p className="text-sm font-semibold text-foreground">{t("features.attendance")}</p>
      <ul ref={scroll} className="mt-2 grid grid-cols-3 gap-2 sm:grid-cols-6">
        {PUPILS.map((pupil, index) => (
          <li key={pupil} className="flex flex-col items-center gap-1 text-center" style={step(index)}>
            <span className="relative flex size-11 items-center justify-center rounded-full border border-dashed border-muted-foreground">
              <span className="fill-step absolute inset-0 flex items-center justify-center rounded-full bg-primary text-primary-foreground">
                <CheckIcon className="size-5" aria-hidden />
              </span>
            </span>
            <span className="text-xs text-muted-foreground">{t(`names.${pupil}`)}</span>
            <span className="sr-only">{t("attendance.present")}</span>
          </li>
        ))}
      </ul>

      <p className="mt-5 text-sm font-semibold text-foreground" id="grade-label">
        {t("features.grade", { name: t("names.sara") })}
      </p>
      <div role="group" aria-labelledby="grade-label" className="mt-2 grid grid-cols-3 gap-1.5 sm:grid-cols-5">
        {GRADES.map((value) => (
          <Button
            key={value}
            variant={grade === value ? "primary" : "secondary"}
            className="px-1 text-xs leading-tight"
            aria-pressed={grade === value}
            onClick={() => setGrade(value)}
          >
            {t(`grades.${value}`)}
          </Button>
        ))}
      </div>
      <p role="status" className="mt-3 min-h-10 text-sm font-semibold text-primary">
        {grade ? t("features.graded", { name: t("names.sara"), grade: t(`grades.${grade}`) }) : t("features.oneTap")}
      </p>
      <List role="teacher" />
    </Card>
  );
}

/** Lines grow from the mosque to its circles. */
function Admin() {
  const { t } = useTranslation();
  const scroll = useScrollProgress();

  return (
    <Card title={t("features.admin.title")}>
      <div ref={scroll}>
        <svg viewBox="0 0 300 190" className="mx-auto block w-full max-w-sm" aria-hidden>
          {CIRCLES.map((x) => (
            <path
              key={x}
              d={`M150 70C150 115 ${x} 100 ${x} 140`}
              pathLength="1"
              className="draw-line"
              fill="none"
              stroke="#b8952b"
              strokeWidth="3"
              strokeLinecap="round"
            />
          ))}
          <g fill="#0c4a4e">
            <path d="M115 70V45H185V70Z" />
            <path d="M126 45C118 24 140 18 150 6C160 18 182 24 174 45Z" />
            <path d="M192 70V20L197 10L202 20V70Z" />
          </g>
          <path d="M143 70V60Q143 53 150 50Q157 53 157 60V70Z" fill="#ffd666" />
          {CIRCLES.map((x, i) => (
            <g key={x} style={step(i * 2 + 1)} className="fill-step">
              <circle cx={x} cy="160" r="22" fill="#ede6d6" stroke="#0c4a4e" strokeWidth="2" />
              {[-9, 0, 9].map((dx) => (
                <circle key={dx} cx={x + dx} cy={160 + (dx ? 3 : -6)} r="4" fill="#0c4a4e" />
              ))}
            </g>
          ))}
        </svg>
      </div>
      <p className="mt-3 text-center text-sm font-semibold text-foreground">{t("features.circles")}</p>
      <List role="admin" />
    </Card>
  );
}

export function Features() {
  const { t } = useTranslation();

  return (
    <Section id="features" eyebrow={t("features.eyebrow")} title={t("features.title")} subtitle={t("features.subtitle")}>
      <div className="mx-auto grid max-w-xl gap-5 lg:max-w-none lg:grid-cols-2">
        <Teacher />
        <Admin />
      </div>
    </Section>
  );
}
