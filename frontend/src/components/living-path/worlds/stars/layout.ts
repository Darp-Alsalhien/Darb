import { Vector3 } from "three";

import { STATIONS } from "../../engine/types";
import type { PathLayout } from "../../engine/types";
import { ringPoint } from "./ring";

export const LIFT = 0.8;

export type StarsLayout = PathLayout & {
  /** -1 in RTL, where everything is mirrored. */
  side: 1 | -1;
  rx: number;
  ry: number;
  /** Size of one station. */
  size: number;
  /** Radius of the finished rosette. */
  rosette: number;
};

export function build({ tall, rtl }: { tall: boolean; rtl: boolean }): StarsLayout {
  const side = rtl ? -1 : 1;
  const rx = tall ? 8.6 : 16;
  const ry = tall ? 11.2 : 8.4;
  // Stations and line sit LIFT below the drawn stars: the engine adds it back.
  const stations = Array.from({ length: STATIONS }, (_, i) => {
    const [x, y] = ringPoint(i);
    return new Vector3(x * rx * side, y * ry - LIFT, Math.sin(i * 0.9) * 1.3);
  });
  // Straight runs from star to star, as in a constellation.
  const line = [stations[0]];
  for (let i = 0; i < STATIONS - 1; i++) {
    for (let k = 1; k <= 12; k++) line.push(stations[i].clone().lerp(stations[i + 1], k / 12));
  }
  const pad = tall ? 0.9 : 1.2;
  const bounds = stations.flatMap((p) => [
    p.clone().add(new Vector3(-pad, LIFT - pad, 0)),
    p.clone().add(new Vector3(pad, LIFT + pad, 0)),
  ]);
  return { stations, line, bounds, side, rx, ry, size: tall ? 0.86 : 1, rosette: tall ? 6.3 : 6.4 };
}
