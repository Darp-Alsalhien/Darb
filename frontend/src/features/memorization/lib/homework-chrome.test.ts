import { describe, expect, it } from "vitest";

import {
  getHomeworkChromeScope,
  halvesForHomeworkLine,
} from "./homework-chrome.ts";

describe("getHomeworkChromeScope", () => {
  it("returns null when lesson is null/undefined", () => {
    expect(getHomeworkChromeScope(null)).toBeNull();
    expect(getHomeworkChromeScope(undefined)).toBeNull();
  });

  it("returns null when halfPageIds empty and ayah incomplete", () => {
    expect(getHomeworkChromeScope({ halfPageIds: [] })).toBeNull();
    expect(
      getHomeworkChromeScope({
        halfPageIds: [],
        surahFrom: 1,
        ayahFrom: 1,
        surahTo: 1,
        ayahTo: null,
      }),
    ).toBeNull();
  });

  it("returns half kind from halfPageIds (ignores ayah fields)", () => {
    expect(
      getHomeworkChromeScope({
        halfPageIds: ["1-A", "2-B"],
        surahFrom: 1,
        ayahFrom: 1,
        surahTo: 1,
        ayahTo: 7,
      }),
    ).toEqual({
      kind: "half",
      halves: [
        { page: 1, half: "A" },
        { page: 2, half: "B" },
      ],
    });
  });

  it("skips invalid half IDs; null if none parse", () => {
    expect(
      getHomeworkChromeScope({ halfPageIds: ["not-a-half"] }),
    ).toBeNull();
    expect(
      getHomeworkChromeScope({ halfPageIds: ["bad", "1-B"] }),
    ).toEqual({
      kind: "half",
      halves: [{ page: 1, half: "B" }],
    });
  });

  it("returns ayah kind when halfPageIds empty and range complete", () => {
    expect(
      getHomeworkChromeScope({
        halfPageIds: [],
        surahFrom: 1,
        ayahFrom: 5,
        surahTo: 1,
        ayahTo: 7,
      }),
    ).toEqual({
      kind: "ayah",
      surahFrom: 1,
      ayahFrom: 5,
      surahTo: 1,
      ayahTo: 7,
    });
  });
});

describe("halvesForHomeworkLine", () => {
  const halves = [
    { page: 1, half: "A" as const },
    { page: 2, half: "B" as const },
  ];

  it("filters to current page when any match", () => {
    expect(halvesForHomeworkLine(halves, 1)).toEqual([
      { page: 1, half: "A" },
    ]);
  });

  it("returns all halves when none on page", () => {
    expect(halvesForHomeworkLine(halves, 99)).toEqual(halves);
  });
});
