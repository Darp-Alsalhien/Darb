/** Shared by the 3D and SVG sides: the constellation ring and the six star patterns. */

/**
 * Station i (may be fractional) on an open unit ring: it starts left of the
 * bottom, climbs, crosses the top and ends right of the bottom. y points up.
 */
export function ringPoint(i: number): [number, number] {
  const angle = ((258 - (i / 29) * 336) * Math.PI) / 180;
  // Uneven radii, so it reads as a constellation and not a clock face.
  const k = 1 + 0.045 * Math.sin(i * 2.4) + 0.025 * Math.cos(i * 4.1);
  return [Math.cos(angle) * k, Math.sin(angle) * k];
}

export type Segment = [number, number, number, number];

/** Join every vertex of a regular n-gon to the one `step` places on. */
function star(n: number, step: number, r: number, turn = 0): Segment[] {
  const at = (i: number) => {
    const a = ((i / n) * 2 + turn) * Math.PI;
    return [Math.cos(a) * r, Math.sin(a) * r];
  };
  return Array.from({ length: n }, (_, i) => {
    const [a, b] = at(i);
    const [c, d] = at(i + step);
    return [a, b, c, d];
  });
}

/** A closed outline alternating between two radii. */
function zigzag(points: number, outer: number, inner: number): Segment[] {
  const at = (i: number) => {
    const a = (i / points) * Math.PI;
    const r = i % 2 ? inner : outer;
    return [Math.cos(a) * r, Math.sin(a) * r];
  };
  return Array.from({ length: points * 2 }, (_, i) => [...at(i), ...at(i + 1)] as Segment);
}

/** One pattern per group of five, radius about 1; nested they make the rosette. */
export const PATTERNS: Segment[][] = [
  [...star(8, 2, 1), ...star(8, 3, 0.54, 0.125), ...star(8, 1, 0.22)],
  [...star(8, 3, 1), ...star(8, 1, 0.707), ...zigzag(8, 0.46, 0.25)],
  [...star(16, 6, 1), ...star(16, 1, 0.53), ...zigzag(8, 1.12, 0.92)],
  [...zigzag(16, 1, 0.74), ...zigzag(16, 0.86, 0.6), ...star(8, 1, 0.6)],
  [...star(16, 3, 1), ...star(16, 1, 0.86), ...zigzag(8, 1.1, 0.7)],
  [...zigzag(32, 1.05, 0.93), ...star(16, 2, 0.91), ...star(32, 1, 1.09)],
];

/** Outer radius of each pattern once nested, as a share of the largest. */
export const NEST = [0.25, 0.39, 0.53, 0.68, 0.82, 1];
