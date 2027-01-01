import { useId } from "react";

import { stationState, type FlatProps, type StationState } from "../../engine/types";
import { treeOf } from "./species";

/** Where the pavilion stands (foot, scale). */
const PAVILION = { wide: [800, 275, 1.25], tall: [590, 300, 0.95], compact: [770, 98, 0.55] } as const;

/** Sky from lilac dawn (stage 0) to clear morning (stage 6): top, horizon. */
const SKIES = [
  ["#8f9bdc", "#ffd0c0"], ["#8aa2e0", "#ffd5be"], ["#83ace6", "#ffdcbd"], ["#77b6ea", "#ffe2bc"],
  ["#6abdec", "#ffe7ba"], ["#5ec0ee", "#ffebb8"], ["#47b2ee", "#fff0b4"],
];

const STAR = "M-16-10H16V10H-16ZM0-15L21 0L0 15L-21 0Z";

const TREE = [
  // cypress
  <g key="c">
    <path d="M0-52C13-34 12-12 3-4H-3C-12-12-13-34 0-52Z" fill="#1f8a62" />
    <path d="M0-48C6-32 6-18 0-8C-4-20-4-34 0-48Z" fill="#3fb477" />
  </g>,
  // orange
  <g key="o">
    <path d="M-2 0V-16H2V0Z" fill="#9a6248" />
    <circle cy="-27" r="15" fill="#3aa455" />
    <g fill="#ff9a1f">
      <circle cx="-7" cy="-30" r="3.4" />
      <circle cx="6" cy="-34" r="3.4" />
      <circle cx="8" cy="-21" r="3.4" />
      <circle cx="-4" cy="-18" r="3.4" />
    </g>
  </g>,
  // palm
  <g key="p">
    <path d="M-2 0Q4-18 0-34H4Q8-16 3 0Z" fill="#a06d48" />
    <path d="M2-34Q-10-48-22-32Q-10-40 2-34Q-4-52-12-52Q0-50 2-34Q8-52 18-50Q6-48 2-34Q16-46 26-30Q14-38 2-34Z" fill="#2fae63" stroke="#2fae63" strokeWidth="2.5" strokeLinejoin="round" />
    <circle cy="-31" r="3.5" fill="#ffc23a" />
  </g>,
  // almond blossom
  <g key="a">
    <path d="M-2 0V-18L-9-26M0-16L9-27" stroke="#9a6248" strokeWidth="3" fill="none" />
    <g fill="#ffb4d0">
      <circle cx="-9" cy="-27" r="9" />
      <circle cx="9" cy="-28" r="9" />
      <circle cy="-36" r="10" />
    </g>
    <g fill="#fff">
      <circle cx="-8" cy="-30" r="2" />
      <circle cx="4" cy="-39" r="2" />
      <circle cx="10" cy="-25" r="2" />
    </g>
  </g>,
  // pomegranate
  <g key="g">
    <path d="M-2 0V-14H2V0Z" fill="#9a6248" />
    <ellipse cy="-24" rx="16" ry="13" fill="#27855c" />
    <g fill="#e6283c">
      <circle cx="-8" cy="-22" r="4" />
      <circle cx="7" cy="-27" r="4" />
      <circle cx="3" cy="-15" r="4" />
    </g>
  </g>,
];

function Station({ index, state }: { index: number; state: StationState }) {
  return (
    <>
      {state === "next" && (
        <g className="living-path-pulse">
          <circle cy="-4" r="30" fill="#fff0a8" opacity="0.55" />
          <ellipse rx="29" ry="20" fill="none" stroke="#ffb400" strokeWidth="4" />
          <ellipse rx="33" ry="24" fill="none" stroke="#fff" strokeWidth="1.5" />
        </g>
      )}
      <g transform={state === "dim" ? "scale(0.68)" : undefined}>
        <path d={STAR} fill="#19aab2" stroke="#fff3da" strokeWidth="3" />
        <ellipse rx="11" ry="7" fill={state === "dim" ? "#8d7f96" : "#5f9a4a"} />
      </g>
      {state === "lit" && TREE[treeOf(index)]}
      {state === "next" && (
        <g>
          <path d="M0 0V-24" stroke="#2f8a45" strokeWidth="3" />
          <path d="M0-9Q-17-9-18-22Q-4-21 0-9Q4-24 18-24Q16-10 0-9Z" fill="#52bb55" />
          <path d="M0-40C9-34 9-24 0-21C-9-24-9-34 0-40Z" fill="#ff5f9a" stroke="#fff" strokeWidth="1.5" />
        </g>
      )}
      {state === "dim" && (
        <g>
          <path d="M0 0V-10" stroke="#3f8a55" strokeWidth="2" />
          <path d="M0-18C5-14 4-9 0-8C-4-9-5-14 0-18Z" fill="#d98ab4" />
        </g>
      )}
    </>
  );
}

export function Art({ layout, kind, rtl, completed, stage }: FlatProps) {
  const id = useId();
  const { width, height, stations, path } = layout;
  const unit = kind === "compact" ? 0.95 : kind === "wide" ? 1.65 : 1.35;
  const [px, py, ps] = PAVILION[kind];
  const [top, horizon] = SKIES[stage];
  const wall = kind === "compact" ? 45 : kind === "wide" ? 190 : 215;
  const channel = 25 * unit;
  const flowers = [0.14, 0.28, 0.42, 0.57, 0.71, 0.86].flatMap((fy, row) =>
    [0.09, 0.22, 0.36, 0.5, 0.64, 0.78, 0.91].map((fx, i) => ({
      x: (fx + (row % 2) * 0.05) * width,
      y: wall + 20 + fy * (height - wall - 20),
      tone: ["#ff4f7d", "#fff", "#ffb02e", "#b06bff", "#ff7ab8"][(row + i) % 5],
    })),
  ).filter((f) => stations.every((s) => (s.x - f.x) ** 2 + (s.y - f.y - 20 * unit) ** 2 > (46 * unit) ** 2 && (s.x - f.x) ** 2 + (s.y - f.y) ** 2 > (36 * unit) ** 2));

  return (
    <svg aria-hidden="true" focusable="false" viewBox={`0 0 ${width} ${height}`} className="absolute inset-0 h-full w-full">
      <defs>
        <linearGradient id={`${id}sky`} x1="0" y1="0" x2="0" y2="1">
          <stop offset="0" stopColor={top} />
          <stop offset="1" stopColor={horizon} />
        </linearGradient>
        <linearGradient id={`${id}lawn`} x1="0" y1="0" x2="0" y2="1">
          <stop offset="0" stopColor={stage > 2 ? "#8fd07a" : "#96c49c"} />
          <stop offset="1" stopColor={stage > 2 ? "#4fa84e" : "#63a27c"} />
        </linearGradient>
        <pattern id={`${id}arch`} width="60" height="70" patternUnits="userSpaceOnUse" y={wall - 58}>
          <path d="M12 58V32Q12 16 30 8Q48 16 48 32V58Z" fill="#f09a8c" />
        </pattern>
      </defs>

      <rect width={width} height={wall + 10} fill={`url(#${id}sky)`} />
      <circle cx={rtl ? width * 0.86 : width * 0.14} cy={wall * 0.42} r={wall * (0.16 + stage * 0.012)} fill="#fff3c4" />
      {stage === 6 &&
        Array.from({ length: 12 }, (_, i) => (
          <path key={i} d={`M0 0L${-wall * 0.07} ${-wall}H${wall * 0.07}Z`} fill="#fff3c4" opacity="0.4" transform={`translate(${rtl ? width * 0.86 : width * 0.14} ${wall * 0.42}) rotate(${i * 30})`} />
        ))}
      <rect y={wall} width={width} height={height - wall} fill={`url(#${id}lawn)`} />
      {/* Back wall with arched niches, then the tiled rim of the garden. */}
      <rect y={wall - 58} width={width} height="66" fill="#ffe3bd" />
      <rect y={wall - 58} width={width} height="66" fill={`url(#${id}arch)`} />
      <rect y={wall - 66} width={width} height="10" fill="#19a7b4" />
      <rect x="6" y={wall + 8} width={width - 12} height={height - wall - 14} rx="8" fill="none" stroke="#fff0d6" strokeWidth="12" />
      <rect x="6" y={wall + 8} width={width - 12} height={height - wall - 14} rx="8" fill="none" stroke="#19a7b4" strokeWidth="5" strokeDasharray="16 10" />

      {stage >= 1 &&
        flowers.map((f, i) => (
          <g key={i} transform={`translate(${f.x} ${f.y}) scale(${unit})`}>
            <circle r="11" fill="none" stroke={f.tone} strokeWidth="8" strokeDasharray="5 3.6" />
            <circle r="5" fill="#ffd33d" />
          </g>
        ))}

      {stage >= 4 &&
        [34, width - 34].map((x) => (
          <g key={x} transform={`translate(${x} ${wall + 30})`}>
            {Array.from({ length: 7 }, (_, i) => {
              const y = (i * (height - wall - 70)) / 6;
              return (
                <g key={i} transform={`translate(0 ${y}) scale(${unit})`}>
                  <path d="M-13 14V-18H13V14" fill="none" stroke="#fff0d6" strokeWidth="4" />
                  <path d="M-18-18H18" stroke="#b9694a" strokeWidth="6" />
                  <circle cx="-7" cy="-19" r="5" fill="#ff2f66" />
                  <circle cx="6" cy="-15" r="4" fill="#ff8fb4" />
                  <circle cy="-6" r="4.5" fill="#ffd46a" stroke="#fff" />
                </g>
              );
            })}
          </g>
        ))}

      {/* The terrace is there from the start; the pavilion rises at stage 5. */}
      <g transform={`translate(${rtl ? width - px : px} ${py}) scale(${ps})`}>
        <path d="M-118 0H118V-12H-118Z" fill="#19a7b4" stroke="#fff0d6" strokeWidth="4" />
        {stage >= 5 ? (
          <g>
            <path d="M-105-12V-92H105V-12H86V-52Q86-70 66-78Q46-70 46-52V-12H24V-55Q24-76 0-86Q-24-76-24-55V-12H-46V-52Q-46-70-66-78Q-86-70-86-52V-12Z" fill="#ffe8c8" />
            <path d="M-112-92H112V-104H-112Z" fill="#f4bf3e" />
            <path d="M-42-104C-56-142-14-150 0-176C14-150 56-142 42-104ZM-92-104C-100-122-78-126-72-140C-66-126-44-122-52-104ZM92-104C100-122 78-126 72-140C66-126 44-122 52-104Z" fill="#17a9b4" />
            <path d="M0-176V-194" stroke="#f4bf3e" strokeWidth="5" />
          </g>
        ) : (
          [-90, -30, 30, 90].map((x) => <path key={x} d={`M${x - 8}-12V-32H${x + 8}V-12Z`} fill="#ffe3bd" />)
        )}
      </g>

      <g fill="none" strokeLinejoin="round" strokeLinecap="round">
        <path d={path} stroke="#fff0d6" strokeWidth={channel} />
        <path d={path} stroke="#19a7b4" strokeWidth={channel * 0.8} strokeDasharray={`${channel * 0.3} ${channel * 0.22}`} strokeLinecap="butt" />
        <path d={path} stroke="#e4c6bd" strokeWidth={channel * 0.55} />
        <path d={path} stroke="#c29db0" strokeWidth={channel * 0.12} strokeDasharray={`${channel * 0.1} ${channel * 0.4}`} />
        {completed > 1 && (
          <>
            <path d={path} pathLength="29" stroke="#19b8d8" strokeWidth={channel * 0.55} strokeDasharray={`${Math.min(29, completed - 1)} 40`} />
            <path d={path} pathLength="29" stroke="#c9fbff" strokeWidth={channel * 0.1} strokeDasharray={`${Math.min(29, completed - 1)} 40`} />
          </>
        )}
      </g>

      {stage >= 2 && (
        <g transform={`translate(${rtl ? width - px : px} ${py + 40 * ps}) scale(${ps * (stage === 6 ? 1.35 : 0.8)})`}>
          <ellipse rx="58" ry="20" fill="#35c6dc" stroke="#fff0d6" strokeWidth="7" />
          <g fill="none" stroke="#fff" strokeWidth="4.5" strokeLinecap="round" className="living-path-pulse">
            <path d="M0 0V-62M0-50Q-20-78-34-6M0-50Q20-78 34-6" />
            {stage === 6 && <path d="M0-55Q-38-112-66-8M0-55Q38-112 66-8M0-62V-104" />}
          </g>
        </g>
      )}

      {stations.map((point, index) => {
        const state = stationState(index, completed);
        return (
          <g key={index} data-state={state} transform={`translate(${point.x} ${point.y}) scale(${unit})`}>
            <Station index={index} state={state} />
          </g>
        );
      })}

      {stage >= 3 &&
        Array.from({ length: stage === 6 ? 90 : 16 }, (_, i) => (
          <path
            key={i}
            d="M0-7Q6 0 0 7Q-6 0 0-7Z"
            fill={["#ff86b8", "#fff", "#ffc93c"][i % 3]}
            transform={`translate(${((i * 377) % 997) / 997 * width} ${wall + ((i * 613) % 883) / 883 * (height - wall) - 30}) rotate(${i * 47}) scale(${unit})`}
          />
        ))}
    </svg>
  );
}

export function Preview({ completed, rtl }: { completed: number; rtl: boolean }) {
  const lit = Math.round((completed / 30) * 8);
  const spots = [[24, 104], [62, 108], [100, 104], [140, 108], [176, 90], [132, 80], [90, 82], [44, 76]];
  return (
    <svg viewBox="0 0 200 120" preserveAspectRatio="xMidYMid slice" className="h-full w-full">
      <g transform={rtl ? "matrix(-1 0 0 1 200 0)" : undefined}>
        <rect width="200" height="50" fill="#a7b6ea" />
        <rect y="24" width="200" height="26" fill="#ffd6c2" />
        <circle cx="30" cy="20" r="9" fill="#fff3c4" />
        <rect y="48" width="200" height="72" fill="#72b581" />
        <path d="M0 38H200V52H0Z" fill="#ffe3bd" />
        <path d="M0 35H200V39H0Z" fill="#19a7b4" />
        <path d="M84 52V30H128V52H118V42Q112 32 106 32Q100 32 94 42V52ZM92 30C86 18 102 16 106 6C110 16 126 18 120 30Z" fill="#fff0d6" />
        <path d="M92 30C86 18 102 16 106 6C110 16 126 18 120 30Z" fill="#17a9b4" />
        <path d="M14 104C70 116 160 112 180 96S130 78 100 82S40 82 44 70S80 58 106 56" fill="none" stroke="#fff0d6" strokeWidth="9" strokeLinecap="round" />
        <path d="M14 104C70 116 160 112 180 96S130 78 100 82S40 82 44 70S80 58 106 56" fill="none" stroke="#2cc3db" strokeWidth="4.5" strokeLinecap="round" />
        {spots.map(([x, y], i) => (
          <g key={x + y} transform={`translate(${x} ${y})`}>
            <path d={STAR} fill="#19aab2" stroke="#fff3da" strokeWidth="3" transform="scale(0.36)" />
            <g transform="scale(0.55)">
              <g className={i < lit ? "lp-sway" : undefined} style={{ animationDelay: `${i * 0.35}s` }}>
                {i < lit ? TREE[treeOf(i)] : <path d="M0-16C6-10 4-4 0-3C-4-4-6-10 0-16Z" fill="#e58ab4" />}
              </g>
            </g>
          </g>
        ))}
        {[[70, 40], [160, 56], [28, 60], [118, 66]].map(([x, y], i) => (
          <path key={x} d={`M${x} ${y}q4-4 0-7q-4 3 0 7Z`} fill="#ff86b8" className="lp-float" style={{ animationDelay: `${i * 1.2}s` }} />
        ))}
      </g>
    </svg>
  );
}
