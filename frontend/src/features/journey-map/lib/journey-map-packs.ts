export type JourneyMapPackId =
  | "defensive"
  | "garden"
  | "constellation"
  | "mountain";

export const JOURNEY_MAP_PACK_IDS = [
  "defensive",
  "garden",
  "constellation",
  "mountain",
] as const satisfies readonly JourneyMapPackId[];

export const DEFAULT_JOURNEY_MAP_PACK: JourneyMapPackId = "defensive";

export const JOURNEY_MAP_PACK_SETTINGS_KEY = "journeyMapPack";

export type JourneyBackdropKind = "walls" | "leaves" | "stars" | "ridges";

export const JOURNEY_PACK_VAR_NAMES = [
  "--journey-bg",
  "--journey-card",
  "--journey-card-ink",
  "--journey-fill",
  "--journey-path",
  "--journey-stamp",
  "--journey-sprout",
  "--journey-gate",
  "--journey-self",
  "--journey-peer",
  "--journey-ink",
] as const;

export interface JourneyMapPack {
  id: JourneyMapPackId;
  cssVars: Record<string, string>;
  backdrop: JourneyBackdropKind;
}

export const JOURNEY_MAP_PACKS: Record<JourneyMapPackId, JourneyMapPack> = {
  defensive: {
    id: "defensive",
    backdrop: "walls",
    cssVars: {
      "--journey-bg": "#1a2332",
      "--journey-card": "#2d3a4f",
      "--journey-card-ink": "#f2f6fb",
      "--journey-fill": "#656557",
      "--journey-path": "#8faf7a",
      "--journey-stamp": "#e8c86a",
      "--journey-sprout": "#a3c792",
      "--journey-gate": "#dfb291",
      "--journey-self": "#6ec8ff",
      "--journey-peer": "#a8d8ff",
      "--journey-ink": "#dce7f5",
    },
  },
  garden: {
    id: "garden",
    backdrop: "leaves",
    cssVars: {
      "--journey-bg": "#e8f0e4",
      "--journey-card": "#fbfdf7",
      "--journey-card-ink": "#1e2a1a",
      "--journey-fill": "#c2cdbc",
      "--journey-path": "#5a7a4a",
      "--journey-stamp": "#3d5c32",
      "--journey-sprout": "#66751d",
      "--journey-gate": "#9d602f",
      "--journey-self": "#2a6b8a",
      "--journey-peer": "#6a9a7a",
      "--journey-ink": "#1e2a1a",
    },
  },
  constellation: {
    id: "constellation",
    backdrop: "stars",
    cssVars: {
      "--journey-bg": "#0b1020",
      "--journey-card": "#151c30",
      "--journey-card-ink": "#e8eef8",
      "--journey-fill": "#57595e",
      "--journey-path": "#7a8fb8",
      "--journey-stamp": "#f0e6c8",
      "--journey-sprout": "#7fd1b9",
      "--journey-gate": "#d4c49a",
      "--journey-self": "#9ec9ff",
      "--journey-peer": "#9ab0d4",
      "--journey-ink": "#e8eef8",
    },
  },
  mountain: {
    id: "mountain",
    backdrop: "ridges",
    cssVars: {
      "--journey-bg": "#ebe4d8",
      "--journey-card": "#f7f2e9",
      "--journey-card-ink": "#1a1510",
      "--journey-fill": "#c0b9af",
      "--journey-path": "#6b5a48",
      "--journey-stamp": "#3f3428",
      "--journey-sprout": "#566a39",
      "--journey-gate": "#8b4518",
      "--journey-self": "#2c4a6e",
      "--journey-peer": "#7a6a58",
      "--journey-ink": "#1a1510",
    },
  },
};

export function parseJourneyMapPackId(raw: unknown): JourneyMapPackId {
  if (typeof raw === "string" && (JOURNEY_MAP_PACK_IDS as readonly string[]).includes(raw)) {
    return raw as JourneyMapPackId;
  }
  return DEFAULT_JOURNEY_MAP_PACK;
}

export function parseJourneyMapPackFromMosqueSettings(
  settings: string | null | undefined,
): JourneyMapPackId {
  if (!settings?.trim()) return DEFAULT_JOURNEY_MAP_PACK;
  try {
    const parsed = JSON.parse(settings) as Record<string, unknown>;
    return parseJourneyMapPackId(parsed[JOURNEY_MAP_PACK_SETTINGS_KEY]);
  } catch {
    return DEFAULT_JOURNEY_MAP_PACK;
  }
}

export function mergeJourneyMapPackIntoSettings(
  settings: string | null | undefined,
  packId: JourneyMapPackId,
): string {
  let base: Record<string, unknown> = {};
  if (settings?.trim()) {
    try {
      const parsed = JSON.parse(settings) as unknown;
      if (parsed && typeof parsed === "object" && !Array.isArray(parsed)) {
        base = { ...(parsed as Record<string, unknown>) };
      }
    } catch {
      base = {};
    }
  }
  base[JOURNEY_MAP_PACK_SETTINGS_KEY] = packId;
  return JSON.stringify(base);
}
