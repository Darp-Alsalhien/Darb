import { useTranslation } from "react-i18next";

import { Button } from "@/components/ui/button";
import { parseDays, WEEK_DAYS, weekDayName, type WeekDay } from "@/lib/format/week-days.ts";

/** Stores "MONDAY,TUESDAY", the form the API data already uses. */
export function DayPicker({ value, onChange }: { value: string | undefined; onChange: (value: string) => void }) {
  const { i18n } = useTranslation();
  const selected = parseDays(value);

  function toggle(day: WeekDay) {
    const next = WEEK_DAYS.filter((d) => (d === day ? !selected.includes(d) : selected.includes(d)));
    onChange(next.join(","));
  }

  return (
    <div role="group" aria-labelledby="days-label" className="flex flex-wrap gap-2">
      {WEEK_DAYS.map((day) => (
        <Button
          key={day}
          type="button"
          size="sm"
          className="min-h-11 min-w-14"
          variant={selected.includes(day) ? "default" : "outline"}
          aria-pressed={selected.includes(day)}
          onClick={() => toggle(day)}
        >
          {weekDayName(day, i18n.language)}
        </Button>
      ))}
    </div>
  );
}
