import { MathUtils, Vector3 } from "three";

import { defineWorld, type Shot } from "../../engine/types";
import { lineAt } from "../../engine/three/path";
import { build, LIFT, type StarsLayout } from "./layout";
import { Scene } from "./Scene";
import { Stations } from "./Stations";

const reach = (overview: Shot) => overview.position.distanceTo(overview.target);

export default defineWorld<StarsLayout>({
  build,
  camera: {
    fov: 38,
    pitch: () => MathUtils.degToRad(2),
    lean: 0.03,
    headroom: 0.01,
    // Both flights stay well in front of the ring, ahead of every floating shard.
    follow: (layout, u, overview) => {
      const target = lineAt(layout.line, u + 0.03, new Vector3());
      target.y += LIFT;
      const position = target.clone().add(new Vector3(-target.x * 0.2, -1.5, reach(overview) * 0.34));
      return { position, target };
    },
    closeUp: (layout, station, u, overview) => {
      const target = layout.stations[station].clone();
      target.y += LIFT;
      const distance = reach(overview) * 0.33;
      const yaw = -0.4 + u * 0.8;
      const position = target
        .clone()
        .add(new Vector3(Math.sin(yaw) * distance, -0.08 * distance, Math.cos(yaw) * distance));
      return { position, target };
    },
  },
  lift: () => LIFT,
  accent: "#ffd98a",
  // Ground rings are seen edge-on from this level camera.
  ceremony: { rings: false },
  Scene,
  Stations,
});
