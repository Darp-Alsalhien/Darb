import assert from "node:assert/strict";
import { describe, it } from "node:test";

import type { CoverageEntry } from "../types/index.ts";
import { rollupHalfCoverageToPage } from "./rollup-half-coverage-to-page.ts";

function half(
  page: number,
  half: "A" | "B",
  overrides: Partial<CoverageEntry> = {},
): CoverageEntry {
  return {
    key: `${page}-${half}`,
    page,
    half,
    assessed: true,
    ...overrides,
  };
}

describe("rollupHalfCoverageToPage", () => {
  it("returns none when neither half is assessed", () => {
    assert.deepEqual(rollupHalfCoverageToPage(10, []), { kind: "none" });
    assert.deepEqual(
      rollupHalfCoverageToPage(10, [half(10, "A", { assessed: false })]),
      { kind: "none" },
    );
  });

  it("returns partial when only one half is assessed", () => {
    assert.deepEqual(rollupHalfCoverageToPage(10, [half(10, "A")]), {
      kind: "partial",
      assessedHalves: 1,
      totalHalves: 2,
    });
    assert.deepEqual(
      rollupHalfCoverageToPage(10, [
        half(10, "B", { grade: "EXCELLENT" }),
      ]),
      { kind: "partial", assessedHalves: 1, totalHalves: 2 },
    );
  });

  it("returns assessed when both halves assessed without matching grades", () => {
    assert.deepEqual(
      rollupHalfCoverageToPage(10, [half(10, "A"), half(10, "B")]),
      { kind: "assessed" },
    );
    assert.deepEqual(
      rollupHalfCoverageToPage(10, [
        half(10, "A", { grade: "GOOD" }),
        half(10, "B", { grade: "POOR" }),
      ]),
      { kind: "assessed" },
    );
    assert.deepEqual(
      rollupHalfCoverageToPage(10, [
        half(10, "A", { grade: "GOOD" }),
        half(10, "B"),
      ]),
      { kind: "assessed" },
    );
  });

  it("returns grade only when both assessed and grades match", () => {
    assert.deepEqual(
      rollupHalfCoverageToPage(10, [
        half(10, "A", { grade: "VERY_GOOD" }),
        half(10, "B", { grade: "VERY_GOOD" }),
      ]),
      { kind: "grade", grade: "VERY_GOOD" },
    );
  });

  it("ignores entries for other pages", () => {
    assert.deepEqual(
      rollupHalfCoverageToPage(10, [
        half(11, "A"),
        half(11, "B"),
        half(10, "A"),
      ]),
      { kind: "partial", assessedHalves: 1, totalHalves: 2 },
    );
  });
});
