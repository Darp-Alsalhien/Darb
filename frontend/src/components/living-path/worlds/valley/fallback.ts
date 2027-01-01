import type { FlatWorld } from "../../engine/types";
import { DEFAULT_FLAT, flatPath } from "../../engine/flat";
import { Art, Preview } from "./Fallback";

export const flat: FlatWorld = {
  layout: (kind, rtl) => flatPath(DEFAULT_FLAT, kind, rtl),
  Art,
  Preview,
};
