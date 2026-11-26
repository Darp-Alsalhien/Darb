import assert from "node:assert/strict";
import { describe, it } from "node:test";

import type { TFunction } from "i18next";

import type { PeerJourneyMarker } from "../api/journey-peers-api.ts";
import { buildPeerRows, journeyLevelLabel } from "./journey-peer-rows.ts";

function marker(
  studentId: string,
  displayName: string,
  landmarkKey: string,
  isSelf = false,
): PeerJourneyMarker {
  return { studentId, displayName, landmarkKey, isSelf, circles: [{ id: "c1", name: "Circle" }] };
}

const fakeT = ((key: string, options?: Record<string, unknown>) =>
  options ? `${key}:${JSON.stringify(options)}` : key) as unknown as TFunction;

describe("buildPeerRows", () => {
  it("keeps the viewer and sorts by furthest page desc, then name", () => {
    const rows = buildPeerRows([
      marker("b", "Bilal", "20"),
      marker("me", "Me", "5", true),
      marker("a", "Amina", "20"),
      marker("z", "Zaid", "0"),
    ]);
    assert.deepEqual(
      rows.map((row) => row.studentId),
      ["a", "b", "me", "z"],
    );
    assert.equal(rows.find((row) => row.studentId === "me")?.isSelf, true);
  });

  it("maps non-numeric or out-of-range landmark keys to not started", () => {
    const rows = buildPeerRows([
      marker("a", "A", "0"),
      marker("b", "B", "605"),
      marker("c", "C", "abc"),
      marker("d", "D", "604"),
    ]);
    assert.deepEqual(
      rows.map((row) => row.landmarkPage),
      [604, 0, 0, 0],
    );
  });

  it("does not mutate its input", () => {
    const input = [marker("a", "A", "1"), marker("b", "B", "2")];
    buildPeerRows(input);
    assert.deepEqual(
      input.map((entry) => entry.studentId),
      ["a", "b"],
    );
  });
});

describe("journeyLevelLabel", () => {
  it("reports not started for page 0", () => {
    assert.equal(journeyLevelLabel(0, fakeT), "journey.notStarted");
  });

  it("derives the juz from the page", () => {
    assert.equal(
      journeyLevelLabel(582, fakeT),
      `journey.levelLabel:${JSON.stringify({ juz: 30, page: 582 })}`,
    );
  });
});
