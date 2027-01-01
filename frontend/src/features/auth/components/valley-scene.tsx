import { useEffect, useId, useRef } from "react";
import { useTranslation } from "react-i18next";

import { DEFAULT_FLAT, flatPath, type FlatSpec } from "@/components/living-path/engine/flat.ts";
import { stationState } from "@/components/living-path/engine/types.ts";
import { Art } from "@/components/living-path/worlds/valley/Fallback.tsx";
import { isRtlLocale, type Locale } from "@/i18n/index.ts";
import { cn } from "@/lib/utils.ts";

/** The side panel's own composition: the path climbs from the foreground to the mosque door. */
const PANEL: FlatSpec = {
  ...DEFAULT_FLAT,
  tall: {
    width: 800,
    height: 640,
    controls: [
      [90, 590], [300, 610], [560, 598], [705, 535], [640, 468], [430, 458], [215, 448],
      [105, 392], [190, 334], [390, 338], [590, 350], [690, 308], [640, 268], [552, 250],
    ],
  },
};

/** Stars reach far outside the composition, so any panel shape has a full sky. */
const STARS = Array.from({ length: 90 }, (_, i) => ({
  x: ((i * 397) % 1400) - 300,
  y: ((i * 211) % 620) - 460,
  r: 1 + ((i * 7) % 3) * 0.6,
}));

const COMPLETED = 18;
const FIREFLIES = [
  "start-[12%] top-[52%]",
  "start-[88%] top-[63%] [animation-delay:-4s]",
  "start-[40%] top-[30%] [animation-delay:-8s]",
  "start-[58%] top-[82%] [animation-delay:-11s]",
];

/**
 * Desktop side panel. The viewBox is always shown whole ("meet"), so nothing is ever cut off.
 * Sky and ground are drawn far beyond it and overflow to fill the panel as one picture.
 */
export function ValleyPanelArt({ className }: { className?: string }) {
  const { i18n } = useTranslation();
  const rtl = isRtlLocale(i18n.language as Locale);
  const id = useId();
  const { width, height, stations, path } = flatPath(PANEL, "tall", rtl);
  const mirror = rtl ? `translate(${width} 0) scale(-1 1)` : undefined;
  const bleed = { x: -2000, width: 4800 };

  return (
    <div aria-hidden="true" className={cn("auth-scene", className)}>
      <svg
        focusable="false"
        viewBox={`0 0 ${width} ${height}`}
        preserveAspectRatio="xMidYMid meet"
        className="absolute inset-0 h-full w-full overflow-visible"
      >
        <defs>
          <linearGradient id={`${id}sky`} gradientUnits="userSpaceOnUse" x1="0" y1="-320" x2="0" y2="260">
            <stop offset="0" stopColor="#040a1a" />
            <stop offset="0.45" stopColor="#0b1638" />
            <stop offset="0.72" stopColor="#2a356a" />
            <stop offset="0.88" stopColor="#6d4f7c" />
            <stop offset="1" stopColor="#c57f7b" />
          </linearGradient>
          <linearGradient id={`${id}ground`} gradientUnits="userSpaceOnUse" x1="0" y1="200" x2="0" y2="620">
            <stop offset="0" stopColor="#16434b" />
            <stop offset="0.45" stopColor="#0c3439" />
            <stop offset="1" stopColor="#072b30" />
          </linearGradient>
          <radialGradient id={`${id}glow`}>
            <stop offset="0" stopColor="#ffdf8a" stopOpacity="0.85" />
            <stop offset="0.45" stopColor="#e0b23c" stopOpacity="0.3" />
            <stop offset="1" stopColor="#e0b23c" stopOpacity="0" />
          </radialGradient>
        </defs>

        <rect {...bleed} y={-2000} height={5000} fill={`url(#${id}sky)`} />
        {STARS.map((star, index) => (
          <circle key={index} cx={star.x} cy={star.y + 40} r={star.r} fill="#f7f3eb" opacity={star.y > 60 ? 0.3 : 0.6} />
        ))}

        <g transform={mirror}>
          <path d="M150 52A34 34 0 1 0 196 98A28 28 0 1 1 150 52Z" fill="#f7f3eb" opacity="0.9" />
          <ellipse cx="560" cy="215" rx="300" ry="130" fill={`url(#${id}glow)`} opacity="0.75" />
          {/* Far ridge, then the near ground that fades into the panel colour. */}
          <path
            d="M-2000 240H-400C-220 170 -40 165 120 195S380 235 520 215S800 160 960 190S1150 230 1250 220H2800V600H-2000Z"
            fill="#3b4566"
          />
          <path
            d="M-2000 262H-400C-200 215 40 205 240 232S450 244 560 240S780 208 940 226S1150 260 1250 250H2800V3000H-2000Z"
            fill={`url(#${id}ground)`}
          />
          <g transform="translate(562 242) scale(1.12)">
            <circle cy="-60" r="140" fill={`url(#${id}glow)`} opacity="0.45" />
            <g fill="#021316" stroke="#c9a53a" strokeWidth="2.5" strokeLinejoin="round">
              <path d="M-80 0V-55H60V0Z" />
              <path d="M-58-55C-70-96-30-108-10-135C10-108 50-96 38-55Z" />
              <path d="M74 0V-130H70V-138H76V-160L86-182L96-160V-138H102V-130H98V0Z" />
              <path d="M-10-135V-152" fill="none" />
              <path d="M-25 0V-24Q-25-38-10-44Q5-38 5-24V0Z" fill="#f0c75a" stroke="none" />
            </g>
          </g>
        </g>

        <path d={path} fill="none" stroke="#b8952b" strokeOpacity="0.22" strokeWidth="28" strokeLinecap="round" />
        <path d={path} fill="none" stroke="#f7f3eb" strokeOpacity="0.28" strokeWidth="3" strokeDasharray="4 14" strokeLinecap="round" />

        {stations.map((point, index) => {
          const state = stationState(index, COMPLETED);
          // Nearer (lower) lanterns are drawn larger.
          const size = 0.7 + 0.7 * (point.y / height);
          return (
            <g key={index} data-state={state} transform={`translate(${point.x} ${point.y}) scale(${size})`}>
              {state !== "dim" && <circle r="28" fill={`url(#${id}glow)`} />}
              {state === "next" && <circle r="17" fill="none" stroke="#fff3c9" strokeWidth="2.5" />}
              <path
                d="M0-13L9-6V7L0 12L-9 7V-6Z"
                fill={state === "lit" ? "#ffd666" : state === "next" ? "#8d7830" : "#0d3c41"}
                stroke={state === "dim" ? "#6f989a" : "#fff0bd"}
                strokeWidth="2.2"
                strokeLinejoin="round"
              />
              {state === "lit" && <circle r="3.5" fill="#fffbe8" />}
            </g>
          );
        })}
      </svg>
      {FIREFLIES.map((position) => (
        <span key={position} className={cn("auth-firefly absolute size-1.5 rounded-full", position)} />
      ))}
    </div>
  );
}

/** Phone banner: the shared Lantern Valley artwork. SVG only: no 3D code is loaded here. */
export function ValleyBanner({ className }: { className?: string }) {
  const { i18n } = useTranslation();
  const rtl = isRtlLocale(i18n.language as Locale);
  const box = useRef<HTMLDivElement>(null);

  useEffect(() => {
    // Crop instead of letterboxing, so no flat band shows at the edges.
    box.current?.querySelector("svg")?.setAttribute("preserveAspectRatio", "xMidYMid slice");
  }, []);

  return (
    <div ref={box} aria-hidden="true" className={cn("auth-scene overflow-hidden", className)}>
      <Art layout={flatPath(DEFAULT_FLAT, "compact", rtl)} kind="compact" rtl={rtl} completed={18} stage={4} />
      {[
        "start-[14%] top-[38%]",
        "start-[78%] top-[57%] [animation-delay:-4s]",
        "start-[46%] top-[22%] [animation-delay:-8s]",
        "start-[62%] top-[76%] [animation-delay:-11s]",
      ].map((position) => (
        <span key={position} className={cn("auth-firefly absolute size-1.5 rounded-full", position)} />
      ))}
    </div>
  );
}
