import {
  motion,
  useReducedMotion,
  useScroll,
  useSpring,
  useTransform,
} from "motion/react";
import { useRef } from "react";

import { DarbLogoMark } from "@/components/icons/DarbLogoMark.tsx";

type PhoneMock3DProps = {
  label: string;
  subtitle: string;
  variant?: "android" | "ios";
};

/** Phone chrome styled like the web app UI (parchment + teal + gold). */
export function PhoneMock3D({
  label,
  subtitle,
  variant = "android",
}: PhoneMock3DProps) {
  const reduce = useReducedMotion();
  const ref = useRef<HTMLDivElement>(null);
  const { scrollYProgress } = useScroll({
    target: ref,
    offset: ["start end", "end start"],
  });
  const rotateY = useSpring(
    useTransform(
      scrollYProgress,
      [0, 0.5, 1],
      variant === "ios" ? [28, 0, -12] : [-28, 0, 12],
    ),
    { stiffness: 70, damping: 20 },
  );
  const rotateX = useSpring(useTransform(scrollYProgress, [0, 1], [14, -8]), {
    stiffness: 70,
    damping: 20,
  });
  const y = useTransform(scrollYProgress, [0, 1], [40, -30]);

  return (
    <div
      ref={ref}
      className="relative mx-auto h-[420px] w-[220px]"
      style={{ perspective: 1200 }}
    >
      <motion.div
        className="absolute inset-0 rounded-[2.2rem] border border-border bg-foreground shadow-[0_40px_80px_-30px_rgba(26,24,20,0.45)]"
        style={
          reduce
            ? undefined
            : {
                rotateY,
                rotateX,
                y,
                transformStyle: "preserve-3d",
              }
        }
      >
        <div className="absolute inset-[8px] overflow-hidden rounded-[1.85rem] bg-background">
          <div className="brand-panel-pattern flex items-center gap-2 border-b border-primary-foreground/10 bg-primary px-4 py-3 text-primary-foreground">
            <DarbLogoMark className="size-7 rounded-full" inverted />
            <div className="min-w-0">
              <p className="truncate font-serif text-lg font-semibold leading-tight">
                {label}
              </p>
              <p className="truncate text-[0.65rem] text-primary-foreground/75">
                {subtitle}
              </p>
            </div>
          </div>

          <div className="space-y-3 px-4 py-4">
            <div className="h-1 w-14 rounded-full bg-accent" aria-hidden />
            <svg className="h-36 w-full" viewBox="0 0 200 140" aria-hidden>
              <motion.path
                d="M16 110 C46 110 54 40 90 40 C126 40 134 100 168 88"
                fill="none"
                stroke="#b8952b"
                strokeWidth="2.5"
                strokeLinecap="round"
                initial={reduce ? false : { pathLength: 0 }}
                whileInView={{ pathLength: 1 }}
                viewport={{ once: true }}
                transition={{ duration: 1.6, ease: [0.22, 1, 0.36, 1] }}
              />
              {[40, 90, 140].map((x, i) => (
                <motion.rect
                  key={x}
                  x={x}
                  y={70}
                  width="24"
                  height={48 - i * 8}
                  rx="6"
                  fill={i === 1 ? "#0c4a4e" : "#ede6d6"}
                  initial={reduce ? false : { scaleY: 0 }}
                  whileInView={{ scaleY: 1 }}
                  viewport={{ once: true }}
                  transition={{ delay: 0.3 + i * 0.12, duration: 0.6 }}
                  style={{ transformOrigin: `${x + 12}px 118px` }}
                />
              ))}
            </svg>
            <div className="rounded-xl border border-border bg-card p-3 shadow-sm">
              <div className="mb-2 h-2 w-2/3 rounded-full bg-secondary" />
              <div className="h-2 w-full rounded-full bg-secondary" />
              <div className="mt-3 h-8 rounded-lg bg-primary/90" />
            </div>
            <div className="rounded-xl border border-border bg-card p-3 shadow-sm">
              <div className="flex items-center justify-between">
                <div className="h-2 w-1/2 rounded-full bg-secondary" />
                <div className="size-6 rounded-full bg-accent/30" />
              </div>
            </div>
          </div>
        </div>
        <div
          className="pointer-events-none absolute inset-0 rounded-[2.2rem]"
          style={{
            background:
              "linear-gradient(125deg, rgba(255,255,255,0.2) 0%, transparent 35%, transparent 65%, rgba(184,149,43,0.1) 100%)",
            transform: "translateZ(1px)",
          }}
        />
      </motion.div>
    </div>
  );
}
