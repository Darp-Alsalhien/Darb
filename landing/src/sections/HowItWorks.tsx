import type { CSSProperties } from "react";
import { useTranslation } from "react-i18next";

import { Section } from "@/components/ui/Section.tsx";
import { useScrollProgress } from "@/hooks/useScrollProgress.ts";

const STEPS = ["one", "two", "three"] as const;

/** One road through three lanterns, walked as the reader scrolls. */
export function HowItWorks() {
  const { t } = useTranslation();
  const scroll = useScrollProgress();

  return (
    <Section id="how" tone="muted" eyebrow={t("how.eyebrow")} title={t("how.title")}>
      <div ref={scroll} className="relative mx-auto max-w-md md:max-w-none">
        <span aria-hidden className="road" />
        <ol className="relative grid gap-10 md:grid-cols-3 md:gap-6">
          {STEPS.map((step, index) => (
            <li
              key={step}
              className="relative ps-16 md:ps-0 md:pt-16 md:text-center"
              style={{ "--i": index * 2.5 } as CSSProperties}
            >
              <span
                aria-hidden
                className="absolute start-0 top-0 flex size-11 items-center justify-center rounded-full border-2 border-accent bg-card font-bold text-foreground md:start-1/2 md:-translate-x-1/2 md:rtl:translate-x-1/2"
              >
                <span className="fill-step absolute -inset-2 rounded-full shadow-[0_0_22px_6px_rgba(255,214,102,0.75)]" />
                {index + 1}
              </span>
              <h3 className="font-serif text-2xl font-semibold text-foreground">{t(`how.steps.${step}.title`)}</h3>
              <p className="mt-2 leading-relaxed text-muted-foreground">{t(`how.steps.${step}.body`)}</p>
            </li>
          ))}
        </ol>
      </div>
    </Section>
  );
}
