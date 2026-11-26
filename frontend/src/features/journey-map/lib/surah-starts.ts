import { getJuzPageRange } from "../../mushaf/data/juz-page-starts.ts";
import madinah604 from "../../mushaf/data/madinah-604.json" with { type: "json" };
import type { MushafMap } from "../../mushaf/types/index.ts";

export interface SurahStart {
  surah: number;
  page: number;
}

const SURAH_COUNT = 114;

function buildSurahStarts(): SurahStart[] {
  const startPageBySurah = new Map<number, number>();
  for (const half of (madinah604 as MushafMap).halves) {
    for (let surah = half.surahFrom; surah <= half.surahTo; surah++) {
      const known = startPageBySurah.get(surah);
      if (known === undefined || half.page < known) {
        startPageBySurah.set(surah, half.page);
      }
    }
  }
  return Array.from({ length: SURAH_COUNT }, (_, index) => {
    const surah = index + 1;
    const page = startPageBySurah.get(surah);
    if (page === undefined) {
      throw new Error(`Surah ${surah} not found in the mushaf map`);
    }
    return { surah, page };
  });
}

const SURAH_STARTS = buildSurahStarts();

export function surahStartPage(surah: number): number {
  const start = SURAH_STARTS[surah - 1];
  if (!start) {
    throw new Error(`Invalid surah: ${surah}`);
  }
  return start.page;
}

export function surahStartsInJuz(juz: number): SurahStart[] {
  const { from, to } = getJuzPageRange(juz);
  return SURAH_STARTS.filter((start) => start.page >= from && start.page <= to);
}
