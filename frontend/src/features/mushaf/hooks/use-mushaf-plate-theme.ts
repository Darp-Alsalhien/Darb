import { useEffect, useState } from "react";

import {
  getMushafPlateTheme,
  setMushafPlateTheme,
  subscribeMushafPlateTheme,
  type MushafPlateTheme,
} from "../lib/mushaf-plate-theme.ts";

export function useMushafPlateTheme(): [
  MushafPlateTheme,
  (theme: MushafPlateTheme) => void,
] {
  const [theme, setTheme] = useState<MushafPlateTheme>(() =>
    getMushafPlateTheme(),
  );

  useEffect(() => subscribeMushafPlateTheme(setTheme), []);

  return [theme, setMushafPlateTheme];
}
