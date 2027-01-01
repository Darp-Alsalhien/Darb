import { formatDate } from "@/lib/format/dates.ts";

/** "Mon, 28 Dec" in the current language. */
export function formatDay(value: string, locale: string): string {
  return formatDate(value, locale, { weekday: "short", day: "numeric", month: "short" });
}

/** Adds days to a YYYY-MM-DD string. */
export function addDays(date: string, days: number): string {
  return new Date(Date.parse(`${date}T00:00:00Z`) + days * 86_400_000)
    .toISOString()
    .slice(0, 10);
}

export function mondayOf(date: string): string {
  return addDays(date, -((new Date(`${date}T00:00:00Z`).getUTCDay() + 6) % 7));
}
