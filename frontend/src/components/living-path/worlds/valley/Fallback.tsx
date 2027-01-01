import { useId } from "react";

import { stationState, type FlatProps } from "../../engine/types";

const STARS = [
  [6, 9], [14, 22], [23, 6], [31, 15], [39, 4], [47, 19], [55, 8], [62, 14],
  [71, 5], [78, 21], [88, 10], [94, 25], [4, 34], [35, 27], [66, 29], [52, 33],
];

const MOSQUE = { wide: [1380, 250, 1.25], tall: [565, 225, 1], compact: [815, 190, 0.72] } as const;

/** Sky from deep night (stage 0) to golden dawn (stage 6): top, horizon. */
const SKIES = [
  ["#020812", "#0d2c3d"], ["#040c1c", "#163a50"], ["#081434", "#2c4668"], ["#121c46", "#5c4a78"],
  ["#1c2c5c", "#9a5f7c"], ["#2a4a7a", "#d88872"], ["#3f73a6", "#ffc766"],
];

export function Art({ layout, kind, rtl, completed, stage }: FlatProps) {
  const id = useId();
  const { width, height, stations, path } = layout;
  const unit = kind === "compact" ? 1.05 : kind === "wide" ? 1.55 : 1.35;
  const [x, y, scale] = MOSQUE[kind];
  const mosqueX = rtl ? width - x : x;
  const [top, horizon] = SKIES[stage];

  return (
    <svg aria-hidden="true" focusable="false" viewBox={`0 0 ${width} ${height}`} className="absolute inset-0 h-full w-full">
      <defs>
        <linearGradient id={`${id}sky`} x1="0" y1="0" x2="0" y2="1">
          <stop offset="0" stopColor={top} />
          <stop offset="0.3" stopColor={horizon} />
          <stop offset="1" stopColor="#072b30" />
        </linearGradient>
        <radialGradient id={`${id}glow`}>
          <stop offset="0" stopColor="#ffdf8a" stopOpacity="0.85" />
          <stop offset="0.45" stopColor="#e0b23c" stopOpacity="0.3" />
          <stop offset="1" stopColor="#e0b23c" stopOpacity="0" />
        </radialGradient>
      </defs>

      <rect width={width} height={height} fill={`url(#${id}sky)`} />
      {STARS.map(([sx, sy]) => (
        <circle key={`${sx}-${sy}`} cx={(sx / 100) * width} cy={(sy / 100) * height * 0.7} r={width / 700} fill="#f7f3eb" opacity={0.6 - stage * 0.09} />
      ))}
      {stage >= 2 && (
        <circle cx={mosqueX} cy={y - 60 * scale} r={(60 + stage * 45) * scale} fill={`url(#${id}glow)`} opacity={stage / 7} />
      )}
      <path
        d={`M0 ${height * 0.34}Q${width * 0.25} ${height * 0.24} ${width * 0.5} ${height * 0.31}T${width} ${height * 0.27}V${height}H0Z`}
        fill="#0a353a"
        opacity="0.85"
      />

      <g transform={`translate(${mosqueX} ${y}) scale(${scale})`}>
        <circle cy="-60" r="150" fill={`url(#${id}glow)`} opacity={completed === 30 ? 0.9 : 0.4} />
        <g transform={rtl ? "scale(-1 1)" : undefined} fill="#021316" stroke="#b8952b" strokeWidth="2.5">
          <path d="M-80 0V-55H60V0Z" />
          <path d="M-58-55C-70-96-30-108-10-135C10-108 50-96 38-55Z" />
          <path d="M74 0V-130H70V-138H76V-160L86-182L96-160V-138H102V-130H98V0Z" />
          <path d="M-10-135V-152" fill="none" />
          <path d="M-25 0V-24Q-25-38-10-44Q5-38 5-24V0Z" fill="#f0c75a" stroke="none" />
        </g>
      </g>

      <path d={path} fill="none" stroke="#b8952b" strokeOpacity="0.22" strokeWidth={22 * unit} strokeLinecap="round" />
      <path d={path} fill="none" stroke="#f7f3eb" strokeOpacity="0.28" strokeWidth={2.5 * unit} strokeDasharray={`${3 * unit} ${11 * unit}`} strokeLinecap="round" />

      {stations.map((point, index) => {
        const state = stationState(index, completed);
        // Nearer (lower) lanterns are drawn slightly larger.
        const size = unit * (kind === "compact" ? 1 : 0.8 + 0.35 * (point.y / height));
        return (
          <g key={index} data-state={state} transform={`translate(${point.x} ${point.y}) scale(${size})`}>
            {state !== "dim" && (
              <circle r="30" fill={`url(#${id}glow)`} className={state === "next" ? "living-path-pulse" : undefined} />
            )}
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
  );
}

export function Preview({ completed, rtl }: { completed: number; rtl: boolean }) {
  const lit = Math.round((completed / 30) * 7);
  return (
    <svg viewBox="0 0 200 120" preserveAspectRatio="xMidYMid slice" className="h-full w-full">
      <g transform={rtl ? "matrix(-1 0 0 1 200 0)" : undefined}>
        <rect width="200" height="120" fill="#071d2e" />
        <circle cx="34" cy="24" r="8" fill="#f7f3eb" />
        <circle cx="38" cy="22" r="7" fill="#071d2e" />
        {[[70, 14], [96, 30], [120, 10], [60, 38], [182, 18]].map(([x, y], i) => (
          <circle key={x} cx={x} cy={y} r="1.2" fill="#f7f3eb" className="lp-twinkle" style={{ animationDelay: `${i * 0.4}s` }} />
        ))}
        <path d="M0 62Q50 40 100 58T200 48V120H0Z" fill="#0c3a44" />
        <path d="M0 82Q60 62 120 78T200 70V120H0Z" fill="#0a2e33" />
        <g fill="#c9a03c">
          <path d="M140 58V44H168V58Z" />
          <path d="M143 44C140 32 150 30 154 22C158 30 168 32 165 44Z" />
          <path d="M172 58V30L175 22L178 30V58Z" />
        </g>
        <path d="M18 108C70 118 130 100 112 90S60 78 92 70S140 66 154 58" fill="none" stroke="#b8952b" strokeOpacity="0.45" strokeWidth="5" strokeLinecap="round" />
        {[[22, 108], [52, 111], [86, 106], [112, 93], [88, 80], [100, 69], [132, 65]].map(([x, y], i) => (
          <g key={x + y}>
            {i < lit && <circle cx={x} cy={y - 6} r="11" fill="#ffd666" opacity="0.28" className="lp-twinkle" style={{ animationDelay: `${i * 0.3}s` }} />}
            <path d={`M${x} ${y - 12}l4 3v6l-4 2l-4-2v-6Z`} fill={i < lit ? "#ffd666" : "#2f5d63"} stroke="#fff0bd" strokeOpacity="0.6" />
          </g>
        ))}
        {[[46, 80], [150, 92], [120, 52]].map(([x, y], i) => (
          <circle key={x} cx={x} cy={y} r="1.6" fill="#e8ff9a" className="lp-float" style={{ animationDelay: `${i * 1.3}s` }} />
        ))}
      </g>
    </svg>
  );
}
