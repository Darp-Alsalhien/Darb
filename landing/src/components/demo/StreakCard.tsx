import { useState } from "react";
import { useTranslation } from "react-i18next";

import { Button } from "@/components/ui/Button.tsx";
import { Card } from "@/components/ui/Card.tsx";
import { ExampleTag } from "@/components/ui/ExampleTag.tsx";
import { cn } from "@/lib/utils.ts";

type Mark = "present" | "late" | "excused" | "absent";

const MARKS: Mark[] = ["present", "late", "excused", "absent"];
const START: Mark[] = ["present", "present", "late", "excused", "present"];
/** The product's attendance points. */
const POINTS: Record<Mark, number> = { present: 10, late: 6, excused: 0, absent: 0 };
const DOT: Record<Mark, string> = {
  present: "bg-primary text-primary-foreground",
  late: "bg-accent text-accent-foreground",
  excused: "border border-dashed border-muted-foreground text-muted-foreground",
  absent: "border border-[#9b3d2e] text-[#9b3d2e]",
};
const SYMBOL: Record<Mark, string> = { present: "✓", late: "◔", excused: "–", absent: "✕" };

/** Present and late continue a streak, excused is neutral, absent resets it. */
function streakOf(marks: Mark[]): number {
  let streak = 0;
  for (const mark of marks) {
    if (mark === "absent") streak = 0;
    else if (mark !== "excused") streak += 1;
  }
  return streak;
}

export function StreakCard() {
  const { t } = useTranslation();
  const [marks, setMarks] = useState(START);
  const last = marks[marks.length - 1];

  return (
    <Card title={t("students.streak.title")} tag={<ExampleTag />}>
      <p className="text-sm text-muted-foreground">{t("students.streak.body")}</p>

      <p className="mt-4 flex items-baseline gap-2" aria-live="polite">
        <span className="font-serif text-6xl font-semibold text-primary tabular-nums">
          {streakOf(marks)}
        </span>
        <span className="text-sm font-medium text-foreground">{t("students.streak.unit")}</span>
      </p>

      <ol className="mt-3 flex flex-wrap gap-2" aria-label={t("students.streak.history")}>
        {marks.slice(-7).map((mark, i) => (
          <li
            key={`${marks.length}-${i}`}
            className={cn("flex size-9 items-center justify-center rounded-full text-sm font-bold", DOT[mark])}
          >
            <span aria-hidden>{SYMBOL[mark]}</span>
            <span className="sr-only">{t(`attendance.${mark}`)}</span>
          </li>
        ))}
      </ol>

      <p className="mt-3 min-h-5 text-sm text-muted-foreground" aria-live="polite">
        {t("students.streak.last", { mark: t(`attendance.${last}`), points: POINTS[last] })}
      </p>

      <fieldset className="mt-auto pt-4">
        <legend className="mb-2 text-sm font-semibold text-foreground">
          {t("students.streak.next")}
        </legend>
        <div className="grid grid-cols-2 gap-2">
          {MARKS.map((mark) => (
            <Button
              key={mark}
              variant="secondary"
              className="px-3"
              onClick={() => setMarks((list) => [...list, mark])}
            >
              <span aria-hidden>{SYMBOL[mark]}</span>
              {t(`attendance.${mark}`)}
            </Button>
          ))}
        </div>
        <Button variant="ghost" className="mt-1 w-full" onClick={() => setMarks(START)}>
          {t("reset")}
        </Button>
      </fieldset>
    </Card>
  );
}
