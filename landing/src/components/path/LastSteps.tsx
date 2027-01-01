import type { CSSProperties } from "react";

const ROAD = "M20 124C120 124 130 84 230 86S340 128 430 118S500 104 538 104";
const LAMPS = [[37, 124], [107, 110], [176, 90], [248, 87], [319, 102], [389, 119], [461, 114]] as const;
const DOOR = "M538 104V62Q538 40 562 28Q586 40 586 62V104Z";

/** `.fill-step` fills the eighth step, the door, last: its `--i` must stay at 6 or less. */
const step = (n: number) => ({ "--i": (n * 6) / LAMPS.length }) as CSSProperties;

/** The last stretch of the path: example lanterns light one after another up to the door. */
export function LastSteps() {
  return (
    <svg viewBox="0 0 600 140" className="mx-auto mt-8 w-full max-w-xl overflow-visible rtl:-scale-x-100" aria-hidden>
      <path d={ROAD} fill="none" stroke="#f7f3eb" strokeOpacity="0.16" strokeWidth="9" strokeLinecap="round" />
      <path
        d={ROAD}
        pathLength="1"
        fill="none"
        stroke="#d9ad3c"
        strokeWidth="5"
        strokeLinecap="round"
        className="draw-line"
        style={{ strokeDashoffset: "clamp(0, calc(1 - var(--p, 1) * 1.15), 1)" }}
      />
      <path d={DOOR} fill="#06292c" stroke="#d9ad3c" strokeWidth="3" />
      <g className="fill-step" style={step(LAMPS.length)}>
        <circle cx="562" cy="70" r="46" fill="#ffd666" opacity="0.14" />
        <path d={DOOR} fill="#ffd666" stroke="#fff1c2" strokeWidth="3" />
      </g>
      {LAMPS.map(([x, y], n) => (
        <g key={x} transform={`translate(${x} ${y})`}>
          <path d="M0 -3V-20" stroke="#b8952b" strokeWidth="3" strokeLinecap="round" />
          <path d="M0 -38L9 -33V-23L0 -18L-9 -23V-33Z" fill="#4a7477" />
          <g className="fill-step" style={step(n)}>
            <circle cy="-28" r="18" fill="#ffd666" opacity="0.2" />
            <path d="M0 -38L9 -33V-23L0 -18L-9 -23V-33Z" fill="#ffd666" />
          </g>
        </g>
      ))}
    </svg>
  );
}
