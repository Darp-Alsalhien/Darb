import { MathUtils, Vector3 } from "three";

import type { PathLayout } from "../../engine/types";
import { curvePath } from "../../engine/three/path";

type Spec = {
  /** Switchback across the camera side, as [x, y]. */
  controls: [number, number][];
  summit: number;
  /** Half width and half depth gained per unit below the summit. */
  wide: number;
  deep: number;
  gate: number;
};

const WIDE: Spec = {
  controls: [
    [-16, 0], [-8, 0.2], [2, 0.5], [11, 1.1], [15.5, 2.7], [11.5, 4.4], [3, 4.8], [-6, 5.2],
    [-12, 6.2], [-11, 8.2], [-5, 8.8], [2, 9.2], [8.2, 10], [7.4, 11.9], [2, 12.6], [-3.6, 13.1],
    [-4.2, 14.8], [0.6, 15.5],
  ],
  summit: 19.6,
  wide: 1.02,
  deep: 0.56,
  gate: 1.3,
};

const TALL: Spec = {
  controls: [
    [-8.6, 0], [0, 0.4], [7.6, 1.2], [8.6, 3], [3, 4], [-5.8, 4.8], [-7.6, 6.8], [-2.5, 7.8],
    [5.4, 8.6], [6.8, 10.6], [2, 11.6], [-4.6, 12.4], [-5.6, 14.4], [-1, 15.4], [3.8, 16.2],
    [4.2, 18.2], [0, 19], [-2.8, 20], [0, 22],
  ],
  summit: 26.5,
  wide: 0.52,
  deep: 0.34,
  gate: 1.2,
};

export type SummitLayout = PathLayout & {
  /** -1 in RTL, where everything is mirrored. */
  side: 1 | -1;
  summit: number;
  gate: number;
  /** Mountain point at angle theta (0 faces the camera) and height y. */
  surface: (theta: number, y: number, out: Vector3) => Vector3;
  /** The same, found from x on the camera side. */
  front: (x: number, y: number, out: Vector3) => Vector3;
};

export function build({ tall, rtl }: { tall: boolean; rtl: boolean }): SummitLayout {
  const spec = tall ? TALL : WIDE;
  const side = rtl ? -1 : 1;
  const { summit } = spec;
  const half = (y: number) => 0.5 + Math.max(0, summit - y) * spec.wide;
  const depth = (y: number) => 0.4 + Math.max(0, summit - y) * spec.deep;

  const flat = curvePath(spec.controls.map(([x, y]) => [x, y, 0]), rtl);

  /** Ridges and gullies; never proud of the path, so it cannot be buried. */
  const surface = (theta: number, y: number, out: Vector3) => {
    const a = theta * side;
    let n = 1 + 0.09 * Math.sin(a * 7 + y * 0.55) + 0.06 * Math.sin(a * 13 - y * 1.1) + 0.04 * Math.sin(y * 1.9 + a * 3);
    const x = half(y) * Math.sin(theta) * n;
    if (Math.cos(theta) > 0 && flat.line.some((p) => (p.x - x) ** 2 + (p.y - y) ** 2 < 9)) n = Math.min(n, 0.99);
    return out.set(half(y) * Math.sin(theta) * n, y, depth(y) * Math.cos(theta) * n);
  };
  const front = (x: number, y: number, out: Vector3) =>
    surface(Math.asin(MathUtils.clamp(x / half(y), -0.96, 0.96)), y, out);

  const lay = (p: Vector3) =>
    p.setZ(depth(p.y) * Math.sqrt(Math.max(0.1, 1 - (p.x / half(p.y)) ** 2)) + 1.1);
  const stations = flat.stations.map(lay);
  const line = flat.line.map(lay);

  const reach = tall ? 9.6 : 18.5;
  const bounds = [
    ...stations.flatMap((p) => [p, p.clone().setY(p.y + 2.2 * spec.gate)]),
    new Vector3(0, summit + 4.4, 0),
    new Vector3(-reach, -2, depth(0)),
    new Vector3(reach, -2, depth(0)),
  ];

  return { stations, line, bounds, side, summit, gate: spec.gate, surface, front };
}
