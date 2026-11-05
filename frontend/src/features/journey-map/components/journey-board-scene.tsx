import type { CSSProperties, ReactNode } from "react";
import {
  BOARD_CELL_SIZE,
  BOARD_TOP,
  BOARD_VIEW_HEIGHT,
  BOARD_VIEW_WIDTH,
  constellationPath,
  decorSlots,
  decorSymbolId,
  landmarkVariantSymbolId,
} from "../lib/journey-board-layout.ts";
import type { JourneyBackdropKind } from "../lib/journey-map-packs.ts";

export const LANDMARK_WIDTH = 56;
export const LANDMARK_HEIGHT = 36;
const DECOR_WIDTH = 30;
const DECOR_HEIGHT = 34;
// Row 0..3 each end in a turn; the wall/hedge/channel lies on the boundary below that row.
const BOUNDARY_ROWS = [0, 1, 2, 3] as const;
const TOP_STRIP_BASELINE = BOARD_TOP - 2;

const GROUND_ID = "journey-board-ground";
const RUB_EL_HIZB_ID = "journey-board-rub-el-hizb";
const BORDER_ID = "journey-board-arabesque";

type Token = "bg" | "card" | "ink" | "path" | "stamp" | "sprout" | "gate" | "self" | "peer";

// Every colour is a journey token, so each pack recolours the scene without a second palette.
const tint = (token: Token, percent: number) =>
  `color-mix(in srgb, var(--journey-${token}) ${percent}%, transparent)`;
const fillOf = (token: Token, percent = 100): CSSProperties => ({ fill: tint(token, percent) });
const lineOf = (token: Token, percent: number, width: number): CSSProperties => ({
  fill: "none",
  stroke: tint(token, percent),
  strokeWidth: width,
  strokeLinecap: "round",
  strokeLinejoin: "round",
});

function boundaryY(row: number): number {
  return BOARD_TOP + (row + 1) * BOARD_CELL_SIZE;
}

/** The road crosses a boundary at the side where its row ends; that is where gates and bridges go. */
function turnX(row: number): number {
  return row % 2 === 0 ? BOARD_CELL_SIZE / 2 : BOARD_VIEW_WIDTH - BOARD_CELL_SIZE / 2;
}

// Four-point concave star: the twinkle used for night skies and for small sparkles.
function sparkle(cx: number, cy: number, radius: number): string {
  return `M${cx} ${cy - radius}Q${cx} ${cy} ${cx + radius} ${cy}Q${cx} ${cy} ${cx} ${cy + radius}Q${cx} ${cy} ${cx - radius} ${cy}Q${cx} ${cy} ${cx} ${cy - radius}Z`;
}

function SceneFrame({ top, bottom }: { top: Token; bottom: Token }) {
  return (
    <>
      <defs>
        <linearGradient id={GROUND_ID} x1="0" y1="0" x2="0" y2="1">
          <stop offset="0" style={{ stopColor: `color-mix(in srgb, var(--journey-${top}) 22%, var(--journey-bg))` }} />
          <stop offset="1" style={{ stopColor: `color-mix(in srgb, var(--journey-${bottom}) 14%, var(--journey-bg))` }} />
        </linearGradient>
        {/* Rub el hizb: two overlapping squares make the eight-point star. */}
        <pattern id={RUB_EL_HIZB_ID} width="40" height="40" patternUnits="userSpaceOnUse">
          <path d="M12 12H28V28H12Z M20 7L33 20L20 33L7 20Z" style={lineOf("ink", 11, 1)} />
        </pattern>
        <pattern id={BORDER_ID} width="20" height="12" patternUnits="userSpaceOnUse">
          <path d="M0 6Q5 0 10 6T20 6" style={lineOf("ink", 30, 1.4)} />
          <path d="M10 3L13 6L10 9L7 6Z" style={fillOf("stamp", 45)} />
        </pattern>
      </defs>
      <rect width={BOARD_VIEW_WIDTH} height={BOARD_VIEW_HEIGHT} rx="28" fill={`url(#${GROUND_ID})`} />
      <rect width={BOARD_VIEW_WIDTH} height={BOARD_VIEW_HEIGHT} rx="28" fill={`url(#${RUB_EL_HIZB_ID})`} />
      <rect x="6" y="6" width={BOARD_VIEW_WIDTH - 12} height={BOARD_VIEW_HEIGHT - 12} rx="23" style={lineOf("ink", 24, 2)} />
      <rect x="26" y="0" width={BOARD_VIEW_WIDTH - 52} height="12" fill={`url(#${BORDER_ID})`} />
      <rect x="26" y={BOARD_VIEW_HEIGHT - 12} width={BOARD_VIEW_WIDTH - 52} height="12" fill={`url(#${BORDER_ID})`} />
    </>
  );
}

function SymbolDef({ id, width, height, children }: { id: string; width: number; height: number; children: ReactNode }) {
  return (
    <symbol id={id} viewBox={`0 0 ${width} ${height}`}>
      {children}
    </symbol>
  );
}

function Landmark({ world, variant, children }: { world: JourneyBackdropKind; variant: number; children: ReactNode }) {
  return (
    <SymbolDef id={landmarkVariantSymbolId(world, variant)} width={LANDMARK_WIDTH} height={LANDMARK_HEIGHT}>
      {children}
    </SymbolDef>
  );
}

function Decor({ world, variant, children }: { world: JourneyBackdropKind; variant: number; children: ReactNode }) {
  return (
    <SymbolDef id={decorSymbolId(world, variant)} width={DECOR_WIDTH} height={DECOR_HEIGHT}>
      {children}
    </SymbolDef>
  );
}

function DecorLayer({ world }: { world: JourneyBackdropKind }) {
  return (
    <>
      {decorSlots().map((slot) => (
        <use
          key={`${slot.x}-${slot.y}`}
          href={`#${decorSymbolId(world, slot.variant)}`}
          x={slot.x - DECOR_WIDTH / 2}
          y={slot.y - DECOR_HEIGHT / 2}
          width={DECOR_WIDTH}
          height={DECOR_HEIGHT}
        />
      ))}
    </>
  );
}

function skylinePath(): string {
  const dome = (x: number, r: number) =>
    `M${x - r} ${TOP_STRIP_BASELINE}V${TOP_STRIP_BASELINE - r * 0.6}Q${x - r} ${TOP_STRIP_BASELINE - r * 1.7} ${x} ${TOP_STRIP_BASELINE - r * 1.7}Q${x + r} ${TOP_STRIP_BASELINE - r * 1.7} ${x + r} ${TOP_STRIP_BASELINE - r * 0.6}V${TOP_STRIP_BASELINE}Z`;
  const minaret = (x: number) =>
    `M${x - 3} ${TOP_STRIP_BASELINE}V26L${x} 12L${x + 3} 26V${TOP_STRIP_BASELINE}Z M${x - 5.5} 32H${x + 5.5}V35H${x - 5.5}Z`;
  return [30, 86, 140, 196, 250, 304, 360, 414]
    .map((x, index) => (index % 3 === 1 ? minaret(x) : dome(x, index % 2 === 0 ? 15 : 11)))
    .join("");
}

function WallsScene() {
  const world = "walls";
  return (
    <>
      <SceneFrame top="path" bottom="ink" />
      <defs>
        <pattern id="journey-board-battlement" width="24" height="100" patternUnits="userSpaceOnUse">
          <path d="M0 50H14V58H0Z" style={fillOf("ink", 30)} />
          <path d="M0 58H24V76H0Z" style={fillOf("ink", 30)} />
          <path d="M0 67H24M12 58V67" style={lineOf("ink", 16, 1)} />
        </pattern>
        <SymbolDef id="journey-board-wall-gate" width={44} height={40}>
          <path d="M0 40V14Q0 0 22 0Q44 0 44 14V40Z" style={fillOf("ink", 38)} />
          <path d="M10 40V21Q10 10 22 10Q34 10 34 21V40Z" style={fillOf("bg", 85)} />
        </SymbolDef>
        <Landmark world={world} variant={0}>
          <path d="M10 36V24Q10 6 28 6Q46 6 46 24V36Z" style={fillOf("ink", 34)} />
          <path d="M28 6V0" style={lineOf("stamp", 70, 2)} />
          <path d="M10 26H46V30H10Z" style={fillOf("stamp", 55)} />
        </Landmark>
        <Landmark world={world} variant={1}>
          <path d="M4 36V9H11V14H16V9H23V14H28V9H35V14H40V9H47V14H52V36Z" style={fillOf("ink", 34)} />
          <path d="M24 36V27Q24 21 28 21Q32 21 32 27V36Z" style={fillOf("bg", 80)} />
        </Landmark>
        <Landmark world={world} variant={2}>
          <path d="M16 36V22Q16 5 28 5Q40 5 40 22V36Z" style={fillOf("ink", 36)} />
          <path d="M4 36V14L7 6L10 14V36Z M46 36V14L49 6L52 14V36Z" style={fillOf("ink", 36)} />
          <path d="M16 24H40V27H16Z" style={fillOf("stamp", 65)} />
        </Landmark>
        <Decor world={world} variant={0}>
          <path d="M5 14V6H10V9H13V6H17V9H20V6H25V14H23V34H7V14Z" style={fillOf("ink", 32)} />
          <path d="M12 34V26Q12 22 15 22Q18 22 18 26V34Z" style={fillOf("bg", 80)} />
        </Decor>
        <Decor world={world} variant={1}>
          <path d="M13 34V19H11L15 2L19 19H17V34Z M10 22H20V25H10Z" style={fillOf("ink", 34)} />
        </Decor>
        <Decor world={world} variant={2}>
          <path d="M4 34V22H26V34Z M6 22Q6 9 15 9Q24 9 24 22Z" style={fillOf("ink", 32)} />
          <path d="M15 9V2" style={lineOf("stamp", 65, 1.6)} />
        </Decor>
      </defs>
      <path d={skylinePath()} style={fillOf("ink", 15)} />
      {BOUNDARY_ROWS.map((row) => (
        <g key={row}>
          <rect
            x={row % 2 === 0 ? turnX(row) + 30 : 0}
            y={boundaryY(row) - 12}
            width={BOARD_VIEW_WIDTH - BOARD_CELL_SIZE / 2 - 30}
            height="40"
            fill="url(#journey-board-battlement)"
          />
          <use href="#journey-board-wall-gate" x={turnX(row) - 22} y={boundaryY(row) - 24} width="44" height="40" />
        </g>
      ))}
      <DecorLayer world={world} />
    </>
  );
}

function scallopPath(y: number, radius: number): string {
  const bumps = Math.ceil(BOARD_VIEW_WIDTH / (radius * 2));
  return `M0 ${y + 14}V${y}${`a${radius} ${radius} 0 0 1 ${radius * 2} 0`.repeat(bumps)}V${y + 14}Z`;
}

function waterPath(y: number): string {
  const steps = BOARD_VIEW_WIDTH / 75;
  let path = `M0 ${y}Q37.5 ${y - 10} 75 ${y}`;
  for (let step = 2; step <= steps; step++) {
    path += `T${step * 75} ${y}`;
  }
  return path;
}

function GardenScene() {
  const world = "leaves";
  return (
    <>
      <SceneFrame top="sprout" bottom="path" />
      <defs>
        <pattern id="journey-board-blossoms" width="64" height="64" patternUnits="userSpaceOnUse">
          <circle cx="10" cy="14" r="2.2" style={fillOf("gate", 45)} />
          <circle cx="44" cy="30" r="2" style={fillOf("stamp", 45)} />
          <circle cx="26" cy="54" r="2.4" style={fillOf("peer", 55)} />
        </pattern>
        <Landmark world={world} variant={0}>
          <path d="M6 36Q4 20 16 18Q18 6 30 8Q42 8 42 18Q54 20 50 36Z" style={fillOf("sprout", 55)} />
          <path d="M18 24a2.5 2.5 0 1 0 5 0a2.5 2.5 0 1 0-5 0M34 20a2.5 2.5 0 1 0 5 0a2.5 2.5 0 1 0-5 0" style={fillOf("gate", 75)} />
        </Landmark>
        <Landmark world={world} variant={1}>
          <path d="M10 36V22Q10 6 28 6Q46 6 46 22V36" style={lineOf("sprout", 75, 4)} />
          <path d="M14 18a2.5 2.5 0 1 0 5 0a2.5 2.5 0 1 0-5 0M36 10a2.5 2.5 0 1 0 5 0a2.5 2.5 0 1 0-5 0M40 24a2.5 2.5 0 1 0 5 0a2.5 2.5 0 1 0-5 0" style={fillOf("gate", 80)} />
        </Landmark>
        <Landmark world={world} variant={2}>
          <path d="M4 22L28 4L52 22Z" style={fillOf("gate", 60)} />
          <path d="M10 22V36M28 22V36M46 22V36" style={lineOf("ink", 40, 3)} />
          <path d="M24 26a4 4 0 1 0 8 0a4 4 0 1 0-8 0" style={fillOf("stamp", 75)} />
        </Landmark>
        <Decor world={world} variant={0}>
          <path d="M15 3a8 8 0 0 1 7 12a8 8 0 0 1-14 0a8 8 0 0 1 7-12Z" style={fillOf("sprout", 60)} />
          <path d="M13 21H17V34H13Z" style={fillOf("gate", 55)} />
        </Decor>
        <Decor world={world} variant={1}>
          <path d="M15 34V17" style={lineOf("sprout", 70, 2)} />
          <path d="M15 6a5 5 0 1 0 0 10a5 5 0 1 0 0-10Z" style={fillOf("gate", 70)} />
        </Decor>
        <Decor world={world} variant={2}>
          <path d="M15 34V14" style={lineOf("ink", 45, 2)} />
          <path d="M9 4H21L23 14H7Z" style={fillOf("stamp", 75)} />
        </Decor>
      </defs>
      <rect width={BOARD_VIEW_WIDTH} height={BOARD_VIEW_HEIGHT} rx="28" fill="url(#journey-board-blossoms)" />
      {BOUNDARY_ROWS.map((row) =>
        row % 2 === 0 ? (
          <path key={row} d={scallopPath(boundaryY(row) - 8, 9)} style={fillOf("sprout", 38)} />
        ) : (
          <g key={row}>
            <path d={waterPath(boundaryY(row) + 4)} style={lineOf("self", 45, 9)} />
            <path d={waterPath(boundaryY(row) + 4)} style={{ ...lineOf("card", 50, 1.6), strokeDasharray: "6 9" }} />
          </g>
        ),
      )}
      <DecorLayer world={world} />
    </>
  );
}

function StarsScene() {
  const world = "stars";
  return (
    <>
      <SceneFrame top="self" bottom="path" />
      <defs>
        <radialGradient id="journey-board-nebula-a">
          <stop offset="0" style={{ stopColor: tint("self", 42) }} />
          <stop offset="1" style={{ stopColor: tint("self", 0) }} />
        </radialGradient>
        <radialGradient id="journey-board-nebula-b">
          <stop offset="0" style={{ stopColor: tint("gate", 36) }} />
          <stop offset="1" style={{ stopColor: tint("gate", 0) }} />
        </radialGradient>
        <pattern id="journey-board-dust-near" width="97" height="83" patternUnits="userSpaceOnUse">
          <circle cx="12" cy="20" r="1.2" style={fillOf("ink", 70)} />
          <circle cx="58" cy="9" r="1" style={fillOf("ink", 55)} />
          <circle cx="80" cy="60" r="1.4" style={fillOf("ink", 65)} />
          <circle cx="34" cy="68" r="1" style={fillOf("ink", 50)} />
        </pattern>
        <pattern id="journey-board-dust-far" width="151" height="127" patternUnits="userSpaceOnUse">
          <circle cx="30" cy="40" r="1.8" style={fillOf("stamp", 70)} />
          <circle cx="110" cy="22" r="1.5" style={fillOf("ink", 60)} />
          <circle cx="90" cy="100" r="2" style={fillOf("stamp", 60)} />
        </pattern>
        <Landmark world={world} variant={0}>
          <path d={`${sparkle(28, 18, 15)}${sparkle(10, 27, 8)}${sparkle(46, 25, 9)}`} style={fillOf("stamp", 78)} />
        </Landmark>
        <Landmark world={world} variant={1}>
          <circle cx="28" cy="22" r="13" style={fillOf("gate", 60)} />
          <ellipse cx="28" cy="22" rx="23" ry="6" transform="rotate(-18 28 22)" style={lineOf("ink", 55, 2)} />
        </Landmark>
        <Landmark world={world} variant={2}>
          <path d="M30 3A17 17 0 1 0 30 37Q12 20 30 3Z" style={fillOf("stamp", 85)} />
          <path d={sparkle(44, 14, 10)} style={fillOf("self", 90)} />
        </Landmark>
        <Decor world={world} variant={0}>
          <path d={sparkle(15, 17, 12)} style={fillOf("stamp", 75)} />
        </Decor>
        <Decor world={world} variant={1}>
          <path d="M19 4A13 13 0 1 0 19 30Q6 17 19 4Z" style={fillOf("stamp", 70)} />
        </Decor>
        <Decor world={world} variant={2}>
          <path d="M8 10H22V24H8Z M15 3L27 17L15 31L3 17Z" style={fillOf("sprout", 45)} />
        </Decor>
      </defs>
      <ellipse cx="170" cy="190" rx="230" ry="130" fill="url(#journey-board-nebula-a)" />
      <ellipse cx="440" cy="420" rx="250" ry="140" fill="url(#journey-board-nebula-b)" />
      <rect width={BOARD_VIEW_WIDTH} height={BOARD_VIEW_HEIGHT} rx="28" fill="url(#journey-board-dust-near)" />
      <rect width={BOARD_VIEW_WIDTH} height={BOARD_VIEW_HEIGHT} rx="28" fill="url(#journey-board-dust-far)" />
      <path d="M72 14A20 20 0 1 0 72 54Q44 34 72 14Z" style={fillOf("stamp", 55)} />
      <path d={constellationPath()} style={{ ...lineOf("ink", 26, 1.2), strokeDasharray: "3 6" }} />
      <DecorLayer world={world} />
    </>
  );
}

function ridgeCaps(peaks: readonly (readonly [number, number])[]): string {
  return peaks
    .map(([x, y]) => `M${x} ${y}L${x - 14} ${y + 17}L${x - 6} ${y + 13}L${x} ${y + 21}L${x + 6} ${y + 13}L${x + 14} ${y + 17}Z`)
    .join("");
}

function RidgesScene() {
  const world = "ridges";
  const farRidge = "M0 150L60 108L110 140L190 70L270 135L340 92L420 140L500 84L560 128L600 100V560H0Z";
  const midRidge = "M0 300L80 250L150 292L240 226L330 290L410 240L500 292L600 236V560H0Z";
  const nearRidge = "M0 450L90 408L170 442L270 392L360 446L450 410L540 450L600 420V560H0Z";
  return (
    <>
      <SceneFrame top="gate" bottom="ink" />
      <defs>
        <SymbolDef id="journey-board-cave" width={48} height={40}>
          <path d="M0 40Q4 10 24 6Q44 10 48 40Z" style={fillOf("ink", 32)} />
          <path d="M14 40V28Q14 18 24 18Q34 18 34 28V40Z" style={fillOf("bg", 85)} />
        </SymbolDef>
        <Landmark world={world} variant={0}>
          <path d="M4 36L28 4L52 36Z" style={fillOf("ink", 34)} />
          <path d="M28 4L21 16L25 13L28 18L31 13L35 16Z" style={fillOf("card", 92)} />
        </Landmark>
        <Landmark world={world} variant={1}>
          <path d="M10 36L18 14L26 36Z M24 36L33 8L42 36Z M36 36L43 18L50 36Z" style={fillOf("sprout", 62)} />
        </Landmark>
        <Landmark world={world} variant={2}>
          <path d="M2 36L26 12L36 22L42 16L54 36Z" style={fillOf("ink", 38)} />
          <path d="M26 12L19 22L24 19L28 24L32 19L36 22Z" style={fillOf("card", 92)} />
          <path d="M26 12V2" style={lineOf("ink", 60, 1.6)} />
          <path d="M26 2L38 5L26 8Z" style={fillOf("gate", 90)} />
        </Landmark>
        <Decor world={world} variant={0}>
          <path d="M15 2L24 16H19L26 26H4L11 16H6Z" style={fillOf("sprout", 62)} />
          <path d="M13 26H17V34H13Z" style={fillOf("gate", 55)} />
        </Decor>
        <Decor world={world} variant={1}>
          <path d="M2 34L15 8L28 34Z" style={fillOf("ink", 30)} />
          <path d="M15 8L11 16L15 14L19 16Z" style={fillOf("card", 92)} />
        </Decor>
        <Decor world={world} variant={2}>
          <path d="M4 34Q6 22 15 22Q24 22 26 34Z M9 22Q10 14 15 14Q20 14 21 22Z" style={fillOf("ink", 34)} />
        </Decor>
      </defs>
      <circle cx="400" cy="30" r="30" style={fillOf("stamp", 18)} />
      <circle cx="400" cy="30" r="19" style={fillOf("stamp", 60)} />
      <path d="M96 36a14 9 0 1 0 28 0a10 8 0 0 0-14-8a14 9 0 0 0-14 8Z M230 30a14 9 0 1 0 28 0a10 8 0 0 0-14-8a14 9 0 0 0-14 8Z" style={fillOf("card", 70)} />
      <path d={farRidge} style={fillOf("ink", 9)} />
      <path d={ridgeCaps([[190, 70], [340, 92], [500, 84]])} style={fillOf("card", 92)} />
      <path d={midRidge} style={fillOf("ink", 11)} />
      <path d={nearRidge} style={fillOf("ink", 14)} />
      <use href="#journey-board-cave" x="14" y="16" width="48" height="40" />
      <DecorLayer world={world} />
    </>
  );
}

export function JourneyBoardScene({ world }: { world: JourneyBackdropKind }) {
  return (
    <g aria-hidden="true" pointerEvents="none">
      {renderWorld(world)}
    </g>
  );
}

function renderWorld(world: JourneyBackdropKind): ReactNode {
  switch (world) {
    case "walls":
      return <WallsScene />;
    case "leaves":
      return <GardenScene />;
    case "stars":
      return <StarsScene />;
    case "ridges":
      return <RidgesScene />;
    default: {
      const unhandledWorld: never = world;
      return unhandledWorld;
    }
  }
}
