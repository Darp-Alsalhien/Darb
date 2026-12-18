import { motion, useReducedMotion, useScroll, useTransform } from "motion/react";
import { useRef } from "react";
import { useTranslation } from "react-i18next";

import { Reveal } from "@/components/motion/Reveal.tsx";
import { Section } from "@/components/ui/Section.tsx";

const STEPS = ["one", "two", "three"] as const;

export function HowItWorks() {
  const { t } = useTranslation();
  const reduce = useReducedMotion();
  const ref = useRef<HTMLDivElement>(null);
  const { scrollYProgress } = useScroll({
    target: ref,
    offset: ["start end", "end start"],
  });
  const pathLength = useTransform(scrollYProgress, [0.1, 0.75], [0, 1]);

  return (
    <Section
      id="how"
      tone="paper"
      eyebrow={t("how.eyebrow")}
      title={t("how.title")}
      className="overflow-hidden"
    >
      <div ref={ref} className="relative">
        <svg
          className="pointer-events-none absolute inset-x-0 top-10 hidden h-24 w-full md:block"
          viewBox="0 0 1000 80"
          preserveAspectRatio="none"
          aria-hidden
        >
          <motion.path
            d="M80 40 C250 40 280 40 360 40 C520 40 540 40 640 40 C780 40 820 40 920 40"
            fill="none"
            stroke="#b8952b"
            strokeWidth="2.5"
            strokeLinecap="round"
            style={{ pathLength: reduce ? undefined : pathLength }}
            animate={reduce ? { pathLength: 1 } : undefined}
          />
          {[80, 500, 920].map((x, i) => (
            <motion.circle
              key={x}
              cx={x}
              cy="40"
              r="8"
              fill="#0c4a4e"
              stroke="#b8952b"
              strokeWidth="2"
              initial={reduce ? false : { scale: 0 }}
              whileInView={{ scale: 1 }}
              viewport={{ once: true }}
              transition={{ delay: 0.2 + i * 0.15, type: "spring" }}
            />
          ))}
        </svg>

        <ol className="relative grid gap-6 md:grid-cols-3 md:pt-16">
          {STEPS.map((step, index) => (
            <Reveal key={step} delay={index * 0.1}>
              <li className="group relative overflow-hidden rounded-[1.5rem] border border-border bg-secondary/50 p-6 transition-colors hover:bg-secondary">
                <motion.span
                  className="font-serif text-5xl font-semibold text-accent/80"
                  initial={reduce ? false : { rotateX: 70, opacity: 0 }}
                  whileInView={{ rotateX: 0, opacity: 1 }}
                  viewport={{ once: true }}
                  transition={{ duration: 0.7, delay: index * 0.08 }}
                  style={{ transformPerspective: 600, display: "block" }}
                >
                  {String(index + 1).padStart(2, "0")}
                </motion.span>
                <h3 className="mt-4 font-serif text-2xl font-semibold text-foreground">
                  {t(`how.steps.${step}.title`)}
                </h3>
                <p className="mt-2 text-sm leading-relaxed text-muted-foreground sm:text-base">
                  {t(`how.steps.${step}.body`)}
                </p>
                <div
                  className="pointer-events-none absolute -end-8 -top-8 size-28 rounded-full bg-accent/10 blur-2xl transition-opacity group-hover:opacity-100"
                  aria-hidden
                />
              </li>
            </Reveal>
          ))}
        </ol>
      </div>
    </Section>
  );
}
