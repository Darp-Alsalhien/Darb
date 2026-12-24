import { useTranslation } from "react-i18next";

import { Reveal } from "@/components/motion/Reveal.tsx";
import { TiltCard } from "@/components/motion/TiltCard.tsx";
import {
  FeatureGlyph,
  type FeatureGlyphKey,
} from "@/components/svg/FeatureGlyph.tsx";
import { Section } from "@/components/ui/Section.tsx";

const ITEMS: { key: FeatureGlyphKey }[] = [
  { key: "circles" },
  { key: "progress" },
  { key: "attendance" },
  { key: "families" },
];

export function Features() {
  const { t } = useTranslation();

  return (
    <Section
      id="features"
      tone="muted"
      eyebrow={t("features.eyebrow")}
      title={t("features.title")}
      subtitle={t("features.subtitle")}
      className="overflow-hidden"
    >
      <div className="grid gap-5 sm:grid-cols-2">
        {ITEMS.map(({ key }, index) => (
          <Reveal key={key} delay={index * 0.08}>
            <TiltCard className="rounded-[1.5rem]">
              <article className="glass-panel h-full rounded-[1.5rem] p-6 shadow-[0_24px_60px_-40px_rgba(26,24,20,0.35)]">
                <div className="mb-5 inline-flex size-14 items-center justify-center rounded-2xl bg-primary text-accent shadow-[0_12px_30px_-12px_rgba(12,74,78,0.55)]">
                  <FeatureGlyph name={key} className="size-7" />
                </div>
                <h3 className="font-serif text-2xl font-semibold text-foreground">
                  {t(`features.items.${key}.title`)}
                </h3>
                <p className="mt-3 text-sm leading-relaxed text-muted-foreground sm:text-base">
                  {t(`features.items.${key}.body`)}
                </p>
              </article>
            </TiltCard>
          </Reveal>
        ))}
      </div>
    </Section>
  );
}
