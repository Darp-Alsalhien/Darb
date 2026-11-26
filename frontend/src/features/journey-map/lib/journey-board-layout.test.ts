import assert from "node:assert/strict";
import { describe, it } from "node:test";

import {
  BOARD_VIEW_HEIGHT,
  BOARD_VIEW_WIDTH,
  DECOR_VARIANTS,
  LANDMARK_VARIANTS,
  NODE_HIT_RADIUS,
  constellationPath,
  decorSlots,
  furthestJuzWithProgress,
  juzNodeCenter,
  landmarkSymbolId,
  landmarkVariant,
  roadAnchors,
  roadFractions,
  smoothRoadPath,
} from "./journey-board-layout.ts";
import { JUZ_COUNT } from "./journey-grid.ts";

const ALL_JUZ = Array.from({ length: JUZ_COUNT }, (_, index) => index + 1);

describe("juzNodeCenter", () => {
  it("puts juz 1 top-right and juz 7 under juz 6 at the left edge", () => {
    assert.deepEqual(juzNodeCenter(1), { x: 550, y: 110 });
    assert.deepEqual(juzNodeCenter(6), { x: 50, y: 110 });
    assert.deepEqual(juzNodeCenter(7), { x: 50, y: 210 });
    assert.deepEqual(juzNodeCenter(30), { x: 50, y: 510 });
  });

  it("keeps hit circles of neighbouring nodes apart and inside the view box", () => {
    const centers = ALL_JUZ.map(juzNodeCenter);
    for (const [index, a] of centers.entries()) {
      assert.ok(a.x - NODE_HIT_RADIUS >= 0 && a.x + NODE_HIT_RADIUS <= BOARD_VIEW_WIDTH);
      assert.ok(a.y - NODE_HIT_RADIUS >= 0 && a.y + NODE_HIT_RADIUS <= BOARD_VIEW_HEIGHT);
      for (const b of centers.slice(index + 1)) {
        assert.ok(Math.hypot(a.x - b.x, a.y - b.y) > NODE_HIT_RADIUS * 2);
      }
    }
  });
});

describe("road", () => {
  it("anchors the start tile before juz 1..30", () => {
    const anchors = roadAnchors();
    assert.equal(anchors.length, JUZ_COUNT + 1);
    assert.equal(anchors[0].x, anchors[1].x);
    assert.ok(anchors[0].y < anchors[1].y);
  });

  it("writes one cubic segment per hop", () => {
    const path = smoothRoadPath(roadAnchors());
    assert.ok(path.startsWith("M550 58"));
    assert.equal(path.split("C").length - 1, JUZ_COUNT);
    assert.equal(smoothRoadPath([{ x: 0, y: 0 }]), "");
  });

  it("reports a strictly growing walked share from 0 to 1", () => {
    const fractions = roadFractions(roadAnchors());
    assert.equal(fractions[0], 0);
    assert.equal(fractions[fractions.length - 1], 1);
    for (let index = 1; index < fractions.length; index++) {
      assert.ok(fractions[index] > fractions[index - 1]);
    }
  });
});

describe("furthestJuzWithProgress", () => {
  it("is 0 before any assessment and the highest assessed juz afterwards", () => {
    assert.equal(furthestJuzWithProgress(ALL_JUZ.map((juz) => ({ juz, assessedHalves: 0 }))), 0);
    const cards = ALL_JUZ.map((juz) => ({ juz, assessedHalves: juz === 3 || juz === 9 ? 2 : 0 }));
    assert.equal(furthestJuzWithProgress(cards), 9);
  });
});

describe("landmarks and scenery", () => {
  it("gives every fifth juz the grand landmark and alternates the rest", () => {
    assert.equal(landmarkVariant(5), LANDMARK_VARIANTS - 1);
    assert.equal(landmarkVariant(30), LANDMARK_VARIANTS - 1);
    assert.equal(landmarkVariant(1), 1);
    assert.equal(landmarkVariant(2), 0);
    assert.equal(landmarkSymbolId("stars", 5), "journey-board-landmark-stars-2");
  });

  it("places 25 decor slots, one per pocket, away from every hit circle", () => {
    const slots = decorSlots();
    assert.equal(slots.length, 25);
    const centers = ALL_JUZ.map(juzNodeCenter);
    for (const slot of slots) {
      assert.ok(slot.variant >= 0 && slot.variant < DECOR_VARIANTS);
      assert.ok(slot.x > 0 && slot.x < BOARD_VIEW_WIDTH && slot.y > 0 && slot.y < BOARD_VIEW_HEIGHT);
      for (const center of centers) {
        assert.ok(Math.hypot(slot.x - center.x, slot.y - center.y) > 28);
      }
    }
  });

  it("ties nodes to the row below as a single path", () => {
    const path = constellationPath();
    assert.ok(path.startsWith("M"));
    // 24 of the 30 nodes have a row below them.
    assert.equal(path.split("M").length - 1, 24);
  });
});
