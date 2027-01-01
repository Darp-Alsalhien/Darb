import type { Locale } from "@/i18n/index.ts";

/** Gregorian calendar and Latin digits everywhere, matching the numbers the app interpolates. */
const INTL_LOCALES: Record<Locale, string> = {
  en: "en",
  ar: "ar-u-ca-gregory-nu-latn",
  de: "de",
};

type DateInput = Date | string | number;

function intlLocale(locale: string): string {
  return INTL_LOCALES[locale as Locale] ?? INTL_LOCALES.en;
}

/** Date-only and time-only strings are read as the user's local time, not UTC. */
function toDate(value: DateInput): Date {
  if (typeof value !== "string") return new Date(value);

  const day = /^(\d{4})-(\d{2})-(\d{2})$/.exec(value);
  if (day) return new Date(Number(day[1]), Number(day[2]) - 1, Number(day[3]));

  const time = /^(\d{2}):(\d{2})(?::\d{2}(?:\.\d+)?)?$/.exec(value);
  if (time) return new Date(1970, 0, 1, Number(time[1]), Number(time[2]));

  return new Date(value);
}

function format(
  value: DateInput,
  locale: string,
  options: Intl.DateTimeFormatOptions,
): string {
  const date = toDate(value);
  if (Number.isNaN(date.getTime())) return String(value);
  return new Intl.DateTimeFormat(intlLocale(locale), options).format(date);
}

export function formatDate(
  value: DateInput,
  locale: string,
  options: Intl.DateTimeFormatOptions = { dateStyle: "medium" },
): string {
  return format(value, locale, options);
}

/** Accepts a timestamp or a wall-clock string such as "17:30:00". */
export function formatTime(value: DateInput, locale: string): string {
  return format(value, locale, { timeStyle: "short" });
}

export function formatDateTime(value: DateInput, locale: string): string {
  return format(value, locale, { dateStyle: "medium", timeStyle: "short" });
}

const RELATIVE_STEPS: [Intl.RelativeTimeFormatUnit, number][] = [
  ["second", 60],
  ["minute", 60],
  ["hour", 24],
];

/** "5 minutes ago", "yesterday". Days and longer are counted in local calendar days. */
export function formatRelative(
  value: DateInput,
  locale: string,
  now: Date = new Date(),
): string {
  const date = toDate(value);
  if (Number.isNaN(date.getTime())) return String(value);
  const formatter = new Intl.RelativeTimeFormat(intlLocale(locale), {
    numeric: "auto",
  });

  const isDayOnly = typeof value === "string" && value.length === 10;
  let amount = (date.getTime() - now.getTime()) / 1000;
  if (!isDayOnly) {
    for (const [unit, size] of RELATIVE_STEPS) {
      if (Math.abs(amount) < size) {
        return formatter.format(Math.round(amount), unit);
      }
      amount /= size;
    }
  }

  const days = Math.round(
    (Date.UTC(date.getFullYear(), date.getMonth(), date.getDate()) -
      Date.UTC(now.getFullYear(), now.getMonth(), now.getDate())) /
      86_400_000,
  );
  if (Math.abs(days) < 30) return formatter.format(days, "day");
  if (Math.abs(days) < 365) {
    return formatter.format(Math.round(days / 30), "month");
  }
  return formatter.format(Math.round(days / 365), "year");
}

/** Today as YYYY-MM-DD on the user's own calendar (toISOString() gives the UTC day). */
export function todayLocalIso(now: Date = new Date()): string {
  const month = String(now.getMonth() + 1).padStart(2, "0");
  const day = String(now.getDate()).padStart(2, "0");
  return `${now.getFullYear()}-${month}-${day}`;
}
