import { MathUtils, Vector3 } from "three";

import { defineWorld, type Shot } from "../../engine/types";
import { orbit } from "../../engine/three/camera";
import { lineAt } from "../../engine/three/path";
import { build, type GardenLayout } from "./layout";
import { Scene } from "./Scene";
import { Stations } from "./Stations";

/** The arrival and ceremony cameras stay high, so no tree or wall can come between. */
function near(target: Vector3, overview: Shot, share: number, pitch: number, yaw: number): Shot {
  const distance = overview.position.distanceTo(overview.target) * share;
  return { target, position: orbit(target, distance, pitch, yaw, new Vector3()) };
}

export default defineWorld<GardenLayout>({
  build,
  camera: {
    fov: 32,
    pitch: (tall) => MathUtils.degToRad(tall ? 52 : 38),
    lean: 0.03,
    headroom: 0.04,
    follow: (layout, u, overview) => {
      const target = lineAt(layout.line, u, new Vector3()).setY(1);
      return near(target, overview, 0.42, 0.74, layout.side * 0.32 * Math.cos(Math.PI * u));
    },
    closeUp: (layout, station, u, overview) => {
      const target = layout.stations[station].clone().setY(1.7);
      return near(target, overview, 0.33, 0.76, layout.side * (u - 0.5) * 0.9);
    },
  },
  lift: (tall) => (tall ? 1.25 : 1.15),
  accent: "#d9357c",
  Scene,
  Stations,
});
