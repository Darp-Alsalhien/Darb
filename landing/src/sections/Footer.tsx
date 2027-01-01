import { useTranslation } from "react-i18next";

import { DarbLogoMark } from "@/components/icons/DarbLogoMark.tsx";
import { LEGAL_PAGE_IDS, isLegalPageEnabled } from "@/config/legal.ts";
import { siteConfig } from "@/config/site.ts";
import { LOCALE_NATIVE_NAMES, SUPPORTED_LOCALES, currentLocale } from "@/i18n/index.ts";
import { NAV_ITEMS } from "@/lib/nav.ts";

const LINK =
  "inline-flex min-h-8 items-center text-muted-foreground no-underline hover:text-foreground";

/** `base` is the home page the section anchors belong to ("" on the home page, "/en" on legal pages). */
export function Footer({ base = "" }: { base?: string }) {
  const { t } = useTranslation();
  const year = new Date().getFullYear();
  const locale = currentLocale();
  const legalLinks = LEGAL_PAGE_IDS.filter((page) => isLegalPageEnabled(page));

  return (
    <footer className="border-t border-border bg-secondary/60 px-4 py-12 sm:px-6 lg:px-8">
      <div className="mx-auto grid max-w-6xl gap-10 sm:grid-cols-[1.4fr_1fr_1fr]">
        <div>
          <div className="flex items-center gap-2.5">
            <DarbLogoMark className="size-9 rounded-full" />
            <p className="font-serif text-2xl font-semibold text-primary">{t("hero.brand")}</p>
          </div>
          <p className="mt-3 max-w-xs text-sm text-muted-foreground">{t("footer.tagline")}</p>
        </div>

        <nav aria-label={t("footer.product")}>
          <p className="text-sm font-bold text-foreground">{t("footer.product")}</p>
          <ul className="mt-2 text-sm">
            {NAV_ITEMS.map((item) => (
              <li key={item.key}>
                <a href={`${base}${item.href}`} className={LINK}>
                  {t(`nav.${item.key}`)}
                </a>
              </li>
            ))}
            <li>
              <a href={siteConfig.webAppUrl} target="_blank" rel="noopener noreferrer" className={LINK}>
                {t("footer.webApp")}
              </a>
            </li>
          </ul>
        </nav>

        <nav aria-label={t("footer.languages")}>
          <p className="text-sm font-bold text-foreground">{t("footer.languages")}</p>
          <ul className="mt-3 flex flex-wrap gap-2">
            {SUPPORTED_LOCALES.map((code) => (
              <li key={code}>
                <a
                  href={`/${code}`}
                  lang={code}
                  hrefLang={code}
                  aria-current={currentLocale() === code ? "page" : undefined}
                  className="inline-flex min-h-9 items-center rounded-full border border-border bg-card px-3 text-sm text-foreground no-underline hover:border-primary aria-[current=page]:border-primary aria-[current=page]:font-bold"
                >
                  {LOCALE_NATIVE_NAMES[code]}
                </a>
              </li>
            ))}
          </ul>
        </nav>
      </div>

      {legalLinks.length > 0 && (
        <nav aria-label={t("footer.legal")} className="mx-auto mt-8 flex max-w-6xl flex-wrap gap-x-6 gap-y-2 text-sm">
          {legalLinks.map((page) => (
            <a key={page} href={`/${locale}/${page}`} className={LINK}>
              {t(`legal.${page}.linkLabel`)}
            </a>
          ))}
        </nav>
      )}

      <p className="mx-auto mt-10 max-w-6xl text-xs text-muted-foreground">
        © {year} {t("hero.brand")}. {t("footer.rights")} · {t("footer.updated")}
      </p>
    </footer>
  );
}
