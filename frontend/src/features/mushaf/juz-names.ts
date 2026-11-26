import type { AppLocale } from "./types/index.ts";

const EASTERN_DIGITS = ["٠", "١", "٢", "٣", "٤", "٥", "٦", "٧", "٨", "٩"] as const;

function toEasternDigits(n: number): string {
  return String(n).replace(/\d/g, (d) => EASTERN_DIGITS[Number(d)]!);
}

/** Map i18n language codes to AppLocale (`en` fallback). */
export function toAppLocale(language: string | undefined): AppLocale {
  const code = (language ?? "en").slice(0, 2).toLowerCase();
  if (code === "ar" || code === "de") {
    return code;
  }
  return "en";
}

/** Formal juz title: Juz N / الجزء N (Eastern digits) / Dschuz N. */
export function getFormalJuzLabel(juz: number, locale: AppLocale): string {
  if (locale === "ar") {
    return `الجزء ${toEasternDigits(juz)}`;
  }
  if (locale === "de") {
    return `Dschuz ${juz}`;
  }
  return `Juz ${juz}`;
}

/** @deprecated Prefer getFormalJuzLabel — formal labels only. */
export function getJuzName(juz: number, locale: AppLocale): string {
  return getFormalJuzLabel(juz, locale);
}
