import {
  motion,
  useReducedMotion,
  useScroll,
  useSpring,
  useTransform,
} from "motion/react";
import { useRef } from "react";

/** Full-bleed animated path and orbital rings — the darb (path) metaphor. */
export function HeroConstellation() {
  const reduce = useReducedMotion();
  const ref = useRef<HTMLDivElement>(null);
  const { scrollYProgress } = useScroll({
    target: ref,
    offset: ["start start", "end start"],
  });
  const pathProgress = useSpring(
    useTransform(scrollYProgress, [0, 0.6], [0.15, 1]),
    { stiffness: 90, damping: 22 },
  );
  const rotate = useTransform(scrollYProgress, [0, 1], [0, 28]);
  const floatY = useTransform(scrollYProgress, [0, 1], [0, -80]);

  return (
    <div ref={ref} className="pointer-events-none absolute inset-0" aria-hidden>
      <svg
        className="h-full w-full"
        viewBox="0 0 1200 900"
        preserveAspectRatio="xMidYMid slice"
      >
        <defs>
          <linearGradient id="pathGold" x1="0%" y1="0%" x2="100%" y2="100%">
            <stop offset="0%" stopColor="#b8952b" stopOpacity="0.15" />
            <stop offset="45%" stopColor="#b8952b" stopOpacity="0.95" />
            <stop offset="100%" stopColor="#0c4a4e" stopOpacity="0.55" />
          </linearGradient>
          <radialGradient id="glowOrb" cx="50%" cy="50%" r="50%">
            <stop offset="0%" stopColor="#b8952b" stopOpacity="0.55" />
            <stop offset="100%" stopColor="#b8952b" stopOpacity="0" />
          </radialGradient>
          <filter id="softGlow" x="-40%" y="-40%" width="180%" height="180%">
            <feGaussianBlur stdDeviation="6" result="b" />
            <feMerge>
              <feMergeNode in="b" />
              <feMergeNode in="SourceGraphic" />
            </feMerge>
          </filter>
        </defs>

        <motion.g style={reduce ? undefined : { y: floatY }}>
          <circle cx="920" cy="180" r="160" fill="url(#glowOrb)" opacity="0.55" />
          <circle cx="180" cy="620" r="220" fill="url(#glowOrb)" opacity="0.25" />

          <motion.g
            style={reduce ? undefined : { rotate, transformOrigin: "600px 420px" }}
          >
            {[180, 260, 340].map((r, i) => (
              <motion.circle
                key={r}
                cx="640"
                cy="420"
                r={r}
                fill="none"
                stroke="rgba(184,149,43,0.22)"
                strokeWidth={1.2}
                strokeDasharray={`${18 - i * 3} ${14 + i * 4}`}
                animate={
                  reduce ? undefined : { rotate: i % 2 === 0 ? 360 : -360 }
                }
                transition={{
                  duration: 48 + i * 12,
                  repeat: Infinity,
                  ease: "linear",
                }}
                style={{ transformOrigin: "640px 420px" }}
              />
            ))}
          </motion.g>

          <motion.path
            d="M220 640 C220 420 420 260 600 260 C780 260 980 420 980 640"
            fill="none"
            stroke="rgba(12,74,78,0.35)"
            strokeWidth="1.5"
            initial={reduce ? false : { pathLength: 0, opacity: 0 }}
            animate={{ pathLength: 1, opacity: 1 }}
            transition={{ duration: 2.2, ease: [0.22, 1, 0.36, 1] }}
          />
          <motion.path
            d="M300 640 C300 460 450 310 600 310 C750 310 900 460 900 640"
            fill="none"
            stroke="rgba(184,149,43,0.45)"
            strokeWidth="1.25"
            initial={reduce ? false : { pathLength: 0 }}
            animate={{ pathLength: 1 }}
            transition={{ duration: 2.4, delay: 0.2, ease: [0.22, 1, 0.36, 1] }}
          />

          <motion.path
            d="M80 760 C220 700 260 560 360 500 C470 430 520 560 640 520 C760 480 820 360 940 300 C1020 260 1100 220 1160 160"
            fill="none"
            stroke="url(#pathGold)"
            strokeWidth="3.5"
            strokeLinecap="round"
            filter="url(#softGlow)"
            style={reduce ? undefined : { pathLength: pathProgress }}
            animate={reduce ? { pathLength: 1 } : undefined}
          />

          {[
            [360, 500],
            [640, 520],
            [940, 300],
            [600, 260],
          ].map(([cx, cy], i) => (
            <motion.g
              key={`${cx}-${cy}`}
              initial={reduce ? false : { scale: 0, opacity: 0 }}
              animate={{ scale: 1, opacity: 1 }}
              transition={{
                delay: 0.6 + i * 0.18,
                type: "spring",
                stiffness: 160,
              }}
            >
              <circle cx={cx} cy={cy} r="5" fill="#b8952b" />
              <circle
                cx={cx}
                cy={cy}
                r="14"
                fill="none"
                stroke="rgba(184,149,43,0.45)"
                strokeWidth="1"
              />
              <motion.circle
                cx={cx}
                cy={cy}
                r="22"
                fill="none"
                stroke="rgba(184,149,43,0.25)"
                strokeWidth="1"
                animate={
                  reduce
                    ? undefined
                    : { scale: [1, 1.35, 1], opacity: [0.5, 0, 0.5] }
                }
                transition={{ duration: 2.8 + i * 0.3, repeat: Infinity }}
                style={{ transformOrigin: `${cx}px ${cy}px` }}
              />
            </motion.g>
          ))}

          {[
            { x: 160, y: 180, rot: 18 },
            { x: 1040, y: 520, rot: -24 },
            { x: 860, y: 140, rot: 40 },
          ].map((p, i) => (
            <motion.rect
              key={i}
              x={p.x}
              y={p.y}
              width="28"
              height="28"
              rx="4"
              fill="none"
              stroke="rgba(12,74,78,0.45)"
              strokeWidth="1.25"
              animate={
                reduce
                  ? undefined
                  : {
                      y: [p.y, p.y - 16, p.y],
                      rotate: [p.rot, p.rot + 12, p.rot],
                    }
              }
              transition={{
                duration: 5 + i,
                repeat: Infinity,
                ease: "easeInOut",
              }}
              style={{ transformOrigin: `${p.x + 14}px ${p.y + 14}px` }}
            />
          ))}
        </motion.g>
      </svg>
    </div>
  );
}
