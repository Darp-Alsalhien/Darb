import { useId } from "react";

import { ART, type Piece } from "./art";
import type { TreasureCode } from "./codes";

/** The drawn version: for reduced motion, missing WebGL, and while the 3D chunk loads. */
export function TreasureArt({ code, earned, progress }: { code: TreasureCode; earned: boolean; progress: number }) {
  const id = useId().replace(/[^a-zA-Z0-9_-]/g, "");
  const { colors, pieces } = ART[code];

  const draw = (paint: (piece: Piece) => string, strokes: (piece: Piece) => string) =>
    pieces.map((piece, i) => {
      const [d, , width] = piece;
      return width === undefined ? (
        <path key={i} d={d} fill={paint(piece)} stroke={strokes(piece)} strokeWidth="0.9" />
      ) : (
        <path key={i} d={d} fill="none" stroke={paint(piece)} strokeWidth={width} />
      );
    });

  const surface = 100 - progress * 100;
  return (
    <svg className="tr-art" viewBox="-8 -8 116 116" aria-hidden="true" focusable="false" strokeLinecap="round" strokeLinejoin="round">
      <defs>
        {colors.map((color, i) => (
          <linearGradient key={i} id={`${id}-${i}`} gradientUnits="userSpaceOnUse" x1="20" y1="0" x2="70" y2="100">
            <stop offset="0" stopColor="#fff" />
            <stop offset="0.3" stopColor={color} />
            <stop offset="1" stopColor={color} stopOpacity="0.78" />
          </linearGradient>
        ))}
        {!earned && (
          <clipPath id={`${id}-fill`}>
            <path className="tr-wave" d={`M-20 ${surface}q10 -4 20 0t20 0t20 0t20 0t20 0t20 0t20 0t20 0t20 0V130H-20Z`} />
          </clipPath>
        )}
      </defs>
      {earned ? (
        draw(
          ([, paint]) => `url(#${id}-${paint})`,
          () => "rgb(255 255 255 / 0.55)",
        )
      ) : (
        <>
          <g opacity="0.92">
            {draw(
              ([, , width]) => (width === undefined ? "#123a41" : "#4f9298"),
              () => "#6fc0c4",
            )}
          </g>
          {progress > 0 && (
            <g clipPath={`url(#${id}-fill)`}>
              {draw(
                ([, paint]) => (paint === 2 ? "#fff0b0" : paint === 1 ? "#ffc95c" : "#f0962c"),
                () => "#ffe6a0",
              )}
            </g>
          )}
        </>
      )}
    </svg>
  );
}
