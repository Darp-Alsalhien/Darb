import type { FlatWorld } from "../../engine/types";
import { flatPath, type FlatSpec } from "../../engine/flat";
import { Art, Preview } from "./Fallback";

const SPEC: FlatSpec = {
  wide: {
    width: 1600,
    height: 900,
    controls: [
      [170, 800], [800, 820], [1350, 795], [1470, 700], [1320, 615], [800, 605], [270, 615], [130, 520],
      [270, 440], [800, 430], [1320, 440], [1460, 355], [1340, 285], [1040, 280],
    ],
  },
  tall: {
    width: 800,
    height: 1000,
    controls: [
      [90, 910], [400, 925], [680, 900], [730, 810], [590, 750], [240, 755], [80, 685], [160, 600], [400, 590],
      [640, 600], [735, 520], [600, 455], [240, 460], [90, 385], [190, 315], [390, 310],
    ],
  },
  compact: {
    width: 900,
    height: 300,
    controls: [
      [45, 255], [300, 268], [600, 250], [830, 262], [855, 190], [700, 160], [400, 178], [140, 170], [60, 112],
      [200, 90], [450, 108], [620, 92],
    ],
  },
};

export const flat: FlatWorld = {
  layout: (kind, rtl) => flatPath(SPEC, kind, rtl),
  Art,
  Preview,
};
