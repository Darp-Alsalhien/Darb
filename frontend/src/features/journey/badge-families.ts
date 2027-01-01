import type { BadgeCode, JourneyBadge } from "./types/index.ts";

export const BADGE_FAMILIES: Record<string, BadgeCode[]> = {
  VOICE: ["FIRST_RECITATION", "RECITATIONS_25", "RECITATIONS_100"],
  FLAME: ["STREAK_7", "STREAK_30", "STREAK_100"],
  CRAFT: ["EXCELLENT_10", "EXCELLENT_50"],
  AIM: ["GOALS_5", "GOALS_20", "GOALS_ON_TIME_5"],
  PATH: ["JUZ_1", "JUZ_5", "JUZ_10", "JUZ_15", "JUZ_20", "JUZ_25", "JUZ_30"],
  HEART: ["PERFECT_WEEK", "COMEBACK", "ACTIVE_WEEKS_8"],
};

/** The unearned badge closest to being earned. */
export function nextBadge(badges: JourneyBadge[]): JourneyBadge | undefined {
  return badges
    .filter((b) => !b.earned)
    .sort(
      (a, b) =>
        b.progress / b.target - a.progress / a.target ||
        a.target - a.progress - (b.target - b.progress),
    )[0];
}

/** Family order, then the order above; codes this build does not know go last. */
export function groupBadges(badges: JourneyBadge[]) {
  const known = Object.values(BADGE_FAMILIES).flat();
  return [
    ...Object.entries(BADGE_FAMILIES).map(([family, codes]) => ({
      family,
      badges: codes.flatMap((code) => badges.filter((b) => b.code === code)),
    })),
    { family: "OTHER", badges: badges.filter((b) => !known.includes(b.code)) },
  ].filter((group) => group.badges.length > 0);
}
