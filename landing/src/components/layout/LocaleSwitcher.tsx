import type { ChangeEvent } from "react";
import { useTranslation } from "react-i18next";
import { useLocation, useNavigate, useParams } from "react-router-dom";

import {
  isLocale,
  persistLocale,
  SUPPORTED_LOCALES,
  type Locale,
} from "@/i18n/index.ts";
import { cn } from "@/lib/utils.ts";

const LOCALE_NATIVE_NAMES: Record<Locale, string> = {
  en: "English",
  ar: "العربية",
  de: "Deutsch",
};

function buildLocalePath(
  nextLocale: Locale,
  pathname: string,
  search: string,
  hash: string,
): string {
  const rest = pathname.replace(/^\/[^/]+/, "") || "/";
  return `/${nextLocale}${rest === "/" ? "" : rest}${search}${hash}`;
}

type LocaleSwitcherProps = {
  className?: string;
};

export function LocaleSwitcher({ className }: LocaleSwitcherProps) {
  const { t, i18n } = useTranslation();
  const { locale: localeParam } = useParams<{ locale: string }>();
  const navigate = useNavigate();
  const location = useLocation();

  const activeLocale: Locale = isLocale(i18n.language)
    ? i18n.language
    : isLocale(localeParam)
      ? localeParam
      : "en";

  function onChange(event: ChangeEvent<HTMLSelectElement>) {
    const next = event.target.value;
    if (!isLocale(next) || next === activeLocale) {
      return;
    }
    persistLocale(next);
    navigate(
      buildLocalePath(next, location.pathname, location.search, location.hash),
      { replace: true },
    );
  }

  return (
    <label
      className={cn(
        "inline-flex items-center gap-2 rounded-full border border-border bg-card/90 px-3 py-1.5 text-sm shadow-sm backdrop-blur-sm",
        className,
      )}
    >
      <span className="sr-only">{t("nav.language")}</span>
      <select
        value={activeLocale}
        onChange={onChange}
        className="cursor-pointer appearance-none border-0 bg-transparent pe-1 font-medium text-foreground outline-none"
        aria-label={t("nav.language")}
      >
        {SUPPORTED_LOCALES.map((code) => (
          <option key={code} value={code}>
            {LOCALE_NATIVE_NAMES[code]}
          </option>
        ))}
      </select>
    </label>
  );
}
