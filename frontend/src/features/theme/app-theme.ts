export type AppTheme = "light" | "dark";

export const APP_THEME_STORAGE_KEY = "darb.app-theme";

const listeners = new Set<(theme: AppTheme) => void>();

function readStoredTheme(): AppTheme | null {
  try {
    const value = localStorage.getItem(APP_THEME_STORAGE_KEY);
    if (value === "light" || value === "dark") return value;
  } catch {
    // ignore storage access errors (private mode, SSR)
  }
  return null;
}

export function getAppTheme(): AppTheme {
  return readStoredTheme() ?? "light";
}

export function applyAppTheme(theme: AppTheme): void {
  if (typeof document === "undefined") return;
  document.documentElement.classList.toggle("dark", theme === "dark");
}

export function setAppTheme(theme: AppTheme): void {
  try {
    localStorage.setItem(APP_THEME_STORAGE_KEY, theme);
  } catch {
    // ignore storage write errors
  }
  applyAppTheme(theme);
  for (const listener of listeners) {
    listener(theme);
  }
}

export function subscribeAppTheme(
  listener: (theme: AppTheme) => void,
): () => void {
  listeners.add(listener);
  return () => {
    listeners.delete(listener);
  };
}

/** Apply persisted theme before first paint (call from main.tsx). */
export function bootAppTheme(): AppTheme {
  const theme = getAppTheme();
  applyAppTheme(theme);
  return theme;
}
