import type { FlatLayout, LayoutKind } from "../../engine/types";
import { ringPoint } from "./ring";

/** viewBox width and height, ring radii, and the size of one station. */
export const FLAT = {
  wide: { width: 1600, height: 900, rx: 690, ry: 372, unit: 1.6 },
  tall: { width: 800, height: 1000, rx: 325, ry: 425, unit: 1.3 },
  compact: { width: 900, height: 300, rx: 405, ry: 118, unit: 0.95 },
} as const;

export function flatRing(kind: LayoutKind, rtl: boolean): FlatLayout {
  const { width, height, rx, ry } = FLAT[kind];
  const stations = Array.from({ length: 30 }, (_, i) => {
    const [x, y] = ringPoint(i);
    return { x: width / 2 + x * rx * (rtl ? -1 : 1), y: height / 2 - y * ry };
  });
  return { width, height, stations, path: stations.map((p, i) => `${i ? "L" : "M"}${p.x.toFixed(1)} ${p.y.toFixed(1)}`).join("") };
}
