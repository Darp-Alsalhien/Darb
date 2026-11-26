import { expandAyahRange } from "@/features/mushaf/lib/mushaf-map.ts";
import type { HalfPageEntry } from "@/features/mushaf/types/index.ts";
import { stampKey } from "@/features/memorization/hooks/use-stamp-session.ts";

export type LessonAssignedScope = {
  halfPageIds: string[];
  surahFrom?: number | null;
  ayahFrom?: number | null;
  surahTo?: number | null;
  ayahTo?: number | null;
};

type AyahRange = {
  surahFrom: number;
  ayahFrom: number;
  surahTo: number;
  ayahTo: number;
};

function expandRange(entry: AyahRange): Array<{ surah: number; ayah: number }> {
  return expandAyahRange(entry as HalfPageEntry);
}

/** Expand a lesson assignment into stamp keys (`surah:ayah`). Half IDs win over ayah range. */
export function expandLessonAssignedKeys(
  lesson: LessonAssignedScope,
  getHalfEntry: (id: string) => AyahRange | undefined,
): Set<string> {
  const keys = new Set<string>();

  if (lesson.halfPageIds.length > 0) {
    for (const id of lesson.halfPageIds) {
      const entry = getHalfEntry(id);
      if (!entry) continue;
      for (const ayah of expandRange(entry)) {
        keys.add(stampKey(ayah));
      }
    }
    return keys;
  }

  const { surahFrom, ayahFrom, surahTo, ayahTo } = lesson;
  if (
    surahFrom == null ||
    ayahFrom == null ||
    surahTo == null ||
    ayahTo == null
  ) {
    return keys;
  }

  for (const ayah of expandRange({ surahFrom, ayahFrom, surahTo, ayahTo })) {
    keys.add(stampKey(ayah));
  }
  return keys;
}

/** Split page stamps into half A / B buckets using mushaf half membership. */
export function groupStampsByHalf<
  T extends { surah: number; ayah: number; type: string },
>(
  page: number,
  stamps: T[],
  isInHalf: (
    page: number,
    half: "A" | "B",
    surah: number,
    ayah: number,
  ) => boolean,
): { A: T[]; B: T[] } {
  const A: T[] = [];
  const B: T[] = [];
  for (const stamp of stamps) {
    if (isInHalf(page, "A", stamp.surah, stamp.ayah)) {
      A.push(stamp);
    } else if (isInHalf(page, "B", stamp.surah, stamp.ayah)) {
      B.push(stamp);
    }
  }
  return { A, B };
}
