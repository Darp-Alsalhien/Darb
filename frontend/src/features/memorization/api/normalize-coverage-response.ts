import { parseHalfPageId } from "../../mushaf/data/juz-page-starts.ts";

import type {
  CoverageEntry,
  CoverageGrain,
  CoverageResponse,
} from "../types/index.ts";

export interface RawCoverageItem {
  key: string;
  assessed: number;
  total: number;
  progressPercent?: number;
}

export interface RawCoverageResponse {
  grain?: string;
  studentId?: string;
  circleId: string;
  items: RawCoverageItem[];
}

function normalizeItem(
  item: RawCoverageItem,
  grain: CoverageGrain,
): CoverageEntry {
  const entry: CoverageEntry = {
    key: item.key,
    assessed: item.assessed > 0,
    assessedHalves: item.assessed,
    totalHalves: item.total,
    progressPercent: item.progressPercent,
  };

  switch (grain) {
    case "juz":
      entry.juz = Number(item.key);
      break;
    case "page":
      entry.page = Number(item.key);
      break;
    case "half": {
      const { page, half } = parseHalfPageId(item.key);
      entry.page = page;
      entry.half = half;
      break;
    }
  }

  return entry;
}

/** BE returns { items, assessed: number }; FE expects { entries, assessed: boolean }. */
export function normalizeCoverageResponse(
  raw: RawCoverageResponse,
  grain: CoverageGrain,
): CoverageResponse {
  return {
    grain,
    circleId: raw.circleId,
    entries: (raw.items ?? []).map((item) => normalizeItem(item, grain)),
  };
}
