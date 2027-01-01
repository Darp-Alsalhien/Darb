export const TREASURE_CODES = [
  "FIRST_RECITATION", "RECITATIONS_25", "RECITATIONS_100",
  "STREAK_7", "STREAK_30", "STREAK_100",
  "EXCELLENT_10", "EXCELLENT_50",
  "GOALS_5", "GOALS_20", "GOALS_ON_TIME_5",
  "JUZ_1", "JUZ_5", "JUZ_10", "JUZ_15", "JUZ_20", "JUZ_25", "JUZ_30",
  "PERFECT_WEEK", "COMEBACK", "ACTIVE_WEEKS_8",
  "AWARD_MEMORIZATION", "AWARD_ATTENDANCE", "AWARD_RECITATION", "AWARD_COMPETITION", "AWARD_MILESTONE",
] as const;

export type TreasureCode = (typeof TREASURE_CODES)[number];

export type TreasureFamily = "voice" | "flame" | "craft" | "aim" | "path" | "heart" | "award";

export function familyOf(code: TreasureCode): TreasureFamily {
  if (code.startsWith("AWARD")) return "award";
  if (code.startsWith("JUZ")) return "path";
  if (code.includes("RECITATION")) return "voice";
  if (code.startsWith("STREAK")) return "flame";
  if (code.startsWith("EXCELLENT")) return "craft";
  if (code.startsWith("GOALS")) return "aim";
  return "heart";
}

/** How grand the unlocking is: 1 modest, 3 the grandest. */
export function tierOf(code: TreasureCode): 1 | 2 | 3 {
  if (code === "JUZ_30" || code === "STREAK_100" || code === "RECITATIONS_100") return 3;
  const small = ["FIRST_RECITATION", "STREAK_7", "EXCELLENT_10", "GOALS_5", "JUZ_1", "JUZ_5", "PERFECT_WEEK", "COMEBACK"];
  return small.includes(code) ? 1 : 2;
}

export function clampProgress(progress: number): number {
  return Number.isFinite(progress) ? Math.min(1, Math.max(0, progress)) : 0;
}
