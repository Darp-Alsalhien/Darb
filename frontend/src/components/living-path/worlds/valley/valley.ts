import { MathUtils } from "three";

import { defineWorld } from "../../engine/types";
import { build, type ValleyLayout } from "./layout";
import { Scene } from "./Scene";
import { Stations } from "./Stations";

export default defineWorld<ValleyLayout>({
  build,
  camera: {
    fov: 34,
    pitch: (tall) => MathUtils.degToRad(tall ? 40 : 27),
    headroom: 0.13,
  },
  lift: (tall) => (tall ? 1.7 : 1.4),
  accent: "#ffc94d",
  Scene,
  Stations,
});
