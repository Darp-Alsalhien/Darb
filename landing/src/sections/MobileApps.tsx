import { DownloadIcon, ExternalLinkIcon, MonitorIcon, SmartphoneIcon } from "lucide-react";
import type { CSSProperties } from "react";
import { useTranslation } from "react-i18next";

import { ButtonLink } from "@/components/ui/Button.tsx";
import { ExampleTag } from "@/components/ui/ExampleTag.tsx";
import { Section } from "@/components/ui/Section.tsx";
import { isDirectDownloadHref, siteConfig } from "@/config/site.ts";
import { useScrollProgress } from "@/hooks/useScrollProgress.ts";
import { SUPPORTED_LOCALES, currentLocale } from "@/i18n/index.ts";

type Platform = {
  key: "web" | "android" | "ios";
  href?: string;
  download?: string;
  action: string;
};

export function MobileApps() {
  const { t } = useTranslation();
  const scroll = useScrollProgress();
  const locale = currentLocale();
  const others = SUPPORTED_LOCALES.filter((code) => code !== locale);
  const androidDownload = isDirectDownloadHref(siteConfig.androidHref);
  const iosDownload = isDirectDownloadHref(siteConfig.iosHref);

  const platforms: Platform[] = [
    { key: "web", href: siteConfig.webAppUrl, action: t("nav.openApp") },
    {
      key: "android",
      href: siteConfig.androidHref,
      download: androidDownload ? "darb-android.apk" : undefined,
      action: androidDownload ? t("apps.androidDownload") : t("apps.androidStore"),
    },
    {
      key: "ios",
      href: siteConfig.iosHref,
      download: iosDownload ? "darb-ios.mobileconfig" : undefined,
      action: iosDownload ? t("apps.iosDownload") : t("apps.iosStore"),
    },
  ];

  return (
    <Section id="apps" eyebrow={t("apps.eyebrow")} title={t("apps.title")} subtitle={t("apps.subtitle")}>
      {/* The app's own student screen, with the test student's data. */}
      <figure ref={scroll} className="mx-auto mb-10 w-fit text-center">
        <div className="phones">
          {[others[0], locale, others[1]].map((language, i) => (
            <div key={language} className="phone" style={{ "--side": i - 1 } as CSSProperties} aria-hidden={i !== 1}>
              <img
                src={`/app/student-${language}.webp`}
                alt={i === 1 ? t("apps.screenAlt") : ""}
                width="390"
                height="752"
                loading="lazy"
                decoding="async"
              />
            </div>
          ))}
        </div>
        <figcaption className="mt-5 flex flex-wrap items-center justify-center gap-2 text-sm text-muted-foreground">
          <ExampleTag />
          {t("apps.screenNote")}
        </figcaption>
      </figure>
      <ul className="mx-auto grid max-w-md gap-4 md:max-w-none md:grid-cols-3">
        {platforms.map(({ key, href, download, action }) => {
          const Icon = key === "web" ? MonitorIcon : SmartphoneIcon;
          return (
            <li key={key} className="flex flex-col rounded-3xl border border-border bg-card p-6">
              <Icon className="size-7 text-primary" aria-hidden />
              <h3 className="mt-4 font-serif text-2xl font-semibold text-foreground">
                {t(`apps.${key}.title`)}
              </h3>
              <p className="mt-2 mb-5 text-sm leading-relaxed text-muted-foreground">
                {key === "web" || download
                  ? t(`apps.${key}.body`)
                  : href
                    ? t("apps.storeBody")
                    : t("apps.soonBody")}
              </p>
              <div className="mt-auto">
                {href ? (
                  <ButtonLink
                    href={href}
                    external={!download}
                    download={download}
                    variant={key === "web" ? "primary" : "secondary"}
                    className="w-full"
                  >
                    {action}
                    {download ? (
                      <DownloadIcon className="size-4" aria-hidden />
                    ) : (
                      <ExternalLinkIcon className="size-4 rtl:-scale-x-100" aria-hidden />
                    )}
                  </ButtonLink>
                ) : (
                  <ButtonLink href={siteConfig.webAppUrl} external variant="secondary" className="w-full">
                    {t("apps.useWeb")}
                  </ButtonLink>
                )}
              </div>
            </li>
          );
        })}
      </ul>
    </Section>
  );
}
