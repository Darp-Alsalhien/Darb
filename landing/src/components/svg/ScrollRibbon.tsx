import {
  motion,
  useReducedMotion,
  useScroll,
  useSpring,
  useTransform,
} from "motion/react";
import { useRef } from "react";

/** Vertical scroll-scrubbed SVG ribbon connecting page chapters. */
export function ScrollRibbon() {
  const reduce = useReducedMotion();
  const ref = useRef<HTMLDivElement>(null);
  const { scrollYProgress } = useScroll({
    target: ref,
    offset: ["start end", "end start"],
  });
  const length = useSpring(useTransform(scrollYProgress, [0.05, 0.95], [0, 1]), {
    stiffness: 80,
    damping: 24,
  });

  return (
    <div
      ref={ref}
      className="pointer-events-none absolute inset-y-0 start-1/2 z-0 hidden w-px -translate-x-1/2 md:block"
      aria-hidden
    >
      <svg
        className="sticky top-0 h-screen w-24 -translate-x-1/2"
        viewBox="0 0 96 900"
        preserveAspectRatio="none"
      >
        <motion.path
          d="M48 20 C20 120 76 220 48 320 C18 430 78 520 48 620 C22 720 70 800 48 880"
          fill="none"
          stroke="url(#ribbonGrad)"
          strokeWidth="2.5"
          strokeLinecap="round"
          style={{ pathLength: reduce ? undefined : length }}
          animate={reduce ? { pathLength: 1 } : undefined}
        />
        <defs>
          <linearGradient id="ribbonGrad" x1="0" y1="0" x2="0" y2="1">
            <stop offset="0%" stopColor="#b8952b" stopOpacity="0.1" />
            <stop offset="50%" stopColor="#b8952b" stopOpacity="0.85" />
            <stop offset="100%" stopColor="#0c4a4e" stopOpacity="0.2" />
          </linearGradient>
        </defs>
      </svg>
    </div>
  );
}
