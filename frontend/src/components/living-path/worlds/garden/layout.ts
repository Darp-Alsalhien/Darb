import { Vector3 } from "three";

import type { PathLayout } from "../../engine/types";
import { curvePath } from "../../engine/three/path";

type Spec = {
  controls: [number, number][];
  halfW: number;
  zFront: number;
  zBack: number;
  fountain: number;
  pavilion: number;
  scale: number;
  /** z of the flower parterre rows, between the arms of the channel. */
  beds: number[];
};

const WIDE: Spec = {
  controls: [
    [-14.5, 10], [-7, 10.3], [0, 9.8], [7, 10.3], [13, 9.9], [15.6, 7.2], [13, 4.6], [6, 4.3], [-1, 4.8],
    [-8, 4.3], [-13, 4.6], [-15.6, 1.8], [-13, -1], [-6, -1.3], [1, -0.8], [8, -1.3], [13, -1], [15.4, -3.8],
    [13, -6.3], [7, -6.6], [2.2, -6.2], [0, -7.6],
  ],
  halfW: 18.6,
  zFront: 13,
  zBack: -20,
  fountain: -11.4,
  pavilion: -16.8,
  scale: 1.18,
  beds: [7.3, 1.7, -3.8, -10.6, -13.8],
};

const TALL: Spec = {
  controls: [
    [-7, 13], [0, 13.3], [6, 13], [8.2, 10.6], [6, 8.2], [0, 7.8], [-6, 8.2], [-8.2, 5.6], [-6, 3.1], [0, 2.8],
    [6, 3.1], [8.2, 0.6], [6, -1.9], [0, -2.3], [-6, -1.9], [-8.2, -4.4], [-6, -6.9], [-2.2, -7], [0, -9.6],
  ],
  halfW: 10.4,
  zFront: 15.6,
  zBack: -21,
  fountain: -13,
  pavilion: -17.8,
  scale: 0.94,
  beds: [10.5, 5.4, 0.3, -4.5, -11, -14],
};

export type GardenLayout = PathLayout & Omit<Spec, "controls" | "fountain" | "pavilion"> & {
  /** -1 in RTL, where everything is mirrored. */
  side: 1 | -1;
  fountain: Vector3;
  pavilion: Vector3;
};

export function build({ tall, rtl }: { tall: boolean; rtl: boolean }): GardenLayout {
  const { controls, fountain, pavilion, ...spec } = tall ? TALL : WIDE;
  const { stations, line } = curvePath(controls.map(([x, z]) => [x, 0, z]), rtl);
  const { halfW, zFront, zBack, scale } = spec;
  const bounds = [-1, 1].flatMap((s) => [
    new Vector3(s * halfW, -3, zFront),
    new Vector3(s * halfW, 2.6, zBack),
    new Vector3(s * halfW, 0, zFront),
  ]);
  bounds.push(new Vector3(0, 11 * scale, pavilion), ...stations.map((p) => p.clone().setY(2.8)));
  return {
    ...spec,
    stations,
    line,
    bounds,
    side: rtl ? -1 : 1,
    fountain: new Vector3(0, 0, fountain),
    pavilion: new Vector3(0, 0, pavilion),
  };
}
