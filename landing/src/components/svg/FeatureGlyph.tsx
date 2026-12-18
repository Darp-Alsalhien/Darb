import { motion, useReducedMotion } from "motion/react";

const PATHS = {
  circles: "M12 7a5 5 0 1 1 0 10 5 5 0 0 1 0-10zm0-4v2m0 14v2M4.2 6.2l1.4 1.4m12.8 12.8 1.4 1.4M2 12h2m16 0h2M4.2 17.8l1.4-1.4m12.8-12.8 1.4-1.4",
  progress: "M4 19V5m0 14h16M8 15l3.2-4.2L14 13l4.5-6",
  attendance:
    "M9 11a3 3 0 1 0 0-6 3 3 0 0 0 0 6zm7.5-.5a2.5 2.5 0 1 0 0-5 2.5 2.5 0 0 0 0 5zM3.5 20c.5-3 3-5.2 6.2-5.2h.6c1.5 0 2.9.6 3.9 1.5 1-.8 2.3-1.3 3.7-1.3h.4c2.5 0 4.6 1.5 5.3 3.7",
  families:
    "M12 20.5S5.5 16.2 5.5 11A3.8 3.8 0 0 1 12 8.4 3.8 3.8 0 0 1 18.5 11c0 5.2-6.5 9.5-6.5 9.5z",
} as const;

export type FeatureGlyphKey = keyof typeof PATHS;

type FeatureGlyphProps = {
  name: FeatureGlyphKey;
  className?: string;
};

export function FeatureGlyph({ name, className }: FeatureGlyphProps) {
  const reduce = useReducedMotion();

  return (
    <svg viewBox="0 0 24 24" className={className} fill="none" aria-hidden>
      <motion.path
        d={PATHS[name]}
        stroke="currentColor"
        strokeWidth="1.55"
        strokeLinecap="round"
        strokeLinejoin="round"
        initial={reduce ? false : { pathLength: 0, opacity: 0.25 }}
        whileInView={{ pathLength: 1, opacity: 1 }}
        viewport={{ once: true, amount: 0.7 }}
        transition={{ duration: 1.15, ease: [0.22, 1, 0.36, 1] }}
      />
    </svg>
  );
}
