export {
  expandAyahRange,
  getAllHalves,
  getEdition,
  getHalfPage,
  getHalfPage as getHalf,
  getHalvesForJuz,
  getHalvesForJuz as getJuzHalves,
  getLocalMushafMetadata,
  getPageMetadata,
  isAyahInHalf,
} from "./lib/mushaf-map.ts";
export {
  buildAyahTextMap,
  fetchPageWords,
  getAyahText,
  isSurahOpeningOnPage,
  PageWordsLoadError,
} from "./lib/page-words.ts";
export { usePageWords, mushafPageWordsKeys } from "./hooks/use-page-words.ts";
export {
  getJuzForPage,
  getJuzPageRange,
  getPagesInJuz,
  halfPageId,
  parseHalfPageId,
  JUZ_PAGE_STARTS,
  TOTAL_MUSHAF_PAGES,
} from "./data/juz-page-starts.ts";
export {
  formatSurahHeader,
  getSurahNameAr,
  surahHasSeparateBasmala,
} from "./data/surah-names.ts";
export {
  getFormalJuzLabel,
  getJuzName,
  toAppLocale,
} from "./juz-names.ts";
export { MushafTextPanel } from "./components/mushaf-text-panel.tsx";
export {
  getMushafPlateTheme,
  MUSHAF_PLATE_THEME_STORAGE_KEY,
  setMushafPlateTheme,
  subscribeMushafPlateTheme,
  type MushafPlateTheme,
} from "./lib/mushaf-plate-theme.ts";
export { useMushafPlateTheme } from "./hooks/use-mushaf-plate-theme.ts";
export type {
  AppLocale,
  HalfPageEntry,
  JuzIndexEntry,
  JuzMetadataResponse,
  MushafEdition,
  MushafMap,
  MushafMetadataResponse,
  PageHalf,
  PageMetadata,
} from "./types/index.ts";
export type {
  AyahRef,
  PageAyah,
  PageSurah,
  PageWords,
} from "./lib/page-words.ts";
