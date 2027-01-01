import { useId } from "react";

import { stationState, type FlatProps } from "../../engine/types";

/** Sky (top, horizon) and cloud tone for stages 0-6. */
const TONES = [
  ["#0b1033", "#9d75ad", "#a398d6"], ["#10163c", "#ab79a9", "#b09fd8"], ["#131b44", "#c2809f", "#c4a6d4"], ["#172050", "#d68a98", "#dcaecb"],
  ["#1a2858", "#e8958f", "#f2b4bd"], ["#17224e", "#ee9c9c", "#f6b8bb"], ["#3f6bb8", "#ffd184", "#ffe2b4"],
];

/** Apex, half width and foot of the mountain in each view. */
const PEAK = { wide: [800, 75, 850, 900], tall: [400, 90, 480, 1000], compact: [450, 36, 520, 300] } as const;

const GATE = "M-11 9V-5Q-11-13 0-17Q11-13 11-5V9H6V-4Q6-8 0-11Q-6-8-6-4V9Z";
const DOOR = "M-6 9V-4Q-6-8 0-11Q6-8 6-4V9Z";

export function Art({ layout, kind, rtl, completed, stage }: FlatProps) {
  const id = useId();
  const { width: w, height: h, stations, path } = layout;
  const unit = kind === "compact" ? 1.05 : kind === "wide" ? 1.75 : 1.5;
  const [px, py, half, foot] = PEAK[kind];
  const rise = foot - py;
  const side = rtl ? -1 : 1;
  // Mountain points as shares of its half width and height, mirrored in RTL.
  const at = (x: number, y: number) => `${(px + x * half * side).toFixed(0)} ${(py + y * rise).toFixed(0)}`;
  const shape = (...points: [number, number][]) => `M${points.map(([x, y]) => at(x, y)).join("L")}Z`;
  const [top, horizon, cloud] = TONES[stage];
  const cloudTop = foot - rise * (stage >= 3 ? 0.07 : 0.14);
  const sun = stage >= 6;

  return (
    <svg aria-hidden="true" focusable="false" viewBox={`0 0 ${w} ${h}`} className="absolute inset-0 h-full w-full">
      <defs>
        <linearGradient id={`${id}sky`} x1="0" y1="0" x2="0" y2="1">
          <stop offset="0" stopColor={top} />
          <stop offset="0.55" stopColor={horizon} />
          <stop offset="1" stopColor={cloud} />
        </linearGradient>
        <radialGradient id={`${id}glow`}>
          <stop offset="0" stopColor="#ffe6a8" stopOpacity="0.95" />
          <stop offset="0.4" stopColor="#ffb75c" stopOpacity="0.35" />
          <stop offset="1" stopColor="#ffb75c" stopOpacity="0" />
        </radialGradient>
        <radialGradient id={`${id}moss`}>
          <stop offset="0" stopColor="#4d7a6c" stopOpacity="0.8" />
          <stop offset="1" stopColor="#4d7a6c" stopOpacity="0" />
        </radialGradient>
      </defs>
      <rect width={w} height={h} fill={`url(#${id}sky)`} />
      {!sun &&
        Array.from({ length: 36 }, (_, i) => (
          <circle key={i} cx={(i * 373) % w} cy={(i * 97) % (h * 0.4)} r={w / (i % 5 ? 900 : 500)} fill="#fff" opacity={0.7 - stage * 0.07} />
        ))}
      {stage >= 5 &&
        ["#5cf0bd", "#a98bff"].map((tint, i) => (
          <path key={tint} d={`M0 ${h * (0.22 - i * 0.08)}C${w * 0.25} ${h * (0.02 - i * 0.02)} ${w * 0.6} ${h * (0.32 - i * 0.1)} ${w} ${h * (0.1 - i * 0.05)}`} fill="none" stroke={tint} strokeOpacity={sun ? 0.25 : 0.45} strokeWidth={h * 0.045} strokeLinecap="round" />
        ))}
      <circle cx={px} cy={py + rise * 0.04} r={rise * (sun ? 0.75 : 0.25)} fill={`url(#${id}glow)`} opacity={sun ? 1 : 0.2 + stage * 0.08} />
      {sun &&
        Array.from({ length: 14 }, (_, i) => (
          <path key={i} d="M0 0L-34-800H34Z" fill="#ffe9ae" opacity="0.2" transform={`translate(${px} ${py + rise * 0.03}) rotate(${i * (360 / 14) + 9}) scale(${h / 900})`} />
        ))}
      {/* The star of light, behind the peak, where the rays begin. */}
      {sun && (
        <g fill="none" transform={`translate(${px} ${py + rise * 0.03}) scale(${rise * 0.0012})`}>
          {[[100, 0], [70, 22.5], [44, 0]].map(([r, turn]) => (
            <g key={r} transform={`rotate(${turn}) scale(${r / 100})`}>
              {([["#e8920c", 900 / r], ["#fff6cf", 280 / r]] as const).map(([tone, line]) => (
                <path key={tone} d="M100 0L71 29L71 71L29 71L0 100L-29 71L-71 71L-71 29L-100 0L-71-29L-71-71L-29-71L0-100L29-71L71-71L71-29Z" stroke={tone} strokeWidth={line} strokeLinejoin="round" />
              ))}
            </g>
          ))}
        </g>
      )}
      {stage >= 3 &&
        [[-1.05, 0.5, 0.3], [-0.72, 0.64, 0.24], [0.7, 0.6, 0.26], [1.08, 0.46, 0.32]].map(([x, y, r]) => (
          <path key={x} d={shape([x, y], [x + r, 1], [x - r, 1])} fill={top} opacity="0.45" />
        ))}

      <path d={shape([0, 0], [0.2, 0.19], [0.27, 0.22], [0.52, 0.5], [0.62, 0.52], [1.12, 1], [-1.12, 1], [-0.64, 0.55], [-0.5, 0.52], [-0.22, 0.2])} fill="#39305f" />
      <path d={shape([0, 0], [-0.22, 0.2], [-0.5, 0.52], [-0.64, 0.55], [-1.12, 1], [-0.45, 1], [-0.12, 0.48], [-0.16, 0.32])} fill={stage >= 4 ? "#55518a" : "#514982"} />
      <path d={shape([0, 0], [0.04, 0.4], [-0.02, 0.62], [0.22, 1], [0.6, 1], [0.28, 0.55], [0.3, 0.36])} fill="#453b70" />
      <path d={shape([0, 0], [0.19, 0.18], [0.1, 0.16], [0.07, 0.23], [0, 0.17], [-0.08, 0.24], [-0.12, 0.17], [-0.19, 0.17])} fill={stage >= 4 ? "#ffdfd0" : "#cbcdf5"} />
      {stage >= 4 &&
        [[-0.3, 0.55], [0.42, 0.66], [0.1, 0.38], [-0.55, 0.82]].map(([x, y]) => (
          <ellipse key={x} cx={px + x * half * side} cy={py + y * rise} rx={half * 0.11} ry={rise * 0.03} fill={`url(#${id}moss)`} />
        ))}
      {stage >= 2 &&
        [[-0.34, 0.45], [0.4, 0.58]].map(([x, y]) => (
          <path key={x} d={`M${at(x, y)}C${at(x - 0.03, y + 0.2)} ${at(x + 0.02, y + 0.3)} ${at(x - 0.02, 1)}`} fill="none" stroke="#cfe6ff" strokeOpacity="0.85" strokeWidth={half / 60} strokeLinecap="round" />
        ))}

      {/* The cloud sea lies behind the path, so no gate is ever hidden. */}
      {[0, 1].map((row) => (
        <path
          key={row}
          d={`M0 ${cloudTop + row * rise * 0.05}${Array.from({ length: 9 }, () => `q${w / 18} ${-rise * 0.05} ${w / 9} 0`).join("")}V${h}H0Z`}
          fill={cloud}
          opacity={row ? 0.9 : 0.55}
        />
      ))}
      <path d={path} fill="none" stroke="#1d1940" strokeWidth={13 * unit} strokeLinecap="round" transform={`translate(0 ${11 * unit})`} />
      <path d={path} fill="none" stroke="#8d87bd" strokeWidth={8 * unit} strokeLinecap="round" transform={`translate(0 ${10 * unit})`} />
      {stage >= 1 &&
        stations.slice(1).map((p, i) => (
          <circle key={i} cx={(p.x + stations[i].x) / 2} cy={(p.y + stations[i].y) / 2 + 4 * unit} r={2.6 * unit} fill="#ffd27a" />
        ))}
      {stage >= 4 &&
        [3, 8, 12, 17, 22, 26].map((i) => (
          <path key={i} d="M0-22Q9-2 0 6Q-9-2 0-22Z" fill="#2c8a68" transform={`translate(${(stations[i].x + stations[i + 1].x) / 2} ${(stations[i].y + stations[i + 1].y) / 2 - 2 * unit}) scale(${unit})`} />
        ))}
      {stage >= 5 &&
        [[2, 11], [9, 18], [15, 24]].map(([a, b]) => (
          <path key={a} d={`M${stations[a].x} ${stations[a].y}Q${(stations[a].x + stations[b].x) / 2 + side * w * 0.07} ${(stations[a].y + stations[b].y) / 2} ${stations[b].x} ${stations[b].y}`} fill="none" stroke="#9ff2e4" strokeOpacity="0.6" strokeWidth={3 * unit} strokeLinecap="round" />
        ))}

      {stations.map((p, index) => {
        const state = stationState(index, completed);
        const size = unit * (state === "next" ? 1.4 : state === "lit" ? 1 : 0.8);
        const before = stations[Math.max(0, index - 1)];
        return (
          <g key={index} data-state={state}>
            {state === "lit" &&
              index > 0 &&
              [0.3, 0.5, 0.7].map((f) => (
                <rect key={f} x={before.x + (p.x - before.x) * f - 3.5 * unit} y={before.y + (p.y - before.y) * f + 7 * unit} width={7 * unit} height={3.5 * unit} fill="#ffe39a" />
              ))}
            <g transform={`translate(${p.x} ${p.y}) scale(${size})`}>
              {state !== "dim" && <circle r="28" fill={`url(#${id}glow)`} className={state === "next" ? "living-path-pulse" : undefined} />}
              {state === "lit" && <path d="M-4-16L-7-42H7L4-16Z" fill="#ffd36b" opacity="0.6" />}
              {state === "next" && (
                <>
                  <path d="M-4-16L-9-64H9L4-16Z" fill="#fff0bd" opacity="0.6" />
                  <ellipse cy="10" rx="19" ry="6" fill="none" stroke="#fff6cf" strokeWidth="2.5" />
                </>
              )}
              <path d={DOOR} fill={state === "lit" ? "#ffd977" : state === "next" ? "#d98c42" : "#171532"} />
              <path d={GATE} fill={state === "dim" ? "#a5a1cc" : "#fff3d6"} stroke="#2a2350" strokeWidth="0.8" />
            </g>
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
        <rect width="200" height="120" fill="#232a66" />
        <rect y="52" width="200" height="68" fill="#a477ac" />
        <circle cx="100" cy="16" r="24" fill="#ffc978" opacity="0.3" className="lp-twinkle" />
        {[[24, 16], [52, 30], [150, 12], [178, 34], [130, 26]].map(([x, y], i) => (
          <circle key={x} cx={x} cy={y} r="1.2" fill="#fff" className="lp-twinkle" style={{ animationDelay: `${i * 0.4}s` }} />
        ))}
        <path d="M100 12L122 36L130 39L152 68L204 120H-4L44 70L56 66L80 34Z" fill="#453b70" />
        <path d="M100 12L80 34L56 66L44 70L-4 120H60L88 62L86 44Z" fill="#59518a" />
        <path d="M100 12L118 32L110 30L106 36L100 30L92 37L89 31L82 32Z" fill="#dcdcff" />
        <path d="M28 106L128 98L68 81L134 65L80 49L106 34" fill="none" stroke="#8d87bd" strokeWidth="4" strokeLinejoin="round" />
        {[[30, 102], [80, 98], [126, 93], [74, 78], [128, 62], [84, 46], [104, 30]].map(([x, y], i) => (
          <g key={x + y} transform={`translate(${x} ${y}) scale(0.6)`}>
            {i < lit && <circle r="17" fill="#ffd36b" opacity="0.35" className="lp-twinkle" style={{ animationDelay: `${i * 0.3}s` }} />}
            <path d={DOOR} fill={i < lit ? "#ffd977" : "#171532"} />
            <path d={GATE} fill={i < lit ? "#fff3d6" : "#a5a1cc"} />
          </g>
        ))}
        {[["-10", 108, 60], ["120", 112, 55], ["52", 120, 62]].map(([x, y, r], i) => (
          <ellipse key={x} cx={Number(x) + 20} cy={Number(y)} rx={Number(r)} ry="12" fill="#cbb7e2" opacity="0.85" className="lp-drift" style={{ animationDelay: `${i * -3}s` }} />
        ))}
      </g>
    </svg>
  );
}
