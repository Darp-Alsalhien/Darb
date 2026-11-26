import type { CoverageEntry } from "../../memorization/types/index.ts";
import {
  TOTAL_MUSHAF_PAGES,
  getJuzForPage,
  getJuzPageRange,
} from "../../mushaf/data/juz-page-starts.ts";
import type { HalfPageEntry } from "../../mushaf/types/index.ts";
import type { JourneyCircleRef, PeerJourneyMarker } from "../api/journey-peers-api.ts";
import { figureKeyForStudent, type JourneyFigureKey } from "./journey-figures.ts";
import { JUZ_COUNT, boardCellForJuz, type BoardCell } from "./journey-grid.ts";

export type PageStampState = "fog" | "sprout" | "stamped";
export type JuzGateState = "fog" | "progress" | "gate";

export interface JourneyPeerFigure {
  studentId: string;
  displayName: string;
  figure: JourneyFigureKey;
  circles: JourneyCircleRef[];
  landmarkPage: number;
}

export interface PageCardModel {
  page: number;
  juz: number;
  surahNumbers: number[];
  assessedHalves: number;
  totalHalves: number;
  stamp: PageStampState;
  isNextStop: boolean;
  hasSelf: boolean;
  peers: JourneyPeerFigure[];
}

export interface JuzCardModel {
  juz: number;
  cell: BoardCell;
  pageFrom: number;
  pageTo: number;
  pageCount: number;
  pagesComplete: number;
  assessedHalves: number;
  gate: JuzGateState;
  hasSelf: boolean;
  hasNextStop: boolean;
  peers: JourneyPeerFigure[];
}

export interface JourneyModel {
  juzCards: JuzCardModel[];
  pages: PageCardModel[];
  startPeers: JourneyPeerFigure[];
  selfFigure: JourneyFigureKey;
  selfPage: number;
  nextStopPage: number | null;
}

export interface BuildJourneyModelInput {
  studentId: string;
  pageEntries: readonly CoverageEntry[];
  halves: readonly HalfPageEntry[];
  peers: readonly PeerJourneyMarker[];
}

const HALVES_PER_PAGE = 2;
const PAGE_NUMBER_PATTERN = /^\d+$/;

interface PageProgress {
  page: number;
  assessedHalves: number;
  totalHalves: number;
}

interface PeersByPosition {
  peersByPage: Map<number, JourneyPeerFigure[]>;
  startPeers: JourneyPeerFigure[];
}

export function buildJourneyModel(input: BuildJourneyModelInput): JourneyModel {
  const progressByPage = buildPageProgress(input.pageEntries);
  const surahsByPage = indexSurahsByPage(input.halves);
  const { peersByPage, startPeers } = indexPeers(input.peers, input.studentId);

  let selfPage = 0;
  let nextStopPage: number | null = null;
  for (const progress of progressByPage) {
    if (isPageComplete(progress)) {
      selfPage = progress.page;
    } else if (nextStopPage === null) {
      nextStopPage = progress.page;
    }
  }

  const pages = progressByPage.map(
    (progress): PageCardModel => ({
      page: progress.page,
      juz: getJuzForPage(progress.page),
      surahNumbers: [...(surahsByPage.get(progress.page) ?? [])].sort((a, b) => a - b),
      assessedHalves: progress.assessedHalves,
      totalHalves: progress.totalHalves,
      stamp: stampFor(progress),
      isNextStop: progress.page === nextStopPage,
      hasSelf: progress.page === selfPage,
      peers: peersByPage.get(progress.page) ?? [],
    }),
  );

  const juzCards = Array.from({ length: JUZ_COUNT }, (_, index) =>
    buildJuzCard(index + 1, pages),
  );

  return {
    juzCards,
    pages,
    startPeers,
    selfFigure: figureKeyForStudent(input.studentId),
    selfPage,
    nextStopPage,
  };
}

/** Accepts only canonical page numbers, so keys such as "0x10" or "1.5" never map to a page. */
function parsePageNumber(raw: string): number | null {
  if (!PAGE_NUMBER_PATTERN.test(raw)) {
    return null;
  }
  const page = Number(raw);
  return page >= 1 && page <= TOTAL_MUSHAF_PAGES ? page : null;
}

function isPageComplete(progress: Pick<PageProgress, "assessedHalves" | "totalHalves">): boolean {
  return progress.totalHalves > 0 && progress.assessedHalves >= progress.totalHalves;
}

function stampFor(progress: PageProgress): PageStampState {
  if (isPageComplete(progress)) {
    return "stamped";
  }
  return progress.assessedHalves > 0 ? "sprout" : "fog";
}

function gateFor(pagesComplete: number, pageCount: number, assessedHalves: number): JuzGateState {
  if (pagesComplete === pageCount) {
    return "gate";
  }
  return assessedHalves > 0 ? "progress" : "fog";
}

function buildPageProgress(pageEntries: readonly CoverageEntry[]): PageProgress[] {
  const rowsByPage = new Map<number, CoverageEntry>();
  for (const entry of pageEntries) {
    const page = parsePageNumber(entry.key);
    if (page !== null) {
      rowsByPage.set(page, entry);
    }
  }
  return Array.from({ length: TOTAL_MUSHAF_PAGES }, (_, index) => {
    const page = index + 1;
    const row = rowsByPage.get(page);
    const totalHalves = row?.totalHalves ?? HALVES_PER_PAGE;
    return {
      page,
      assessedHalves: Math.min(row?.assessedHalves ?? 0, totalHalves),
      totalHalves,
    };
  });
}

function indexSurahsByPage(halves: readonly HalfPageEntry[]): Map<number, Set<number>> {
  const surahsByPage = new Map<number, Set<number>>();
  for (const half of halves) {
    const surahs = surahsByPage.get(half.page) ?? new Set<number>();
    for (let surah = half.surahFrom; surah <= half.surahTo; surah++) {
      surahs.add(surah);
    }
    surahsByPage.set(half.page, surahs);
  }
  return surahsByPage;
}

function toPeerFigure(marker: PeerJourneyMarker, landmarkPage: number): JourneyPeerFigure {
  return {
    studentId: marker.studentId,
    displayName: marker.displayName,
    figure: figureKeyForStudent(marker.studentId),
    circles: marker.circles,
    landmarkPage,
  };
}

function indexPeers(peers: readonly PeerJourneyMarker[], viewerStudentId: string): PeersByPosition {
  const peersByPage = new Map<number, JourneyPeerFigure[]>();
  const startPeers: JourneyPeerFigure[] = [];
  for (const marker of peers) {
    if (marker.studentId === viewerStudentId) {
      continue;
    }
    const page = parsePageNumber(marker.landmarkKey);
    const figure = toPeerFigure(marker, page ?? 0);
    if (page === null) {
      startPeers.push(figure);
      continue;
    }
    const pagePeers = peersByPage.get(page) ?? [];
    pagePeers.push(figure);
    peersByPage.set(page, pagePeers);
  }
  return { peersByPage, startPeers };
}

function buildJuzCard(juz: number, pages: readonly PageCardModel[]): JuzCardModel {
  const { from, to } = getJuzPageRange(juz);
  const juzPages = pages.slice(from - 1, to);
  const pageCount = juzPages.length;
  const pagesComplete = juzPages.filter((page) => page.stamp === "stamped").length;
  const assessedHalves = juzPages.reduce((sum, page) => sum + page.assessedHalves, 0);
  return {
    juz,
    cell: boardCellForJuz(juz),
    pageFrom: from,
    pageTo: to,
    pageCount,
    pagesComplete,
    assessedHalves,
    gate: gateFor(pagesComplete, pageCount, assessedHalves),
    hasSelf: juzPages.some((page) => page.hasSelf),
    hasNextStop: juzPages.some((page) => page.isNextStop),
    peers: juzPages.flatMap((page) => page.peers),
  };
}
