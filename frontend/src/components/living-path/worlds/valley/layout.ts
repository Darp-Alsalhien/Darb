import { MathUtils, Vector3 } from "three";

import type { PathLayout } from "../../engine/types";
import { curvePath } from "../../engine/three/path";

const RISE = 3.2;

const WIDE = {
  controls: [
    [-16, 9], [-6, 10.2], [6, 9], [15, 6.5], [11, 3], [1, 3], [-10, 2.6],
    [-15, -0.8], [-9, -4.4], [0, -3.4], [5, -6], [8, -8.5],
  ],
  mosque: [13, -11],
  mosqueScale: 1.2,
  lanternScale: 1.25,
};

const TALL = {
  controls: [
    [-9, 13], [0.5, 14.4], [9, 11.5], [4.5, 8.3], [-4.5, 8], [-9.4, 4.8],
    [-3, 2], [6, 2.6], [9.4, -0.8], [3, -3.8], [-6, -3.4], [-9, -7],
    [-2.5, -8.8],
  ],
  mosque: [3.5, -12.5],
  mosqueScale: 1.3,
  lanternScale: 1.55,
};

export type ValleyLayout = PathLayout & {
  /** -1 in RTL, where everything is mirrored. */
  side: 1 | -1;
  heightAt: (z: number) => number;
  mosque: Vector3;
  mosqueScale: number;
  lanternScale: number;
  zNear: number;
  zFar: number;
};

export function build({ tall, rtl }: { tall: boolean; rtl: boolean }): ValleyLayout {
  const spec = tall ? TALL : WIDE;
  const side = rtl ? -1 : 1;
  const zNear = Math.max(...spec.controls.map((c) => c[1]));
  const zFar = spec.mosque[1];
  const heightAt = (z: number) =>
    RISE * MathUtils.smoothstep((zNear - z) / (zNear - zFar), 0, 1);

  const { stations, line } = curvePath(
    spec.controls.map(([x, z]) => [x, 0, z]),
    rtl,
    (p) => p.setY(heightAt(p.z)),
  );
  const mosque = new Vector3(spec.mosque[0] * side, heightAt(zFar), zFar);
  const s = spec.mosqueScale;

  const bounds = [
    ...stations.flatMap((p) => [p, p.clone().setY(p.y + 2 * spec.lanternScale)]),
    mosque.clone().add(new Vector3(side * 4 * s, 9.6 * s, 0)),
    mosque.clone().add(new Vector3(-side * 3.4 * s, 0, 1.6 * s)),
    mosque.clone().add(new Vector3(side * 4.8 * s, 0, 1.6 * s)),
  ];

  return {
    stations, line, bounds, side, heightAt, mosque, zNear, zFar,
    mosqueScale: s,
    lanternScale: spec.lanternScale,
  };
}
