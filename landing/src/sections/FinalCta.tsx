import { useTranslation } from "react-i18next";

import { DarbLogoMark } from "@/components/icons/DarbLogoMark.tsx";
import { LastSteps } from "@/components/path/LastSteps.tsx";
import { ButtonLink } from "@/components/ui/Button.tsx";
import { siteConfig } from "@/config/site.ts";
import { useScrollProgress } from "@/hooks/useScrollProgress.ts";

export function FinalCta() {
  const { t } = useTranslation();
  const scroll = useScrollProgress();

  return (
    <section ref={scroll} className="on-dark relative overflow-hidden px-4 py-20 sm:px-6 sm:py-24 lg:px-8">
      <div className="mesh-primary brand-panel-pattern absolute inset-0" aria-hidden />
      <div className="relative mx-auto max-w-3xl text-center text-primary-foreground">
        <DarbLogoMark className="mx-auto mb-6 size-14 rounded-full" inverted />
        <h2 className="font-serif text-4xl font-semibold text-balance sm:text-5xl">{t("cta.title")}</h2>
        <p className="mx-auto mt-4 max-w-2xl text-lg leading-relaxed text-primary-foreground/90">
          {t("cta.subtitle")}
        </p>
        <LastSteps />
        <div className="mt-8 flex justify-center">
          <ButtonLink href={siteConfig.webAppUrl} external variant="accent">
            {t("cta.primary")}
          </ButtonLink>
        </div>
      </div>
    </section>
  );
}
