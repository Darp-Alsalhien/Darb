import assert from "node:assert/strict";
import { describe, it } from "node:test";

import type { CoverageEntry } from "../../memorization/types/index.ts";
import { TOTAL_MUSHAF_PAGES, getJuzForPage, halfPageId } from "../../mushaf/data/juz-page-starts.ts";
import type { HalfPageEntry } from "../../mushaf/types/index.ts";
import type { PeerJourneyMarker } from "../api/journey-peers-api.ts";
import { figureKeyForStudent } from "./journey-figures.ts";
import { JUZ_COUNT } from "./journey-grid.ts";
import {
  buildJourneyModel,
  type BuildJourneyModelInput,
  type JourneyModel,
} from "./journey-view-model.ts";

const VIEWER_ID = "viewer-student";
const HALVES_PER_PAGE = 2;
const JUZ_ONE_PAGE_COUNT = 21;

function coverageRow(key: string | number, assessedHalves: number, totalHalves = HALVES_PER_PAGE): CoverageEntry {
  return {
    key: String(key),
    assessed: assessedHalves > 0,
    assessedHalves,
    totalHalves,
  };
}

/** Assessed halves for every page in the inclusive range. */
function assessedRange(from: number, to: number, assessedHalves: number): Record<number, number> {
  const assessed: Record<number, number> = {};
  for (let page = from; page <= to; page++) {
    assessed[page] = assessedHalves;
  }
  return assessed;
}

/** One coverage row per mushaf page, so the fixture is the full 604-page grain. */
function fullPageEntries(assessedByPage: Readonly<Record<number, number>> = {}): CoverageEntry[] {
  return Array.from({ length: TOTAL_MUSHAF_PAGES }, (_, index) => {
    const page = index + 1;
    return coverageRow(page, assessedByPage[page] ?? 0);
  });
}

function half(page: number, position: "A" | "B", surahFrom: number, surahTo: number): HalfPageEntry {
  return {
    id: halfPageId(page, position),
    edition: "MADINAH_604",
    page,
    half: position,
    juz: getJuzForPage(page),
    surahFrom,
    ayahFrom: 1,
    surahTo,
    ayahTo: 1,
  };
}

function marker(studentId: string, landmarkKey: string): PeerJourneyMarker {
  return { studentId, displayName: `Name ${studentId}`, landmarkKey, isSelf: false, circles: [] };
}

function buildModel(overrides: Partial<BuildJourneyModelInput> = {}): JourneyModel {
  return buildJourneyModel({
    studentId: VIEWER_ID,
    pageEntries: fullPageEntries(),
    halves: [],
    peers: [],
    ...overrides,
  });
}

function pageCard(model: JourneyModel, page: number) {
  const card = model.pages[page - 1];
  assert.ok(card, `missing page card ${page}`);
  return card;
}

function juzCard(model: JourneyModel, juz: number) {
  const card = model.juzCards[juz - 1];
  assert.ok(card, `missing juz card ${juz}`);
  return card;
}

describe("buildJourneyModel shape", () => {
  it("returns 604 page cards and 30 juz cards in mushaf order", () => {
    const model = buildModel();
    assert.equal(model.pages.length, TOTAL_MUSHAF_PAGES);
    assert.equal(model.juzCards.length, JUZ_COUNT);
    assert.deepEqual(
      model.pages.map((page) => page.page),
      Array.from({ length: TOTAL_MUSHAF_PAGES }, (_, index) => index + 1),
    );
  });

  it("partitions every page into exactly one juz card", () => {
    const model = buildModel();
    const pageCount = model.juzCards.reduce((sum, card) => sum + card.pageCount, 0);
    assert.equal(pageCount, TOTAL_MUSHAF_PAGES);
    assert.equal(juzCard(model, 1).pageCount, JUZ_ONE_PAGE_COUNT);
    assert.equal(pageCard(model, 22).juz, 2);
    assert.equal(juzCard(model, 2).pageFrom, 22);
    assert.equal(juzCard(model, 2).pageTo, 41);
  });

  it("places juz cards on the snake board", () => {
    const model = buildModel();
    assert.deepEqual(juzCard(model, 1).cell, { row: 0, col: 5 });
    assert.deepEqual(juzCard(model, 6).cell, { row: 0, col: 0 });
    assert.deepEqual(juzCard(model, 30).cell, { row: 4, col: 0 });
  });

  it("uses the viewer's figure as the self figure", () => {
    assert.equal(buildModel().selfFigure, figureKeyForStudent(VIEWER_ID));
  });
});

describe("selfPage and nextStopPage", () => {
  it("starts at the Start gate with the first page as next stop", () => {
    const model = buildModel();
    assert.equal(model.selfPage, 0);
    assert.equal(model.nextStopPage, 1);
  });

  it("uses the highest fully recorded page even when earlier pages are incomplete", () => {
    const model = buildModel({
      pageEntries: fullPageEntries({ 3: 2, 9: 2, 10: 1 }),
    });
    assert.equal(model.selfPage, 9);
    assert.equal(model.nextStopPage, 1);
  });

  it("does not count a partly recorded page as self", () => {
    const model = buildModel({ pageEntries: fullPageEntries({ 5: 1 }) });
    assert.equal(model.selfPage, 0);
  });

  it("puts the next stop on the first incomplete page after a completed run", () => {
    const model = buildModel({
      pageEntries: fullPageEntries({ 1: 2, 2: 2, 3: 2, 4: 1 }),
    });
    assert.equal(model.selfPage, 3);
    assert.equal(model.nextStopPage, 4);
    assert.equal(pageCard(model, 4).isNextStop, true);
    assert.equal(pageCard(model, 3).hasSelf, true);
  });

  it("returns a null next stop and the last page as self when everything is recorded", () => {
    const model = buildModel({
      pageEntries: fullPageEntries(assessedRange(1, TOTAL_MUSHAF_PAGES, HALVES_PER_PAGE)),
    });
    assert.equal(model.selfPage, TOTAL_MUSHAF_PAGES);
    assert.equal(model.nextStopPage, null);
    assert.equal(model.pages.some((page) => page.isNextStop), false);
  });

  it("flags only one page as self and one page as next stop", () => {
    const model = buildModel({ pageEntries: fullPageEntries({ 1: 2, 2: 1 }) });
    assert.deepEqual(
      model.pages.filter((page) => page.hasSelf).map((page) => page.page),
      [1],
    );
    assert.deepEqual(
      model.pages.filter((page) => page.isNextStop).map((page) => page.page),
      [2],
    );
  });
});

describe("page stamps", () => {
  it("maps fog, sprout, and stamped from recorded halves", () => {
    const model = buildModel({ pageEntries: fullPageEntries({ 1: 2, 2: 1 }) });
    assert.equal(pageCard(model, 1).stamp, "stamped");
    assert.equal(pageCard(model, 2).stamp, "sprout");
    assert.equal(pageCard(model, 3).stamp, "fog");
  });

  it("clamps recorded halves to the page total", () => {
    const model = buildModel({
      pageEntries: [coverageRow(4, 5, HALVES_PER_PAGE)],
    });
    assert.equal(pageCard(model, 4).assessedHalves, HALVES_PER_PAGE);
    assert.equal(pageCard(model, 4).stamp, "stamped");
  });

  it("counts a missing row as two halves with none recorded", () => {
    const entries = fullPageEntries().filter((entry) => entry.key !== "7");
    const model = buildModel({ pageEntries: entries });
    assert.equal(pageCard(model, 7).assessedHalves, 0);
    assert.equal(pageCard(model, 7).totalHalves, HALVES_PER_PAGE);
    assert.equal(pageCard(model, 7).stamp, "fog");
  });

  it("ignores rows whose key is not a page number from 1 to 604", () => {
    const model = buildModel({
      pageEntries: [
        coverageRow(0, 2),
        coverageRow(TOTAL_MUSHAF_PAGES + 1, 2),
        coverageRow("abc", 2),
        coverageRow("1.5", 2),
        coverageRow("0x10", 2),
      ],
    });
    assert.equal(model.selfPage, 0);
    assert.equal(model.nextStopPage, 1);
    assert.equal(model.pages.every((page) => page.stamp === "fog"), true);
  });
});

describe("juz gates", () => {
  it("opens the gate only when every page in the juz is stamped", () => {
    const model = buildModel({
      pageEntries: fullPageEntries(assessedRange(1, JUZ_ONE_PAGE_COUNT, HALVES_PER_PAGE)),
    });
    assert.equal(juzCard(model, 1).pagesComplete, JUZ_ONE_PAGE_COUNT);
    assert.equal(juzCard(model, 1).gate, "gate");
  });

  it("shows progress while one page in the juz is still incomplete", () => {
    const model = buildModel({
      pageEntries: fullPageEntries({
        ...assessedRange(1, JUZ_ONE_PAGE_COUNT - 1, HALVES_PER_PAGE),
        [JUZ_ONE_PAGE_COUNT]: 1,
      }),
    });
    assert.equal(juzCard(model, 1).pagesComplete, JUZ_ONE_PAGE_COUNT - 1);
    assert.equal(juzCard(model, 1).gate, "progress");
  });

  it("sums assessed halves and stays in fog when none are recorded", () => {
    const model = buildModel({
      pageEntries: fullPageEntries({ 22: 1, 23: 2 }),
    });
    assert.equal(juzCard(model, 2).assessedHalves, 3);
    assert.equal(juzCard(model, 2).pagesComplete, 1);
    assert.equal(juzCard(model, 2).gate, "progress");
    assert.equal(juzCard(model, 3).gate, "fog");
    assert.equal(juzCard(model, 3).assessedHalves, 0);
  });

  it("marks self and next stop on the juz cards that contain them", () => {
    const model = buildModel({
      pageEntries: fullPageEntries(assessedRange(1, 9, HALVES_PER_PAGE)),
    });
    assert.equal(model.selfPage, 9);
    assert.equal(model.nextStopPage, 10);
    assert.equal(juzCard(model, 1).hasSelf, true);
    assert.equal(juzCard(model, 1).hasNextStop, true);
    assert.equal(juzCard(model, 2).hasSelf, false);
    assert.equal(juzCard(model, 2).hasNextStop, false);
  });
});

describe("peers", () => {
  it("places a peer at its landmark page and in that page's juz", () => {
    const peer = marker("peer-a", "7");
    const model = buildModel({ peers: [peer] });
    const figure = {
      studentId: "peer-a",
      displayName: "Name peer-a",
      figure: figureKeyForStudent("peer-a"),
      circles: [],
      landmarkPage: 7,
    };
    assert.deepEqual(pageCard(model, 7).peers, [figure]);
    assert.deepEqual(juzCard(model, 1).peers, [figure]);
    assert.deepEqual(juzCard(model, 2).peers, []);
    assert.deepEqual(model.startPeers, []);
  });

  it("sends a landmark of 0 and any invalid landmark to the start peers", () => {
    const model = buildModel({
      peers: [
        marker("at-start", "0"),
        marker("no-number", "abc"),
        marker("too-far", String(TOTAL_MUSHAF_PAGES + 1)),
        marker("negative", "-3"),
        marker("fraction", "1.5"),
      ],
    });
    assert.deepEqual(
      model.startPeers.map((peer) => peer.studentId),
      ["at-start", "no-number", "too-far", "negative", "fraction"],
    );
    assert.equal(model.pages.every((page) => page.peers.length === 0), true);
    assert.equal(model.juzCards.every((card) => card.peers.length === 0), true);
  });

  it("never lists the viewer as a peer", () => {
    const model = buildModel({
      peers: [marker(VIEWER_ID, "9"), marker(VIEWER_ID, "0"), marker("peer-b", "9")],
    });
    const everyPeerId = [
      ...model.startPeers,
      ...model.pages.flatMap((page) => page.peers),
      ...model.juzCards.flatMap((card) => card.peers),
    ].map((peer) => peer.studentId);
    assert.equal(everyPeerId.includes(VIEWER_ID), false);
    assert.deepEqual(pageCard(model, 9).peers.map((peer) => peer.studentId), ["peer-b"]);
  });

  it("keys each peer figure by the peer's student id", () => {
    const model = buildModel({ peers: [marker("peer-c", "22")] });
    assert.equal(pageCard(model, 22).peers[0]?.figure, figureKeyForStudent("peer-c"));
    assert.equal(juzCard(model, 2).peers[0]?.displayName, "Name peer-c");
  });
});

describe("peer circles and landmark page", () => {
  it("carries the marker's circles and a landmark page of 0 at the start", () => {
    const circles = [{ id: "c1", name: "Circle One" }];
    const model = buildModel({
      peers: [{ ...marker("peer-d", "0"), circles }, marker("peer-e", "abc")],
    });
    assert.deepEqual(model.startPeers.map((peer) => peer.landmarkPage), [0, 0]);
    assert.deepEqual(model.startPeers[0]?.circles, circles);
  });

  it("keeps whole-mosque peers and still skips the viewer's own marker", () => {
    const model = buildModel({
      peers: [{ ...marker(VIEWER_ID, "9"), isSelf: true }, marker("peer-f", "9")],
    });
    assert.deepEqual(pageCard(model, 9).peers.map((peer) => peer.landmarkPage), [9]);
    assert.equal(pageCard(model, 9).peers.length, 1);
  });
});

describe("peer circles and landmark page", () => {
  it("carries the marker's circles and a landmark page of 0 at the start", () => {
    const circles = [{ id: "c1", name: "Circle One" }];
    const model = buildModel({
      peers: [{ ...marker("peer-d", "0"), circles }, marker("peer-e", "abc")],
    });
    assert.deepEqual(model.startPeers.map((peer) => peer.landmarkPage), [0, 0]);
    assert.deepEqual(model.startPeers[0]?.circles, circles);
  });

  it("keeps whole-mosque peers and still skips the viewer's own marker", () => {
    const model = buildModel({
      peers: [{ ...marker(VIEWER_ID, "9"), isSelf: true }, marker("peer-f", "9")],
    });
    assert.deepEqual(pageCard(model, 9).peers.map((peer) => peer.studentId), ["peer-f"]);
    assert.equal(pageCard(model, 9).peers[0]?.landmarkPage, 9);
  });
});

describe("surah numbers per page", () => {
  it("lists distinct surahs in mushaf order from the page's halves", () => {
    const model = buildModel({
      halves: [half(2, "B", 2, 3), half(2, "A", 2, 2)],
    });
    assert.deepEqual(pageCard(model, 2).surahNumbers, [2, 3]);
  });

  it("expands a half that spans several short surahs", () => {
    const model = buildModel({ halves: [half(604, "A", 112, 114)] });
    assert.deepEqual(pageCard(model, 604).surahNumbers, [112, 113, 114]);
  });

  it("returns no surahs for a page without halves", () => {
    assert.deepEqual(pageCard(buildModel(), 5).surahNumbers, []);
  });
});
