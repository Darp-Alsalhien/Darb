import { MathUtils, Vector3 } from "three";

import { defineWorld, STATIONS, type Shot } from "../../engine/types";
import { lineAt } from "../../engine/three/path";
import { build, type SummitLayout } from "./layout";
import { Scene } from "./Scene";
import { Stations } from "./Stations";

const at = new Vector3();

/** Looking in from the open side of the mountain, so rock is never in the way. */
function facing(point: Vector3, distance: number, x: number, rise: number): Shot {
  const target = point.clone().setY(point.y + 1.2);
  return { target, position: new Vector3(target.x + x, target.y + rise, target.z + distance) };
}

export default defineWorld<SummitLayout>({
  build,
  camera: {
    fov: 36,
    pitch: (tall) => MathUtils.degToRad(tall ? 11 : 8),
    headroom: 0.02,
    lean: 0.06,
    follow: (layout, u) => {
      lineAt(layout.line, u + 0.02, at);
      return facing(at, 18, -layout.side * 4 * (1 - u), 3.5);
    },
    closeUp: (layout, station, u) => {
      // Both the new gate and the one its light runs down to; wider at the summit, for the crown.
      const top = station === STATIONS - 1;
      at.lerpVectors(layout.stations[station], layout.stations[Math.max(0, station - 1)], 0.4);
      if (top) at.y += 1.8;
      const distance = (layout.summit > 22 ? 23 : 18) * (top ? 1.35 : 1);
      return facing(at, distance, layout.side * MathUtils.lerp(-6, 5, u), MathUtils.lerp(2.4, 4, u));
    },
  },
  lift: () => 1.15,
  accent: "#ffd58a",
  // A bright sky: full-strength light washes the gate out.
  ceremony: { strength: 0.15 },
  Scene,
  Stations,
});
