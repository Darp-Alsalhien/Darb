import type { FlatWorld } from "../../engine/types";
import { flatPath, type FlatSpec } from "../../engine/flat";
import { Art, Preview } from "./Fallback";

// A switchback up the face of the mountain.
const CLIMB: FlatSpec = {
  wide: {
    width: 1600,
    height: 900,
    controls: [[150, 790], [600, 808], [1100, 775], [1390, 705], [1150, 628], [700, 620], [340, 588], [370, 500], [700, 472], [1040, 456], [1180, 390], [920, 345], [580, 345], [580, 272], [860, 265], [950, 215], [800, 195]],
  },
  tall: {
    width: 800,
    height: 1000,
    controls: [[80, 920], [400, 945], [690, 888], [590, 805], [220, 790], [130, 695], [390, 660], [660, 640], [620, 548], [330, 540], [200, 465], [380, 418], [580, 398], [520, 322], [320, 318], [300, 245], [410, 215]],
  },
  compact: {
    width: 900,
    height: 300,
    controls: [[50, 262], [300, 275], [580, 258], [815, 235], [650, 195], [330, 205], [210, 158], [400, 138], [660, 148], [580, 98], [380, 100], [450, 62]],
  },
};

export const flat: FlatWorld = {
  layout: (kind, rtl) => flatPath(CLIMB, kind, rtl),
  Art,
  Preview,
};
