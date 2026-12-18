import { motion, useReducedMotion } from "motion/react";
import { useTranslation } from "react-i18next";

import { Reveal } from "@/components/motion/Reveal.tsx";
import { TiltCard } from "@/components/motion/TiltCard.tsx";
import { Section } from "@/components/ui/Section.tsx";

const ROLES = [
  {
    key: "admin",
    path: "M12 3 4 7v4c0 5 3.4 9.4 8 10 4.6-.6 8-5 8-10V7l-8-4zm0 5v10",
  },
  {
    key: "teacher",
    path: "M4 19V6l8-3 8 3v13M4 10h16M9 19v-5h6v5",
  },
  {
    key: "student",
    path: "M12 12a4 4 0 1 0 0-8 4 4 0 0 0 0 8zm-7 9c0-3.3 3.1-6 7-6s7 2.7 7 6",
  },
  {
    key: "parent",
    path: "M8 11a3 3 0 1 0 0-6 3 3 0 0 0 0 6zm8-1a2.5 2.5 0 1 0 0-5 2.5 2.5 0 0 0 0 5zM3.5 20c.4-2.8 2.8-5 6-5h1c1.3 0 2.5.4 3.5 1.2.7-.5 1.6-.8 2.5-.8h.8c2.4 0 4.4 1.6 5 3.8",
  },
] as const;

export function Audiences() {
  const { t } = useTranslation();
  const reduce = useReducedMotion();

  return (
    <Section
      id="audiences"
      tone="muted"
      eyebrow={t("audiences.eyebrow")}
      title={t("audiences.title")}
      subtitle={t("audiences.subtitle")}
    >
      <div className="grid gap-4 sm:grid-cols-2 lg:grid-cols-4">
        {ROLES.map(({ key, path }, index) => (
          <Reveal key={key} delay={index * 0.07}>
            <TiltCard className="rounded-[1.35rem]">
              <article className="relative h-full overflow-hidden rounded-[1.35rem] border border-border bg-card p-5">
                <motion.svg
                  viewBox="0 0 24 24"
                  className="mb-4 size-10 text-primary"
                  fill="none"
                  aria-hidden
                  animate={reduce ? undefined : { y: [0, -4, 0] }}
                  transition={{ duration: 3.2 + index * 0.2, repeat: Infinity }}
                >
                  <motion.path
                    d={path}
                    stroke="currentColor"
                    strokeWidth="1.6"
                    strokeLinecap="round"
                    strokeLinejoin="round"
                    initial={reduce ? false : { pathLength: 0 }}
                    whileInView={{ pathLength: 1 }}
                    viewport={{ once: true }}
                    transition={{ duration: 1.1 }}
                  />
                </motion.svg>
                <h3 className="font-serif text-xl font-semibold text-foreground">
                  {t(`audiences.roles.${key}.title`)}
                </h3>
                <p className="mt-2 text-sm leading-relaxed text-muted-foreground">
                  {t(`audiences.roles.${key}.body`)}
                </p>
                <motion.div
                  className="pointer-events-none absolute -bottom-10 -end-10 size-28 rounded-full bg-accent/15"
                  animate={reduce ? undefined : { scale: [1, 1.2, 1] }}
                  transition={{ duration: 4, repeat: Infinity, delay: index * 0.3 }}
                  aria-hidden
                />
              </article>
            </TiltCard>
          </Reveal>
        ))}
      </div>
    </Section>
  );
}
