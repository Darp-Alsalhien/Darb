import i18n from "i18next";
import { initReactI18next } from "react-i18next";

export const LOCALE_STORAGE_KEY = "darb-landing-locale";
export const DEFAULT_LOCALE = "en";
export const SUPPORTED_LOCALES = ["en", "ar", "de"] as const;
export type Locale = (typeof SUPPORTED_LOCALES)[number];

export const LOCALE_NATIVE_NAMES: Record<Locale, string> = {
  en: "English",
  ar: "العربية",
  de: "Deutsch",
};

export function isLocale(value: string | undefined | null): value is Locale {
  return (SUPPORTED_LOCALES as readonly string[]).includes(value ?? "");
}

export const isRtlLocale = (locale: string) => locale === "ar";

/** The locale of the current page. One page serves one language. */
export function currentLocale(): Locale {
  return isLocale(i18n.language) ? i18n.language : DEFAULT_LOCALE;
}

export function initI18n(locale: Locale, translation: object) {
  return i18n.use(initReactI18next).init({
    resources: { [locale]: { translation } },
    lng: locale,
    fallbackLng: false,
    interpolation: { escapeValue: false },
    returnNull: false,
    initAsync: false,
  });
}

/** Remember the choice and open that language's own page (or the same legal page in that language). */
export function openLocale(locale: Locale, page?: string) {
  try {
    localStorage.setItem(LOCALE_STORAGE_KEY, locale);
  } catch {
    // Storage can be blocked; the link still works.
  }
  const suffix = page ? `/${page}` : "";
  window.location.assign(`/${locale}${suffix}${window.location.hash}`);
}

export default i18n;
