export type MushafPlateTheme = "day" | "night";

export const MUSHAF_PLATE_THEME_STORAGE_KEY = "darb.mushaf-plate-theme";

const listeners = new Set<(theme: MushafPlateTheme) => void>();

function readStoredTheme(): MushafPlateTheme | null {
  try {
    const value = localStorage.getItem(MUSHAF_PLATE_THEME_STORAGE_KEY);
    if (value === "day" || value === "night") return value;
  } catch {
    // ignore storage access errors
  }
  return null;
}

export function getMushafPlateTheme(): MushafPlateTheme {
  return readStoredTheme() ?? "day";
}

export function setMushafPlateTheme(theme: MushafPlateTheme): void {
  try {
    localStorage.setItem(MUSHAF_PLATE_THEME_STORAGE_KEY, theme);
  } catch {
    // ignore storage write errors
  }
  for (const listener of listeners) {
    listener(theme);
  }
}

export function subscribeMushafPlateTheme(
  listener: (theme: MushafPlateTheme) => void,
): () => void {
  listeners.add(listener);
  return () => {
    listeners.delete(listener);
  };
}
