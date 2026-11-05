import { useEffect, useState } from "react";

import {
  getAppTheme,
  setAppTheme,
  subscribeAppTheme,
  type AppTheme,
} from "./app-theme.ts";

export function useAppTheme(): [AppTheme, (theme: AppTheme) => void] {
  const [theme, setTheme] = useState<AppTheme>(() => getAppTheme());

  useEffect(() => subscribeAppTheme(setTheme), []);

  return [theme, setAppTheme];
}
