import { BOARD_COLUMNS, BOARD_ROWS, JUZ_COUNT, boardCellForJuz, juzAtBoardCell } from "./journey-grid.ts";
import type { JourneyBackdropKind } from "./journey-map-packs.ts";

export const BOARD_VIEW_WIDTH = 600;
export const BOARD_VIEW_HEIGHT = 560;
export const BOARD_CELL_SIZE = 100;
/** The start tile sits above row 0; the 5 rows below it fill the rest of the view box. */
export const BOARD_TOP = 60;
/**
 * Radius of the invisible hit circle: 92 units = 45 CSS px when the board is 294 px wide,
 * which is what a 360 px phone measured in the real app shell (padding + card + border).
 * Neighbouring nodes are 100 units apart, so 46 keeps the circles from overlapping.
 */
export const NODE_HIT_RADIUS = 46;

export interface Point {
  x: number;
  y: number;
}

export function juzNodeCenter(juz: number): Point {
  const { row, col } = boardCellForJuz(juz);
  return {
    x: col * BOARD_CELL_SIZE + BOARD_CELL_SIZE / 2,
    y: BOARD_TOP + row * BOARD_CELL_SIZE + BOARD_CELL_SIZE / 2,
  };
}

/** Bottom edge of the start tile; the road begins here and runs into juz 1. */
export const START_ANCHOR: Point = { x: juzNodeCenter(1).x, y: BOARD_TOP - 2 };

/** Road anchors in walking order: the start tile, then juz 1..30. */
export function roadAnchors(): Point[] {
  return [START_ANCHOR, ...Array.from({ length: JUZ_COUNT }, (_, index) => juzNodeCenter(index + 1))];
}

const CATMULL_ROM_TENSION = 6;

function format(value: number): string {
  return String(Math.round(value * 10) / 10);
}

/** Catmull-Rom spline through the anchors, written as cubic Bezier segments. */
export function smoothRoadPath(points: readonly Point[]): string {
  if (points.length < 2) {
    return "";
  }
  const segments = [`M${format(points[0].x)} ${format(points[0].y)}`];
  for (let index = 0; index < points.length - 1; index++) {
    const before = points[Math.max(index - 1, 0)];
    const from = points[index];
    const to = points[index + 1];
    const after = points[Math.min(index + 2, points.length - 1)];
    const c1 = {
      x: from.x + (to.x - before.x) / CATMULL_ROM_TENSION,
      y: from.y + (to.y - before.y) / CATMULL_ROM_TENSION,
    };
    const c2 = {
      x: to.x - (after.x - from.x) / CATMULL_ROM_TENSION,
      y: to.y - (after.y - from.y) / CATMULL_ROM_TENSION,
    };
    segments.push(
      `C${format(c1.x)} ${format(c1.y)} ${format(c2.x)} ${format(c2.y)} ${format(to.x)} ${format(to.y)}`,
    );
  }
  return segments.join("");
}

/** Share of the road (0..1, chord length) walked when each anchor is reached. */
export function roadFractions(points: readonly Point[]): number[] {
  const cumulative = [0];
  for (let index = 1; index < points.length; index++) {
    const step = Math.hypot(points[index].x - points[index - 1].x, points[index].y - points[index - 1].y);
    cumulative.push(cumulative[index - 1] + step);
  }
  const total = cumulative[cumulative.length - 1] || 1;
  return cumulative.map((distance) => distance / total);
}

/** Furthest juz in which any half page has been assessed; 0 when the journey has not begun. */
export function furthestJuzWithProgress(
  cards: readonly { juz: number; assessedHalves: number }[],
): number {
  return cards.reduce((furthest, card) => (card.assessedHalves > 0 ? Math.max(furthest, card.juz) : furthest), 0);
}

const MILESTONE_INTERVAL = 5;
export const LANDMARK_VARIANTS = 3;
const MILESTONE_VARIANT = LANDMARK_VARIANTS - 1;

/** Every fifth juz gets the grand landmark; the others alternate between two small ones. */
export function landmarkVariant(juz: number): number {
  return juz % MILESTONE_INTERVAL === 0 ? MILESTONE_VARIANT : juz % MILESTONE_VARIANT;
}

export function landmarkVariantSymbolId(world: JourneyBackdropKind, variant: number): string {
  return `journey-board-landmark-${world}-${variant}`;
}

export function landmarkSymbolId(world: JourneyBackdropKind, juz: number): string {
  return landmarkVariantSymbolId(world, landmarkVariant(juz));
}

export function decorSymbolId(world: JourneyBackdropKind, variant: number): string {
  return `journey-board-decor-${world}-${variant}`;
}

export interface DecorSlot extends Point {
  variant: number;
}

const DECOR_OFFSET_Y = 26;
export const DECOR_VARIANTS = 3;

/**
 * Scenery sits in the open pockets between neighbouring nodes, alternately above and
 * below the road, so it never covers a juz target.
 */
export function decorSlots(): DecorSlot[] {
  const slots: DecorSlot[] = [];
  for (let row = 0; row < BOARD_ROWS; row++) {
    for (let gap = 1; gap < BOARD_COLUMNS; gap++) {
      const above = (row + gap) % 2 === 0;
      slots.push({
        x: gap * BOARD_CELL_SIZE,
        y: BOARD_TOP + row * BOARD_CELL_SIZE + BOARD_CELL_SIZE / 2 + (above ? -DECOR_OFFSET_Y : DECOR_OFFSET_Y),
        variant: (row * BOARD_COLUMNS + gap) % DECOR_VARIANTS,
      });
    }
  }
  return slots;
}

/** Thin lines that tie each node to a neighbour in the row below, drawn as one path. */
export function constellationPath(): string {
  const segments: string[] = [];
  for (let juz = 1; juz <= JUZ_COUNT; juz++) {
    const { row, col } = boardCellForJuz(juz);
    const sideStep = col < BOARD_COLUMNS - 1 ? 1 : -1;
    const targetCol = (row + col) % 2 === 0 ? col : col + sideStep;
    const target = juzAtBoardCell({ row: row + 1, col: targetCol });
    if (target === null) {
      continue;
    }
    const from = juzNodeCenter(juz);
    const to = juzNodeCenter(target);
    segments.push(`M${from.x} ${from.y}L${to.x} ${to.y}`);
  }
  return segments.join("");
}
