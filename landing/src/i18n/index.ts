import i18n from "i18next";
import { initReactI18next } from "react-i18next";

import ar from "./locales/ar.json";
import de from "./locales/de.json";
import en from "./locales/en.json";

export const LOCALE_STORAGE_KEY = "darb-landing-locale";
export const DEFAULT_LOCALE = "en";
export const SUPPORTED_LOCALES = ["en", "ar", "de"] as const;
export type Locale = (typeof SUPPORTED_LOCALES)[number];

export const RTL_LOCALES: ReadonlySet<Locale> = new Set(["ar"]);

export function isLocale(value: string | undefined | null): value is Locale {
  return (
    value !== undefined &&
    value !== null &&
    (SUPPORTED_LOCALES as readonly string[]).includes(value)
  );
}

export function normalizeLocale(value: string | null | undefined): Locale {
  return isLocale(value) ? value : DEFAULT_LOCALE;
}

export function isRtlLocale(locale?: string): boolean {
  return RTL_LOCALES.has(normalizeLocale(locale ?? i18n.language));
}

export function readStoredLocale(): string | null {
  if (typeof window === "undefined") {
    return null;
  }
  return localStorage.getItem(LOCALE_STORAGE_KEY);
}

export function applyDocumentLocale(locale: Locale): void {
  document.documentElement.lang = locale;
  document.documentElement.dir = isRtlLocale(locale) ? "rtl" : "ltr";
}

export function persistLocale(locale: Locale): void {
  if (typeof window !== "undefined") {
    localStorage.setItem(LOCALE_STORAGE_KEY, locale);
  }
  void i18n.changeLanguage(locale);
  applyDocumentLocale(locale);
}

const resources = {
  en: { translation: en },
  ar: { translation: ar },
  de: { translation: de },
} as const;

const initialLocale = normalizeLocale(readStoredLocale());

void i18n.use(initReactI18next).init({
  resources,
  lng: initialLocale,
  fallbackLng: DEFAULT_LOCALE,
  supportedLngs: [...SUPPORTED_LOCALES],
  interpolation: { escapeValue: true },
  returnNull: false,
});

applyDocumentLocale(initialLocale);

export default i18n;
