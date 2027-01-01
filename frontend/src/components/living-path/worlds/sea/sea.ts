import { MathUtils, Vector3 } from "three";

import { defineWorld, STATIONS, type Shot } from "../../engine/types";
import { lineAt } from "../../engine/three/path";
import { build, type SeaLayout } from "./layout";
import { Scene } from "./Scene";
import { Stations } from "./Stations";

const at = new Vector3();

/** From the open near side and well above the masts, so nothing gets in the way. */
function above(point: Vector3, x: number, rise: number, back: number): Shot {
  const target = point.clone().setY(1);
  return { target, position: new Vector3(target.x + x, target.y + rise, target.z + back) };
}

export default defineWorld<SeaLayout>({
  build,
  camera: {
    fov: 40,
    pitch: (tall) => MathUtils.degToRad(tall ? 33 : 22),
    headroom: 0.2,
    lean: 0.05,
    follow: (layout, u) => {
      lineAt(layout.line, u + 0.02, at);
      return above(at, -layout.side * 4 * (1 - u), 7.5, 14);
    },
    closeUp: (layout, station, u) => {
      at.lerpVectors(layout.stations[Math.max(0, station - 1)], layout.stations[station], 0.7);
      const far = station === STATIONS - 1 ? 1.35 : 1;
      return above(at, layout.side * MathUtils.lerp(-5, 4, u), 6 * far, 12 * far);
    },
  },
  lift: () => 1.15,
  accent: "#8fffe6",
  // The full-strength flash hides the new beacon against this bright water.
  ceremony: { strength: 0.12 },
  Scene,
  Stations,
});
