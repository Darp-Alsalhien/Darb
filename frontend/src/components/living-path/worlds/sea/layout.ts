import { Vector3, Vector4 } from "three";

import type { PathLayout } from "../../engine/types";
import { curvePath } from "../../engine/three/path";

type Controls = [number, number, number][];

// Switchbacks over open water, station 1 near the viewer, the last one by the lighthouse.
const WIDE: Controls = [[-14, 0, 8], [-5, 0, 9.6], [6, 0, 8.6], [13, 0, 5.4], [8, 0, 1.6], [-2, 0, 2.2], [-11, 0, 0.6], [-13, 0, -4.4], [-6, 0, -7], [2, 0, -5.6], [9, 0, -7.6]];
const TALL: Controls = [[-6, 0, 12], [1, 0, 13], [7, 0, 10], [3, 0, 6], [-4, 0, 6], [-7, 0, 1.5], [-1, 0, -0.5], [6, 0, -1.5], [6.6, 0, -6.5], [0, 0, -7.5], [-6, 0, -10], [-3, 0, -14], [3, 0, -14]];

export type SeaLayout = PathLayout & {
  /** -1 in RTL, where everything is mirrored. */
  side: 1 | -1;
  tall: boolean;
  /** The great lighthouse beyond the last station. */
  tower: Vector3;
  /** The ceremony's wave of light: x, z, age in seconds (negative when idle). */
  pulse: { value: Vector4 };
  /** The dhow's place on the path as a station index, -1 before the first. */
  sail: { value: number };
};

export function build({ tall, rtl }: { tall: boolean; rtl: boolean }): SeaLayout {
  const side = rtl ? -1 : 1;
  const { stations, line } = curvePath(tall ? TALL : WIDE, rtl);
  const tower = new Vector3(side * (tall ? 6.4 : 15.2), 0, tall ? -15.5 : -9.6);
  const bounds = [
    ...stations.flatMap((p) => [p.clone().setZ(p.z + 1.2), p.clone().setY(2.4)]),
    tower.clone().setY(tall ? 5 : 6),
  ];
  return { stations, line, bounds, side, tall, tower, pulse: { value: new Vector4(0, 0, -1, 0) }, sail: { value: -1 } };
}
