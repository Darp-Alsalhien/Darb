import assert from "node:assert/strict";
import { describe, it } from "node:test";

import {
  normalizeCoverageResponse,
  type RawCoverageResponse,
} from "./normalize-coverage-response.ts";

const circleId = "11111111-1111-1111-1111-111111111111";

function raw(overrides: Partial<RawCoverageResponse> = {}): RawCoverageResponse {
  return {
    grain: "juz",
    studentId: "22222222-2222-2222-2222-222222222222",
    circleId,
    items: [],
    ...overrides,
  };
}

describe("normalizeCoverageResponse", () => {
  it("maps juz grain items to entries with juz number and boolean assessed", () => {
    const result = normalizeCoverageResponse(
      raw({
        items: [
          { key: "1", assessed: 3, total: 20, progressPercent: 15 },
          { key: "2", assessed: 0, total: 20, progressPercent: 0 },
        ],
      }),
      "juz",
    );

    assert.equal(result.grain, "juz");
    assert.equal(result.circleId, circleId);
    assert.equal(result.entries.length, 2);

    assert.equal(result.entries[0]!.key, "1");
    assert.equal(result.entries[0]!.juz, 1);
    assert.equal(result.entries[0]!.assessed, true);
    assert.equal(result.entries[0]!.assessedHalves, 3);
    assert.equal(result.entries[0]!.totalHalves, 20);
    assert.equal(result.entries[0]!.progressPercent, 15);

    assert.equal(result.entries[1]!.juz, 2);
    assert.equal(result.entries[1]!.assessed, false);
  });

  it("maps page grain items with page number from key", () => {
    const result = normalizeCoverageResponse(
      raw({
        items: [
          { key: "42", assessed: 2, total: 2, progressPercent: 100 },
          { key: "43", assessed: 1, total: 2, progressPercent: 50 },
        ],
      }),
      "page",
    );

    assert.equal(result.grain, "page");
    assert.equal(result.entries[0]!.page, 42);
    assert.equal(result.entries[0]!.assessed, true);
    assert.equal(result.entries[1]!.page, 43);
    assert.equal(result.entries[1]!.assessed, true);
    assert.equal(result.entries[1]!.assessedHalves, 1);
  });

  it("maps half grain items by parsing page-half key", () => {
    const result = normalizeCoverageResponse(
      raw({
        items: [
          { key: "582-A", assessed: 1, total: 1, progressPercent: 100 },
          { key: "582-B", assessed: 0, total: 1, progressPercent: 0 },
        ],
      }),
      "half",
    );

    assert.equal(result.grain, "half");
    assert.equal(result.entries[0]!.page, 582);
    assert.equal(result.entries[0]!.half, "A");
    assert.equal(result.entries[0]!.assessed, true);
    assert.equal(result.entries[1]!.page, 582);
    assert.equal(result.entries[1]!.half, "B");
    assert.equal(result.entries[1]!.assessed, false);
  });

  it("returns empty entries when items is missing", () => {
    const result = normalizeCoverageResponse(
      { circleId, items: undefined as unknown as RawCoverageResponse["items"] },
      "juz",
    );
    assert.deepEqual(result.entries, []);
  });
});
