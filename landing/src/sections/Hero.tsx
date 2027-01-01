import { ArrowDownIcon } from "lucide-react";
import { useTranslation } from "react-i18next";

import { HeroStage } from "@/components/hero/HeroStage.tsx";
import { ButtonLink } from "@/components/ui/Button.tsx";
import { siteConfig } from "@/config/site.ts";

export function Hero() {
  const { t } = useTranslation();

  return (
    <section className="on-dark relative overflow-hidden px-4 pt-7 pb-14 sm:px-6 sm:pt-9 sm:pb-20 lg:px-8">
      <div className="mesh-primary brand-panel-pattern absolute inset-0" aria-hidden />

      <div className="relative mx-auto max-w-6xl">
        <div className="grid items-end gap-x-12 gap-y-5 lg:grid-cols-[1.1fr_0.9fr]">
          <div>
            <p className="text-sm font-semibold text-[#ffd666]">{t("hero.kicker")}</p>
            <h1 className="mt-2 font-serif text-4xl leading-[1.08] font-semibold text-balance text-primary-foreground sm:text-5xl lg:text-6xl">
              {t("hero.headline")}
            </h1>
          </div>
          <div>
            <p className="max-w-xl text-base leading-relaxed text-primary-foreground/90 sm:text-lg">
              {t("hero.subhead")}
            </p>
            <div className="mt-5 flex flex-wrap items-center gap-3">
              <ButtonLink href={siteConfig.webAppUrl} external variant="accent">
                {t("hero.primaryCta")}
              </ButtonLink>
              <ButtonLink href="#students" variant="onDark">
                {t("hero.secondaryCta")}
                <ArrowDownIcon className="size-4" aria-hidden />
              </ButtonLink>
            </div>
          </div>
        </div>
        <HeroStage />
      </div>
    </section>
  );
}
