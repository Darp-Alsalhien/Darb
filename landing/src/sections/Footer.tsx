import { useTranslation } from "react-i18next";
import { Link, useParams } from "react-router-dom";

import { DarbLogoMark } from "@/components/icons/DarbLogoMark.tsx";
import { ExternalLink } from "@/components/ui/ExternalLink.tsx";
import { isDirectDownloadHref, siteConfig } from "@/config/site.ts";
import { SUPPORTED_LOCALES, type Locale } from "@/i18n/index.ts";

const LOCALE_NATIVE_NAMES: Record<Locale, string> = {
  en: "English",
  ar: "العربية",
  de: "Deutsch",
};

export function Footer() {
  const { t } = useTranslation();
  const { locale = "en" } = useParams<{ locale: string }>();
  const year = new Date().getFullYear();

  return (
    <footer className="border-t border-border bg-secondary/60 px-4 py-14 sm:px-6 lg:px-8">
      <div className="mx-auto grid max-w-6xl gap-10 sm:grid-cols-2 lg:grid-cols-3">
        <div>
          <div className="flex items-center gap-2.5">
            <DarbLogoMark className="size-9 rounded-full" />
            <p className="font-serif text-2xl font-semibold text-primary">
              {t("hero.brand")}
            </p>
          </div>
          <p className="mt-2 max-w-xs text-sm text-muted-foreground">
            {t("footer.tagline")}
          </p>
          <p className="mt-4 text-xs text-muted-foreground/80">
            {t("footer.secureNote")}
          </p>
        </div>

        <div>
          <p className="text-xs font-semibold tracking-[0.18em] text-accent uppercase">
            {t("footer.product")}
          </p>
          <ul className="mt-3 space-y-2 text-sm">
            <li>
              <ExternalLink
                href={siteConfig.webAppUrl}
                className="text-muted-foreground no-underline hover:text-foreground"
              >
                {t("footer.webApp")}
              </ExternalLink>
            </li>
            <li>
              {siteConfig.androidHref ? (
                isDirectDownloadHref(siteConfig.androidHref) ? (
                  <a
                    href={siteConfig.androidHref}
                    download="darb-android.apk"
                    className="text-muted-foreground no-underline hover:text-foreground"
                  >
                    {t("footer.android")}
                  </a>
                ) : (
                  <ExternalLink
                    href={siteConfig.androidHref}
                    className="text-muted-foreground no-underline hover:text-foreground"
                  >
                    {t("footer.android")}
                  </ExternalLink>
                )
              ) : (
                <span className="text-muted-foreground/70">
                  {t("footer.android")} · {t("apps.comingSoon")}
                </span>
              )}
            </li>
            <li>
              {siteConfig.iosHref ? (
                isDirectDownloadHref(siteConfig.iosHref) ? (
                  <a
                    href={siteConfig.iosHref}
                    download="darb-ios.mobileconfig"
                    className="text-muted-foreground no-underline hover:text-foreground"
                  >
                    {t("footer.ios")}
                  </a>
                ) : (
                  <ExternalLink
                    href={siteConfig.iosHref}
                    className="text-muted-foreground no-underline hover:text-foreground"
                  >
                    {t("footer.ios")}
                  </ExternalLink>
                )
              ) : (
                <span className="text-muted-foreground/70">
                  {t("footer.ios")} · {t("apps.comingSoon")}
                </span>
              )}
            </li>
          </ul>
        </div>

        <div>
          <p className="text-xs font-semibold tracking-[0.18em] text-accent uppercase">
            {t("footer.languages")}
          </p>
          <ul className="mt-3 flex flex-wrap gap-2">
            {SUPPORTED_LOCALES.map((code) => (
              <li key={code}>
                <Link
                  to={`/${code}`}
                  className="inline-flex rounded-full border border-border bg-card px-3 py-1 text-sm text-foreground no-underline hover:border-accent/50"
                  hrefLang={code}
                >
                  {LOCALE_NATIVE_NAMES[code]}
                </Link>
              </li>
            ))}
          </ul>
        </div>
      </div>

      <p className="mx-auto mt-10 max-w-6xl text-xs text-muted-foreground">
        © {year} {t("hero.brand")}. {t("footer.rights")}
        {locale ? ` · ${locale}` : null}
      </p>
    </footer>
  );
}
