import type { FlatSpec } from "../../engine/flat";
import type { LayoutKind, Point } from "../../engine/types";

// The same switchbacks as in 3D. Every station lies well below the horizon, so all of them stand on water.
export const SPEC: FlatSpec = {
  wide: {
    width: 1600,
    height: 900,
    controls: [[80, 825], [600, 852], [1150, 818], [1480, 720], [1300, 615], [750, 602], [260, 590], [100, 475], [330, 382], [800, 378], [1260, 358]],
  },
  tall: {
    width: 800,
    height: 1000,
    controls: [[100, 948], [450, 972], [725, 895], [560, 790], [200, 785], [65, 690], [300, 615], [630, 620], [735, 510], [520, 430], [200, 430], [75, 355], [230, 300], [530, 305]],
  },
  compact: {
    width: 900,
    height: 300,
    controls: [[50, 262], [400, 273], [760, 262], [855, 228], [740, 198], [420, 202], [130, 196], [48, 160], [150, 130], [450, 136], [745, 126]],
  },
};

export const CARD: FlatSpec = {
  ...SPEC,
  compact: {
    width: 500,
    height: 300,
    controls: [[20, 262], [200, 272], [390, 255], [430, 210], [300, 188], [110, 196], [55, 148], [190, 124], [390, 130]],
  },
};

export const HORIZON: Record<LayoutKind, number> = { wide: 250, tall: 225, compact: 72 };

/** Foot of the great lighthouse, as shares of width and height. */
export const TOWER: Record<LayoutKind, Point> = {
  wide: { x: 0.912, y: 0.37 },
  tall: { x: 0.855, y: 0.29 },
  compact: { x: 0.93, y: 0.41 },
};
