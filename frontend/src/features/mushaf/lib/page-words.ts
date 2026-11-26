import { formatSurahHeader } from "../data/surah-names.ts";

export interface PageAyah {
  ayahNum: number;
  text: string;
}

export interface PageSurah {
  surahNum: number;
  ayahs: PageAyah[];
}

export interface PageWords {
  pageNumber: number;
  juz: number;
  surahs: PageSurah[];
}

export type AyahRef = { surah: number; ayah: number };

/** True when this surah block opens on the page (basmala and/or ayah 1). */
export function isSurahOpeningOnPage(ayahs: PageAyah[]): boolean {
  const first = ayahs[0]?.ayahNum;
  return first === 0 || first === 1;
}

export class PageWordsLoadError extends Error {
  constructor(message: string) {
    super(message);
    this.name = "PageWordsLoadError";
  }
}

function ayahMapKey(surah: number, ayah: number): string {
  return `${surah}:${ayah}`;
}

function parsePageWords(data: unknown, page: number): PageWords {
  if (!data || typeof data !== "object") {
    throw new PageWordsLoadError(`Invalid page words for page ${page}`);
  }

  const candidate = data as Partial<PageWords>;
  if (
    typeof candidate.pageNumber !== "number" ||
    typeof candidate.juz !== "number" ||
    !Array.isArray(candidate.surahs)
  ) {
    throw new PageWordsLoadError(`Invalid page words schema for page ${page}`);
  }

  return candidate as PageWords;
}

export async function fetchPageWords(page: number): Promise<PageWords> {
  const response = await fetch(`/mushaf/tanzil/pages/${page}.json`);
  const contentType = response.headers.get("content-type") ?? "";

  if (!response.ok || !contentType.includes("application/json")) {
    throw new PageWordsLoadError(`Failed to load page words for page ${page}`);
  }

  const data: unknown = await response.json();
  const parsed = parsePageWords(data, page);

  if (parsed.pageNumber !== page) {
    throw new PageWordsLoadError(`Page number mismatch for page ${page}`);
  }

  return parsed;
}

/** uthmani-ws-v1: whitespace tokens; 0-based LTR in stored string. */
export function tokenizeAyahText(text: string): string[] {
  return text.trim().split(/\s+/).filter((token) => token.length > 0);
}

export function getAyahText(
  pageWords: PageWords,
  surah: number,
  ayah: number,
): string {
  const surahEntry = pageWords.surahs.find((entry) => entry.surahNum === surah);
  if (!surahEntry) {
    return "";
  }

  const ayahEntry = surahEntry.ayahs.find((entry) => entry.ayahNum === ayah);
  if (!ayahEntry) {
    return "";
  }

  return ayahEntry.text;
}

const ARABIC_END_OF_AYAH = "\u06DD";
const EASTERN_DIGITS = "٠١٢٣٤٥٦٧٨٩";

/** Madinah plate: page 1 (Fatiha) is shorter; every other page has 15 lines. */
export const MADINAH_LINES_PAGE_1 = 7;
export const MADINAH_LINES_DEFAULT = 15;

export function mushafPageLineCount(page: number): number {
  return page === 1 ? MADINAH_LINES_PAGE_1 : MADINAH_LINES_DEFAULT;
}

/**
 * End-of-ayah mark with the number composed inside U+06DD (Amiri Quran / Quran fonts).
 * Digits must follow ۝ with no intervening space. Skips basmala (ayah 0).
 */
export function formatAyahEndMark(ayahNum: number): string {
  if (ayahNum < 1) {
    return "";
  }
  const digits = String(ayahNum).replace(
    /\d/g,
    (d) => EASTERN_DIGITS[Number(d)]!,
  );
  return `${ARABIC_END_OF_AYAH}${digits}`;
}

/**
 * Preview text for thumbnails: surah headers and basmala on their own lines
 * (join with \\n; render with white-space: pre-line). Numbered ayahs keep ۝N.
 */
export function getPagePreviewText(pageWords: PageWords): string {
  const lines: string[] = [];
  for (const surah of pageWords.surahs) {
    if (isSurahOpeningOnPage(surah.ayahs)) {
      const header = formatSurahHeader(surah.surahNum);
      if (header) {
        lines.push(header);
      }
    }
    for (const ayah of surah.ayahs) {
      const text = ayah.text?.trim();
      if (!text) {
        continue;
      }
      if (ayah.ayahNum === 0) {
        lines.push(text);
        continue;
      }
      const mark = formatAyahEndMark(ayah.ayahNum);
      lines.push(mark ? `${text} ${mark}` : text);
    }
  }
  return lines.join("\n");
}

export function buildAyahTextMap(
  pageWords: PageWords,
  ayahs: AyahRef[],
): Map<string, string> {
  const map = new Map<string, string>();
  for (const { surah, ayah } of ayahs) {
    const text = getAyahText(pageWords, surah, ayah);
    if (text) {
      map.set(ayahMapKey(surah, ayah), text);
    }
  }
  return map;
}
