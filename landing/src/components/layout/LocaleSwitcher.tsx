import { GlobeIcon } from "lucide-react";
import { useTranslation } from "react-i18next";

import {
  LOCALE_NATIVE_NAMES,
  SUPPORTED_LOCALES,
  currentLocale,
  isLocale,
  openLocale,
} from "@/i18n/index.ts";
import { legalPageFromPath } from "@/lib/legal-route.ts";
import { cn } from "@/lib/utils.ts";

export function LocaleSwitcher({ className }: { className?: string }) {
  const { t } = useTranslation();
  const active = currentLocale();
  return (
    <label
      className={cn(
        "inline-flex items-center gap-2 min-h-11 rounded-full border border-border bg-card px-3 text-sm focus-within:outline-2 focus-within:outline-offset-3 focus-within:outline-ring",
        className,
      )}
    >
      <GlobeIcon className="size-4 shrink-0 text-primary" aria-hidden />
      <select
        value={active}
        onChange={(event) => {
          const next = event.target.value;
          if (isLocale(next) && next !== active) openLocale(next, legalPageFromPath(window.location.pathname) ?? undefined);
        }}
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
