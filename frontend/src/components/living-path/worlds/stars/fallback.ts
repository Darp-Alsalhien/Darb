import type { FlatLayout, FlatWorld, LayoutKind } from "../../engine/types";
import { Art, Preview } from "./Fallback";
import { flatRing } from "./flatRing";

export const flat: FlatWorld = {
  layout: (kind: LayoutKind, rtl: boolean): FlatLayout => flatRing(kind, rtl),
  Art,
  Preview,
};
