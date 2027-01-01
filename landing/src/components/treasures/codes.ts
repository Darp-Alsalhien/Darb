import type { TreasureCode } from "@/vendor/treasury/codes";

/** The treasures shown here; `have`/`target` are the example student's progress. */
export const EXAMPLES: { code: TreasureCode; have: number; target: number }[] = [
  { code: "JUZ_5", have: 5, target: 5 },
  { code: "STREAK_7", have: 7, target: 7 },
  { code: "PERFECT_WEEK", have: 1, target: 1 },
  { code: "FIRST_RECITATION", have: 1, target: 1 },
  { code: "JUZ_1", have: 1, target: 1 },
  { code: "COMEBACK", have: 3, target: 3 },
  { code: "RECITATIONS_25", have: 18, target: 25 },
  { code: "EXCELLENT_10", have: 6, target: 10 },
  { code: "GOALS_5", have: 2, target: 5 },
  { code: "STREAK_30", have: 7, target: 30 },
  { code: "JUZ_10", have: 7, target: 10 },
  { code: "JUZ_30", have: 7, target: 30 },
];
