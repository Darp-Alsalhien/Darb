import type { ReactNode } from "react";
import type { JourneyBackdropKind } from "../lib/journey-map-packs.ts";

const BACKDROP_VIEW_WIDTH = 800;
const BACKDROP_VIEW_HEIGHT = 400;
const WALL_TOP_Y = 352;
const MERLON_SIZE = 24;
const MERLON_SPACING = 48;
const MERLON_XS = Array.from(
  { length: Math.ceil(BACKDROP_VIEW_WIDTH / MERLON_SPACING) },
  (_, index) => index * MERLON_SPACING,
);

const LEAF_GRID_ROWS = 5;
const LEAF_GRID_COLUMNS = 10;
const LEAF_GRID_CELL_SIZE = 80;
const LEAF_RADIUS_X = 16;
const LEAF_RADIUS_Y = 7;
const LEAF_ROTATION_DEGREES = 30;
const LEAF_CELLS = Array.from({ length: LEAF_GRID_ROWS }, (_, row) =>
  Array.from({ length: LEAF_GRID_COLUMNS }, (_, column) => ({
    key: `${row}-${column}`,
    x:
      LEAF_GRID_CELL_SIZE / 2 +
      column * LEAF_GRID_CELL_SIZE +
      (row % 2) * (LEAF_GRID_CELL_SIZE / 2),
    y: LEAF_GRID_CELL_SIZE / 2 + row * LEAF_GRID_CELL_SIZE,
    rotation: row % 2 === 0 ? -LEAF_ROTATION_DEGREES : LEAF_ROTATION_DEGREES,
  })),
).flat();

const RIDGE_STROKE_WIDTH = 3;

const STAR_FIELD = [
  { x: 40, y: 30, r: 2 },
  { x: 120, y: 70, r: 1.5 },
  { x: 210, y: 25, r: 2.5 },
  { x: 300, y: 90, r: 1.5 },
  { x: 380, y: 40, r: 2 },
  { x: 460, y: 15, r: 1.5 },
  { x: 540, y: 80, r: 2.5 },
  { x: 640, y: 35, r: 1.5 },
  { x: 720, y: 70, r: 2 },
  { x: 780, y: 20, r: 1.5 },
  { x: 90, y: 150, r: 1.5 },
  { x: 170, y: 190, r: 2 },
  { x: 260, y: 160, r: 1.5 },
  { x: 350, y: 200, r: 2.5 },
  { x: 430, y: 150, r: 1.5 },
  { x: 510, y: 190, r: 2 },
  { x: 600, y: 160, r: 1.5 },
  { x: 690, y: 200, r: 2 },
  { x: 760, y: 150, r: 1.5 },
  { x: 30, y: 260, r: 2 },
  { x: 150, y: 300, r: 1.5 },
  { x: 330, y: 290, r: 2 },
  { x: 560, y: 300, r: 1.5 },
  { x: 700, y: 280, r: 2.5 },
];

const RIDGE_LINE_POINTS = [
  "0,220 90,150 170,200 260,120 350,190 440,110 530,185 620,125 710,195 800,140",
  "0,280 100,220 190,265 290,200 380,260 470,205 570,262 660,215 760,255 800,230",
  "0,340 120,300 220,330 330,285 440,325 550,290 660,330 800,300",
];

export function JourneyWorldBackdrop({ kind }: { kind: JourneyBackdropKind }) {
  return (
    <svg
      aria-hidden="true"
      focusable="false"
      viewBox={`0 0 ${BACKDROP_VIEW_WIDTH} ${BACKDROP_VIEW_HEIGHT}`}
      preserveAspectRatio="xMidYMid slice"
      fill="currentColor"
      className="pointer-events-none absolute inset-0 h-full w-full text-[var(--journey-ink)] opacity-[0.12]"
    >
      {renderBackdropArt(kind)}
    </svg>
  );
}

function renderBackdropArt(kind: JourneyBackdropKind): ReactNode {
  switch (kind) {
    case "walls":
      return (
        <>
          <rect
            x="0"
            y={WALL_TOP_Y}
            width={BACKDROP_VIEW_WIDTH}
            height={BACKDROP_VIEW_HEIGHT - WALL_TOP_Y}
          />
          {MERLON_XS.map((x) => (
            <rect
              key={x}
              x={x}
              y={WALL_TOP_Y - MERLON_SIZE}
              width={MERLON_SIZE}
              height={MERLON_SIZE}
            />
          ))}
        </>
      );
    case "leaves":
      return LEAF_CELLS.map((cell) => (
        <ellipse
          key={cell.key}
          cx={cell.x}
          cy={cell.y}
          rx={LEAF_RADIUS_X}
          ry={LEAF_RADIUS_Y}
          transform={`rotate(${cell.rotation} ${cell.x} ${cell.y})`}
        />
      ));
    case "stars":
      return STAR_FIELD.map((star) => (
        <circle key={`${star.x}-${star.y}`} cx={star.x} cy={star.y} r={star.r} />
      ));
    case "ridges":
      return RIDGE_LINE_POINTS.map((points) => (
        <polyline
          key={points}
          points={points}
          fill="none"
          stroke="currentColor"
          strokeWidth={RIDGE_STROKE_WIDTH}
          strokeLinejoin="round"
        />
      ));
    default: {
      const unhandledKind: never = kind;
      return unhandledKind;
    }
  }
}
