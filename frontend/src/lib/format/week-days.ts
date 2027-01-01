const DAYS = ["MONDAY", "TUESDAY", "WEDNESDAY", "THURSDAY", "FRIDAY", "SATURDAY", "SUNDAY"] as const;
export type WeekDay = (typeof DAYS)[number];
export const WEEK_DAYS: readonly WeekDay[] = DAYS;

/** Reads "MONDAY,TUESDAY" as well as "Mon, Tue". Unknown parts are ignored. */
export function parseDays(value: string | null | undefined): WeekDay[] {
  const prefixes = (value ?? "").split(/[,;/\s]+/).map((part) => part.slice(0, 3).toUpperCase());
  return DAYS.filter((day) => prefixes.includes(day.slice(0, 3)));
}

export function todayWeekDay(now: Date = new Date()): WeekDay {
  return DAYS[(now.getDay() + 6) % 7]!;
}

export function weekDayName(day: WeekDay, locale: string, width: "short" | "long" = "short"): string {
  // 2024-01-01 was a Monday.
  const date = new Date(2024, 0, 1 + DAYS.indexOf(day));
  return new Intl.DateTimeFormat(locale, { weekday: width }).format(date);
}

/** Localised day names, or the stored text when it names no day we know. */
export function formatDays(value: string | null | undefined, locale: string): string {
  const days = parseDays(value);
  if (days.length === 0) return value || "—";
  return days.map((day) => weekDayName(day, locale)).join(locale.startsWith("ar") ? "، " : ", ");
}
