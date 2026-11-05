import assert from "node:assert/strict";
import { describe, it } from "node:test";

import type { PeerJourneyMarker } from "../api/journey-peers-api.ts";
import {
  filterPeers,
  parsePeerFilterKey,
  peerCircleOptions,
  peerFilterKey,
} from "./journey-peer-filter.ts";

function marker(
  studentId: string,
  circleIds: string[],
  isSelf = false,
): PeerJourneyMarker {
  return {
    studentId,
    displayName: `Name ${studentId}`,
    landmarkKey: "0",
    isSelf,
    circles: circleIds.map((id) => ({ id, name: `Circle ${id}` })),
  };
}

const MARKERS = [
  marker("self", ["c1"], true),
  marker("a", ["c1", "c2"]),
  marker("b", ["c2"]),
  marker("c", []),
];

function ids(markers: PeerJourneyMarker[]): string[] {
  return markers.map((m) => m.studentId);
}

describe("filterPeers", () => {
  it("keeps everyone for the mosque filter", () => {
    assert.deepEqual(ids(filterPeers(MARKERS, { kind: "mosque" })), ["self", "a", "b", "c"]);
  });

  it("keeps circle members and always the self marker", () => {
    assert.deepEqual(ids(filterPeers(MARKERS, { kind: "circle", circleId: "c2" })), [
      "self",
      "a",
      "b",
    ]);
  });

  it("keeps self even when the circle has no members", () => {
    assert.deepEqual(ids(filterPeers(MARKERS, { kind: "circle", circleId: "none" })), ["self"]);
  });
});

describe("peerCircleOptions", () => {
  it("dedupes by id and sorts by name", () => {
    const options = peerCircleOptions([
      { ...marker("x", []), circles: [{ id: "2", name: "Zayd" }, { id: "1", name: "Amal" }] },
      { ...marker("y", []), circles: [{ id: "2", name: "Zayd" }] },
    ]);
    assert.deepEqual(options, [
      { id: "1", name: "Amal" },
      { id: "2", name: "Zayd" },
    ]);
  });

  it("returns an empty list when nobody has a circle", () => {
    assert.deepEqual(peerCircleOptions([marker("c", [])]), []);
  });
});

describe("peer filter key", () => {
  it("round-trips both filter kinds", () => {
    for (const filter of [{ kind: "mosque" }, { kind: "circle", circleId: "abc-1" }] as const) {
      assert.deepEqual(parsePeerFilterKey(peerFilterKey(filter)), filter);
    }
    assert.equal(peerFilterKey({ kind: "mosque" }), "mosque");
    assert.equal(peerFilterKey({ kind: "circle", circleId: "abc" }), "circle:abc");
  });

  it("falls back to mosque for unknown or empty keys", () => {
    for (const key of ["", "garbage", "circle:", "Circle:x", "mosque:1"]) {
      assert.deepEqual(parsePeerFilterKey(key), { kind: "mosque" });
    }
  });
});
