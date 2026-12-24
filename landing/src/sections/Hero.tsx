import { motion, useReducedMotion, useScroll, useTransform } from "motion/react";
import { ArrowDownIcon } from "lucide-react";
import { useRef } from "react";
import { useTranslation } from "react-i18next";

import { DarbLogoMark } from "@/components/icons/DarbLogoMark.tsx";
import { HeroConstellation } from "@/components/svg/HeroConstellation.tsx";
import { ButtonLink } from "@/components/ui/Button.tsx";
import { siteConfig } from "@/config/site.ts";

export function Hero() {
  const { t } = useTranslation();
  const reduce = useReducedMotion();
  const ref = useRef<HTMLElement>(null);
  const { scrollYProgress } = useScroll({
    target: ref,
    offset: ["start start", "end start"],
  });
  const titleY = useTransform(scrollYProgress, [0, 1], [0, 120]);
  const titleOpacity = useTransform(scrollYProgress, [0, 0.55], [1, 0]);
  const stageRotate = useTransform(scrollYProgress, [0, 1], [18, -8]);
  const stageY = useTransform(scrollYProgress, [0, 1], [0, 80]);

  return (
    <section
      ref={ref}
      className="relative min-h-[100svh] overflow-hidden px-4 pb-24 pt-10 sm:px-6 sm:pt-14 lg:px-8"
    >
      <div className="absolute inset-0 mesh-primary brand-panel-pattern" aria-hidden />
      <HeroConstellation />
      <div
        className="pointer-events-none absolute inset-x-0 bottom-0 h-40 bg-linear-to-t from-background to-transparent"
        aria-hidden
      />

      <div className="relative z-10 mx-auto grid max-w-6xl gap-12 lg:grid-cols-[1.15fr_0.85fr] lg:items-center lg:gap-8">
        <motion.div style={reduce ? undefined : { y: titleY, opacity: titleOpacity }}>
          <motion.div
            className="mb-5 flex items-center gap-3"
            initial={reduce ? false : { opacity: 0, y: 28 }}
            animate={{ opacity: 1, y: 0 }}
            transition={{ duration: 0.85, ease: [0.22, 1, 0.36, 1] }}
          >
            <span className="flex size-14 items-center justify-center rounded-full shadow-[0_0_0_1px_color-mix(in_srgb,var(--accent)_45%,transparent),0_8px_24px_rgba(0,0,0,0.25)]">
              <DarbLogoMark className="size-full rounded-full" inverted />
            </span>
            <p className="font-serif text-5xl font-semibold tracking-tight text-accent sm:text-6xl md:text-7xl">
              {t("hero.brand")}
            </p>
          </motion.div>
          <motion.h1
            className="max-w-2xl font-serif text-balance text-3xl font-semibold leading-[1.1] tracking-tight text-primary-foreground sm:text-4xl md:text-5xl lg:text-[3.25rem]"
            initial={reduce ? false : { opacity: 0, y: 48 }}
            animate={{ opacity: 1, y: 0 }}
            transition={{ duration: 1, delay: 0.12, ease: [0.22, 1, 0.36, 1] }}
          >
            {t("hero.headline")}
          </motion.h1>
          <motion.p
            className="mt-6 max-w-xl text-lg leading-relaxed text-primary-foreground/85 sm:text-xl"
            initial={reduce ? false : { opacity: 0, y: 28 }}
            animate={{ opacity: 1, y: 0 }}
            transition={{ duration: 0.9, delay: 0.25 }}
          >
            {t("hero.subhead")}
          </motion.p>
          <motion.div
            className="mt-10 flex flex-wrap items-center gap-3"
            initial={reduce ? false : { opacity: 0, y: 20 }}
            animate={{ opacity: 1, y: 0 }}
            transition={{ duration: 0.8, delay: 0.4 }}
          >
            <ButtonLink href={siteConfig.webAppUrl} external variant="accent">
              {t("hero.primaryCta")}
            </ButtonLink>
            <ButtonLink
              href="#apps"
              variant="secondary"
              className="border-primary-foreground/25 bg-primary-foreground/10 text-primary-foreground hover:border-accent/60 hover:bg-primary-foreground/15"
            >
              {t("hero.secondaryCta")}
              <ArrowDownIcon className="size-4 opacity-70" aria-hidden />
            </ButtonLink>
          </motion.div>
          <motion.p
            className="mt-6 text-sm tracking-wide text-primary-foreground/65"
            initial={reduce ? false : { opacity: 0 }}
            animate={{ opacity: 1 }}
            transition={{ delay: 0.7 }}
          >
            {t("hero.trust")}
          </motion.p>
        </motion.div>

        <motion.div
          className="relative mx-auto w-full max-w-md lg:justify-self-end"
          style={
            reduce
              ? undefined
              : {
                  rotateY: stageRotate,
                  y: stageY,
                  transformPerspective: 1200,
                  transformStyle: "preserve-3d",
                }
          }
          initial={reduce ? false : { opacity: 0, scale: 0.9, rotateY: -24 }}
          animate={{ opacity: 1, scale: 1 }}
          transition={{ duration: 1.1, delay: 0.2, ease: [0.22, 1, 0.36, 1] }}
        >
          <div className="absolute -inset-8 rounded-[2.5rem] bg-accent/25 blur-3xl" aria-hidden />
          <div
            className="relative overflow-hidden rounded-[1.9rem] border border-primary-foreground/15 bg-card/10 p-1 shadow-[0_50px_100px_-40px_rgba(0,0,0,0.55)] backdrop-blur-md"
            style={{ transform: "translateZ(40px)" }}
          >
            <div className="rounded-[1.6rem] bg-card p-6 text-card-foreground shadow-inner">
              <div className="mb-6 flex items-center justify-between">
                <div className="flex items-center gap-2.5">
                  <DarbLogoMark className="size-8 rounded-full" />
                  <p className="font-serif text-2xl font-semibold text-primary">
                    {t("hero.brand")}
                  </p>
                </div>
                <span className="rounded-full bg-accent/20 px-3 py-1 text-[0.65rem] font-semibold tracking-[0.16em] text-accent-foreground uppercase">
                  Live
                </span>
              </div>
              <svg viewBox="0 0 320 160" className="mb-5 h-36 w-full" aria-hidden>
                <motion.path
                  d="M10 120 C60 120 70 40 120 40 C170 40 180 120 230 120 C270 120 290 70 310 50"
                  fill="none"
                  stroke="#b8952b"
                  strokeWidth="3"
                  strokeLinecap="round"
                  initial={reduce ? false : { pathLength: 0 }}
                  animate={{ pathLength: 1 }}
                  transition={{ duration: 2, delay: 0.5, ease: [0.22, 1, 0.36, 1] }}
                />
                <motion.circle
                  cx="120"
                  cy="40"
                  r="6"
                  fill="#0c4a4e"
                  animate={reduce ? undefined : { scale: [1, 1.4, 1] }}
                  transition={{ duration: 2, repeat: Infinity }}
                />
                <motion.circle
                  cx="230"
                  cy="120"
                  r="6"
                  fill="#b8952b"
                  animate={reduce ? undefined : { scale: [1, 1.35, 1] }}
                  transition={{ duration: 2.4, repeat: Infinity, delay: 0.4 }}
                />
              </svg>
              <div className="space-y-3">
                {[
                  "features.items.circles.title",
                  "features.items.progress.title",
                  "features.items.families.title",
                ].map((key, i) => (
                  <motion.div
                    key={key}
                    className="rounded-2xl border border-border bg-secondary/50 px-4 py-3 text-sm text-foreground"
                    initial={reduce ? false : { opacity: 0, x: 24 }}
                    animate={{ opacity: 1, x: 0 }}
                    transition={{ delay: 0.7 + i * 0.12 }}
                    style={{ transform: `translateZ(${20 + i * 10}px)` }}
                  >
                    {t(key)}
                  </motion.div>
                ))}
              </div>
            </div>
          </div>
        </motion.div>
      </div>
    </section>
  );
}
