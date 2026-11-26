import type { RecitationGrade } from "@/lib/types/api.ts";
import type { CoverageEntry } from "../types/index.ts";

export type PageCoverageRollup =
  | { kind: "none" }
  | { kind: "partial"; assessedHalves: 1; totalHalves: 2 }
  | { kind: "assessed" }
  | { kind: "grade"; grade: RecitationGrade };

function findHalf(
  page: number,
  half: "A" | "B",
  coverage: CoverageEntry[],
): CoverageEntry | undefined {
  const key = `${page}-${half}`;
  return coverage.find(
    (entry) => entry.key === key || (entry.page === page && entry.half === half),
  );
}

export function rollupHalfCoverageToPage(
  page: number,
  coverage: CoverageEntry[],
): PageCoverageRollup {
  const a = findHalf(page, "A", coverage);
  const b = findHalf(page, "B", coverage);
  const aOk = a?.assessed === true;
  const bOk = b?.assessed === true;

  if (!aOk && !bOk) {
    return { kind: "none" };
  }
  if (aOk !== bOk) {
    return { kind: "partial", assessedHalves: 1, totalHalves: 2 };
  }

  const gradeA = a?.grade;
  const gradeB = b?.grade;
  if (gradeA && gradeB && gradeA === gradeB) {
    return { kind: "grade", grade: gradeA };
  }
  return { kind: "assessed" };
}
