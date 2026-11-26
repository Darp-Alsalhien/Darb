import { parseHalfPageId } from "@/features/mushaf/data/juz-page-starts.ts";

import type { LessonAssignedScope } from "./assigned-ayah-keys.ts";

export type HomeworkChromeScope =
  | {
      kind: "half";
      halves: Array<{ page: number; half: "A" | "B" }>;
    }
  | {
      kind: "ayah";
      surahFrom: number;
      ayahFrom: number;
      surahTo: number;
      ayahTo: number;
    }
  | null;

export function getHomeworkChromeScope(
  lesson: LessonAssignedScope | null | undefined,
): HomeworkChromeScope {
  if (!lesson) return null;

  if (lesson.halfPageIds.length > 0) {
    const halves: Array<{ page: number; half: "A" | "B" }> = [];
    for (const id of lesson.halfPageIds) {
      try {
        halves.push(parseHalfPageId(id));
      } catch {
        // skip invalid ids
      }
    }
    if (halves.length === 0) return null;
    return { kind: "half", halves };
  }

  const { surahFrom, ayahFrom, surahTo, ayahTo } = lesson;
  if (
    surahFrom == null ||
    ayahFrom == null ||
    surahTo == null ||
    ayahTo == null
  ) {
    return null;
  }

  return { kind: "ayah", surahFrom, ayahFrom, surahTo, ayahTo };
}

export function halvesForHomeworkLine(
  halves: Array<{ page: number; half: "A" | "B" }>,
  page: number,
): Array<{ page: number; half: "A" | "B" }> {
  const onPage = halves.filter((h) => h.page === page);
  return onPage.length > 0 ? onPage : halves;
}
