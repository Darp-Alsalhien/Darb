import { useMemo } from "react";

import { STATIONS, spiritTier, stageOf, type FlatWorld, type LayoutKind } from "./types";

type Props = { flat: FlatWorld; kind: LayoutKind; rtl: boolean; completed: number; streak: number };

export function FallbackView({ flat, kind, rtl, completed, streak }: Props) {
  const layout = useMemo(() => flat.layout(kind, rtl), [flat, kind, rtl]);
  const tier = spiritTier(streak);
  const current = layout.stations[Math.min(completed, STATIONS - 1)];
  const unit = layout.width / 900;
  const side = rtl ? -1 : 1;
  return (
    <>
      <flat.Art layout={layout} kind={kind} rtl={rtl} completed={completed} stage={stageOf(completed)} />
      {tier > 0 && (
        <svg aria-hidden="true" viewBox={`0 0 ${layout.width} ${layout.height}`} className="absolute inset-0 h-full w-full">
          <g transform={`translate(${current.x} ${current.y}) scale(${unit * side} ${unit})`} fill="none">
            <path
              d={`M20-30Q${-8 * tier} ${-48 - 4 * tier} ${-14 - 12 * tier} -16`}
              stroke="#fff0b8"
              strokeOpacity={0.3 + tier * 0.12}
              strokeWidth={2 + tier / 2}
              strokeLinecap="round"
            />
            <circle cx="20" cy="-30" r={3 + tier} fill="#fffbe8" />
            <circle cx="20" cy="-30" r={7 + tier * 2} fill="#ffd666" opacity="0.3" />
          </g>
        </svg>
      )}
    </>
  );
}
