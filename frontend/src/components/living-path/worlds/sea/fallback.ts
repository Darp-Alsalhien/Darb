import type { FlatWorld } from "../../engine/types";
import { flatPath } from "../../engine/flat";
import { Art, Preview } from "./Fallback";
import { SPEC } from "./spec";

export const flat: FlatWorld = {
  layout: (kind, rtl) => flatPath(SPEC, kind, rtl),
  Art,
  Preview,
};
