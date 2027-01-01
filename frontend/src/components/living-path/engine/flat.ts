import { STATIONS, type FlatLayout, type LayoutKind, type Point } from "./types";

export type FlatSpec = Record<LayoutKind, { width: number; height: number; controls: [number, number][] }>;

function catmullRom(p0: number, p1: number, p2: number, p3: number, t: number) {
  return (
    0.5 *
    (2 * p1 +
      (p2 - p0) * t +
      (2 * p0 - 5 * p1 + 4 * p2 - p3) * t * t +
      (3 * p1 - p0 - 3 * p2 + p3) * t * t * t)
  );
}

function sampleCurve(controls: [number, number][], steps: number): Point[] {
  const out: Point[] = [];
  const at = (i: number) => controls[Math.min(controls.length - 1, Math.max(0, i))];
  for (let s = 0; s < controls.length - 1; s++) {
    const [a, b, c, d] = [at(s - 1), at(s), at(s + 1), at(s + 2)];
    for (let k = 0; k < steps; k++) {
      const t = k / steps;
      out.push({
        x: catmullRom(a[0], b[0], c[0], d[0], t),
        y: catmullRom(a[1], b[1], c[1], d[1], t),
      });
    }
  }
  const last = controls[controls.length - 1];
  out.push({ x: last[0], y: last[1] });
  return out;
}

/** Points spaced evenly by arc length along a polyline. */
function spaced(line: Point[], count: number): Point[] {
  const lengths = [0];
  for (let i = 1; i < line.length; i++) {
    lengths.push(
      lengths[i - 1] + Math.hypot(line[i].x - line[i - 1].x, line[i].y - line[i - 1].y),
    );
  }
  const total = lengths[lengths.length - 1];
  let j = 1;
  return Array.from({ length: count }, (_, n) => {
    const target = (total * n) / (count - 1);
    while (j < line.length - 1 && lengths[j] < target) j++;
    const t = (target - lengths[j - 1]) / (lengths[j] - lengths[j - 1] || 1);
    return {
      x: line[j - 1].x + (line[j].x - line[j - 1].x) * t,
      y: line[j - 1].y + (line[j].y - line[j - 1].y) * t,
    };
  });
}

/** A winding SVG path with 30 stations. In RTL every x is mirrored. */
export function flatPath(spec: FlatSpec, kind: LayoutKind, rtl: boolean): FlatLayout {
  const { width, height, controls } = spec[kind];
  const line = sampleCurve(controls, 24).map((p) => (rtl ? { x: width - p.x, y: p.y } : p));
  return {
    width,
    height,
    path: line.map((p, i) => `${i ? "L" : "M"}${p.x.toFixed(1)} ${p.y.toFixed(1)}`).join(""),
    stations: spaced(line, STATIONS),
  };
}

export const DEFAULT_FLAT: FlatSpec = {
  wide: {
    width: 1600,
    height: 900,
    controls: [
      [110, 800], [520, 835], [1050, 790], [1420, 690], [1250, 560], [760, 570],
      [300, 550], [170, 420], [420, 330], [820, 370], [1090, 300], [1240, 255],
    ],
  },
  tall: {
    width: 800,
    height: 1000,
    controls: [
      [90, 920], [450, 945], [710, 850], [520, 745], [180, 730], [90, 620],
      [330, 535], [640, 545], [710, 430], [480, 355], [210, 360], [150, 265],
      [390, 225],
    ],
  },
  compact: {
    width: 900,
    height: 300,
    controls: [
      [45, 240], [115, 80], [190, 240], [265, 80], [340, 240], [415, 80],
      [490, 240], [565, 80], [640, 240], [715, 130],
    ],
  },
};
