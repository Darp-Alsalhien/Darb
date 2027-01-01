import { useId } from "react";

import { DEFAULT_FLAT, flatPath, type FlatSpec } from "./flat";
import { stationState, type FlatProps } from "./types";

export type BasicPalette = { sky: [string, string]; road: string; lit: string; dim: string };

/** Plain static picture: sky, path and 30 stations in the given shape. */
export function BasicArt({ layout, kind, completed, palette, shape }: FlatProps & { palette: BasicPalette; shape: string }) {
  const id = useId();
  const { width, height, stations, path } = layout;
  const unit = kind === "compact" ? 1.05 : kind === "wide" ? 1.55 : 1.35;
  return (
    <svg aria-hidden="true" focusable="false" viewBox={`0 0 ${width} ${height}`} className="absolute inset-0 h-full w-full">
      <linearGradient id={id} x1="0" y1="0" x2="0" y2="1">
        <stop offset="0" stopColor={palette.sky[0]} />
        <stop offset="1" stopColor={palette.sky[1]} />
      </linearGradient>
      <rect width={width} height={height} fill={`url(#${id})`} />
      <path d={path} fill="none" stroke={palette.road} strokeOpacity="0.35" strokeWidth={14 * unit} strokeLinecap="round" />
      {stations.map((point, index) => {
        const state = stationState(index, completed);
        return (
          <g key={index} data-state={state} transform={`translate(${point.x} ${point.y}) scale(${unit})`}>
            {state === "next" && <circle r="18" fill="none" stroke={palette.lit} strokeWidth="2.5" className="living-path-pulse" />}
            <path
              d={shape}
              fill={state === "lit" ? palette.lit : palette.sky[1]}
              stroke={state === "dim" ? palette.dim : "#fff6d5"}
              strokeWidth="2.2"
              strokeLinejoin="round"
            />
          </g>
        );
      })}
    </svg>
  );
}

// The picker card is 5:3, not the 3:1 of the compact view.
const CARD: FlatSpec = {
  ...DEFAULT_FLAT,
  compact: {
    width: 500,
    height: 300,
    controls: [[45, 250], [250, 270], [450, 220], [300, 170], [70, 160], [120, 80], [300, 95], [440, 50]],
  },
};

export function BasicPreview({ completed, rtl, palette, shape }: { completed: number; rtl: boolean; palette: BasicPalette; shape: string }) {
  const layout = flatPath(CARD, "compact", rtl);
  return (
    <div className="relative h-full w-full">
      <BasicArt layout={layout} kind="compact" rtl={rtl} completed={completed} stage={0} palette={palette} shape={shape} />
    </div>
  );
}
