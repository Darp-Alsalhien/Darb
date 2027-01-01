import { CatmullRomCurve3, Vector3 } from "three";

import { STATIONS } from "../types";

/**
 * 30 stations and a dense line along a smooth curve through the controls.
 * In RTL x is mirrored. `place` may set each point's height.
 */
export function curvePath(
  controls: [number, number, number][],
  rtl: boolean,
  place: (point: Vector3) => Vector3 = (point) => point,
) {
  const curve = new CatmullRomCurve3(
    controls.map(([x, y, z]) => new Vector3(rtl ? -x : x, y, z)),
  );
  curve.arcLengthDivisions = 600;
  return {
    stations: curve.getSpacedPoints(STATIONS - 1).map(place),
    line: curve.getSpacedPoints(360).map(place),
  };
}

/** Point at u (0-1) along an evenly spaced line. */
export function lineAt(line: Vector3[], u: number, out: Vector3): Vector3 {
  const x = Math.min(1, Math.max(0, u)) * (line.length - 1);
  const i = Math.min(line.length - 2, Math.floor(x));
  return out.lerpVectors(line[i], line[i + 1], x - i);
}

/** The same pseudo-random sequence (0-1) on every run. */
export function seeded(seed: number) {
  let state = seed % 2147483647 || 1;
  return () => (state = (state * 16807) % 2147483647) / 2147483647;
}
