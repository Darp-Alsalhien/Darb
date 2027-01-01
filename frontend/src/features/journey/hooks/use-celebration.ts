import { useEffect, useState } from "react";

import type { BadgeCode, Journey } from "../types/index.ts";

/** `badges` is kept in the order this browser saw them earned, oldest first. */
type Seen = { juz: number; level: number; badges: BadgeCode[] };

export type CelebrationNews = {
  juz?: number;
  level?: number;
  badges: BadgeCode[];
};

const storageKey = (studentId: string) => `darb.journey.seen.${studentId}`;

function readSeen(studentId: string): Seen | null {
  try {
    const value = JSON.parse(
      localStorage.getItem(storageKey(studentId)) ?? "null",
    ) as Seen | null;
    return value && Array.isArray(value.badges) ? value : null;
  } catch {
    return null;
  }
}

/** Earned codes, previously seen ones first, so the newest are at the end. */
export function earnedInOrder(journey: Journey): BadgeCode[] {
  const earned = journey.badges.filter((b) => b.earned).map((b) => b.code);
  const before = readSeen(journey.studentId)?.badges ?? [];
  return [
    ...before.filter((code) => earned.includes(code)),
    ...earned.filter((code) => !before.includes(code)),
  ];
}

/** What grew since this browser last showed the student's path. Nothing on the first visit. */
function compare(journey: Journey): CelebrationNews | null {
  const before = readSeen(journey.studentId);
  if (!before) return null;
  const news: CelebrationNews = {
    juz: journey.memorizedJuz > before.juz ? journey.memorizedJuz : undefined,
    level:
      journey.level.number > before.level ? journey.level.number : undefined,
    badges: journey.badges
      .filter((b) => b.earned && !before.badges.includes(b.code))
      .map((b) => b.code),
  };
  return news.juz || news.level || news.badges.length > 0 ? news : null;
}

export function useCelebration(journey: Journey | undefined) {
  const key = journey
    ? [
        journey.studentId,
        journey.memorizedJuz,
        journey.level.number,
        ...journey.badges.filter((b) => b.earned).map((b) => b.code),
      ].join(":")
    : null;
  const [state, setState] = useState<{
    key: string;
    news: CelebrationNews | null;
  } | null>(null);

  // Compared during render, before the effect below overwrites the stored values.
  if (journey && key && state?.key !== key) {
    setState({ key, news: compare(journey) });
  }

  useEffect(() => {
    if (!journey) return;
    const seen: Seen = {
      juz: journey.memorizedJuz,
      level: journey.level.number,
      badges: earnedInOrder(journey),
    };
    try {
      localStorage.setItem(storageKey(journey.studentId), JSON.stringify(seen));
    } catch {
      // Storage can be blocked; the celebration is then simply skipped.
    }
  }, [journey]);

  return { key, news: state?.news ?? null };
}
