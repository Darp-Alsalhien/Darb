import { motion, useReducedMotion } from "motion/react";
import type { ReactNode } from "react";
import { useTranslation } from "react-i18next";

import { Reveal } from "@/components/motion/Reveal.tsx";
import { PhoneMock3D } from "@/components/svg/PhoneMock3D.tsx";
import { ButtonLink } from "@/components/ui/Button.tsx";
import { Section } from "@/components/ui/Section.tsx";
import { isDirectDownloadHref, siteConfig } from "@/config/site.ts";

function StoreBadge({
  label,
  href,
  comingSoonLabel,
  download,
  icon,
}: {
  label: string;
  href?: string;
  comingSoonLabel: string;
  download?: boolean | string;
  icon: ReactNode;
}) {
  if (href) {
    return (
      <ButtonLink
        href={href}
        external={!download}
        download={download}
        variant="secondary"
        className="min-w-[12rem]"
      >
        {icon}
        {label}
      </ButtonLink>
    );
  }

  return (
    <div className="inline-flex min-w-[12rem] flex-col items-center justify-center rounded-full border border-dashed border-border bg-card/80 px-5 py-2.5 text-sm backdrop-blur">
      <span className="flex items-center gap-2 font-semibold text-foreground">
        {icon}
        {label}
      </span>
      <span className="text-xs font-medium tracking-wide text-accent uppercase">
        {comingSoonLabel}
      </span>
    </div>
  );
}

export function MobileApps() {
  const { t } = useTranslation();
  const reduce = useReducedMotion();
  const androidDownload = isDirectDownloadHref(siteConfig.androidHref);
  const iosDownload = isDirectDownloadHref(siteConfig.iosHref);

  return (
    <Section
      id="apps"
      tone="paper"
      eyebrow={t("apps.eyebrow")}
      title={t("apps.title")}
      subtitle={t("apps.subtitle")}
      className="overflow-hidden"
    >
      <div className="relative overflow-hidden rounded-[2rem] border border-border bg-[linear-gradient(145deg,#ede6d6_0%,#f7f3eb_42%,#fffdf8_100%)] p-6 sm:p-10">
        <motion.svg
          className="pointer-events-none absolute -end-10 -top-10 size-64 opacity-35"
          viewBox="0 0 200 200"
          aria-hidden
          animate={reduce ? undefined : { rotate: 360 }}
          transition={{ duration: 80, repeat: Infinity, ease: "linear" }}
        >
          <circle
            cx="100"
            cy="100"
            r="70"
            fill="none"
            stroke="#b8952b"
            strokeWidth="1"
            strokeDasharray="6 10"
          />
          <circle
            cx="100"
            cy="100"
            r="48"
            fill="none"
            stroke="#0c4a4e"
            strokeWidth="1"
            strokeDasharray="2 8"
          />
        </motion.svg>

        <div className="relative grid items-center gap-10 lg:grid-cols-[0.95fr_1.05fr]">
          <Reveal>
            <p className="text-base leading-relaxed text-muted-foreground">
              {t("apps.notify")}
            </p>
            <p className="mt-3 text-sm font-medium text-foreground">
              {t("apps.webHint")}
            </p>
            <div className="mt-6 flex flex-wrap gap-3">
              <ButtonLink href={siteConfig.webAppUrl} external variant="primary">
                {t("nav.openApp")}
              </ButtonLink>
              <StoreBadge
                label={androidDownload ? t("apps.androidDownload") : t("apps.android")}
                href={siteConfig.androidHref}
                comingSoonLabel={t("apps.comingSoon")}
                download={androidDownload ? "darb-android.apk" : undefined}
                icon={
                  <svg viewBox="0 0 24 24" className="size-4" aria-hidden>
                    <path
                      fill="currentColor"
                      d="M17.5 12.5 5 20.2V3.8l12.5 7.7Z"
                    />
                  </svg>
                }
              />
              <StoreBadge
                label={iosDownload ? t("apps.iosDownload") : t("apps.ios")}
                href={siteConfig.iosHref}
                comingSoonLabel={t("apps.comingSoon")}
                download={iosDownload ? "darb-ios.mobileconfig" : undefined}
                icon={
                  <svg viewBox="0 0 24 24" className="size-4" aria-hidden>
                    <path
                      fill="currentColor"
                      d="M16.4 12.3c0-2.1 1.7-3.1 1.8-3.2-1-1.5-2.5-1.7-3-1.8-1.3-.1-2.5.8-3.1.8-.6 0-1.6-.8-2.7-.7-1.4 0-2.7.8-3.4 2.1-1.5 2.5-.4 6.3 1 8.3.7 1 1.5 2.1 2.6 2 1-.04 1.4-.7 2.7-.7s1.6.7 2.7.6c1.1-.02 1.8-1 2.5-2 .8-1.1 1.1-2.2 1.1-2.3-.02 0-2.2-.8-2.2-3.1Z"
                    />
                  </svg>
                }
              />
            </div>
            {androidDownload || iosDownload ? (
              <p className="mt-4 text-sm leading-relaxed text-muted-foreground">
                {t("apps.installHint")}
              </p>
            ) : null}
          </Reveal>

          <div className="relative flex flex-wrap items-end justify-center gap-6 sm:gap-10">
            <PhoneMock3D
              variant="android"
              label={t("hero.brand")}
              subtitle={androidDownload ? t("apps.androidDownload") : t("apps.android")}
            />
            <div className="hidden sm:block">
              <PhoneMock3D
                variant="ios"
                label={t("hero.brand")}
                subtitle={iosDownload ? t("apps.iosDownload") : t("apps.ios")}
              />
            </div>
          </div>
        </div>
      </div>
    </Section>
  );
}
