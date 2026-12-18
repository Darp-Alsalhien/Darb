import { motion, useReducedMotion } from "motion/react";
import { useTranslation } from "react-i18next";

import { DarbLogoMark } from "@/components/icons/DarbLogoMark.tsx";
import { ButtonLink } from "@/components/ui/Button.tsx";
import { siteConfig } from "@/config/site.ts";

export function FinalCta() {
  const { t } = useTranslation();
  const reduce = useReducedMotion();

  return (
    <section className="relative overflow-hidden px-4 py-24 sm:px-6 sm:py-28 lg:px-8">
      <div className="absolute inset-0 mesh-primary brand-panel-pattern" aria-hidden />
      <motion.svg
        className="pointer-events-none absolute inset-0 h-full w-full opacity-70"
        viewBox="0 0 1200 500"
        preserveAspectRatio="xMidYMid slice"
        aria-hidden
      >
        <motion.path
          d="M0 360 C200 280 320 420 500 340 C680 260 760 180 980 220 C1080 240 1140 200 1200 160"
          fill="none"
          stroke="#b8952b"
          strokeWidth="2"
          initial={reduce ? false : { pathLength: 0, opacity: 0.2 }}
          whileInView={{ pathLength: 1, opacity: 0.85 }}
          viewport={{ once: true }}
          transition={{ duration: 2 }}
        />
        {[180, 420, 700, 980].map((x, i) => (
          <motion.circle
            key={x}
            cx={x}
            cy={i % 2 === 0 ? 300 : 220}
            r="4"
            fill="#f7f3eb"
            animate={
              reduce
                ? undefined
                : { opacity: [0.3, 1, 0.3], scale: [1, 1.6, 1] }
            }
            transition={{ duration: 2.5 + i * 0.2, repeat: Infinity }}
          />
        ))}
      </motion.svg>

      <div className="relative mx-auto max-w-3xl text-center text-primary-foreground">
        <motion.div
          className="mx-auto mb-6 flex size-14 items-center justify-center rounded-full shadow-[0_0_0_1px_color-mix(in_srgb,var(--accent)_45%,transparent)]"
          initial={reduce ? false : { scale: 0.8, opacity: 0 }}
          whileInView={{ scale: 1, opacity: 1 }}
          viewport={{ once: true }}
        >
          <DarbLogoMark className="size-full rounded-full" inverted />
        </motion.div>
        <motion.h2
          className="font-serif text-balance text-4xl font-semibold tracking-tight sm:text-5xl md:text-6xl"
          initial={reduce ? false : { opacity: 0, y: 40, rotateX: 35 }}
          whileInView={{ opacity: 1, y: 0, rotateX: 0 }}
          viewport={{ once: true }}
          transition={{ duration: 0.9, ease: [0.22, 1, 0.36, 1] }}
          style={{ transformPerspective: 900 }}
        >
          {t("cta.title")}
        </motion.h2>
        <motion.p
          className="mx-auto mt-5 max-w-2xl text-base leading-relaxed text-primary-foreground/85 sm:text-lg"
          initial={reduce ? false : { opacity: 0, y: 20 }}
          whileInView={{ opacity: 1, y: 0 }}
          viewport={{ once: true }}
          transition={{ delay: 0.15, duration: 0.7 }}
        >
          {t("cta.subtitle")}
        </motion.p>
        <motion.div
          className="mt-10 flex flex-wrap items-center justify-center gap-3"
          initial={reduce ? false : { opacity: 0, scale: 0.94 }}
          whileInView={{ opacity: 1, scale: 1 }}
          viewport={{ once: true }}
          transition={{ delay: 0.28 }}
        >
          <ButtonLink href={siteConfig.webAppUrl} external variant="accent">
            {t("cta.primary")}
          </ButtonLink>
          <ButtonLink
            href="#apps"
            variant="secondary"
            className="border-primary-foreground/25 bg-transparent text-primary-foreground hover:border-accent/70 hover:bg-primary-foreground/5"
          >
            {t("cta.secondary")}
          </ButtonLink>
        </motion.div>
      </div>
    </section>
  );
}
