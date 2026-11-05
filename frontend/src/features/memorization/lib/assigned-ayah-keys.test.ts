import { describe, expect, it } from "vitest";

import {
  expandLessonAssignedKeys,
  groupStampsByHalf,
} from "./assigned-ayah-keys.ts";

describe("expandLessonAssignedKeys", () => {
  it("expands half-page IDs via getHalfEntry", () => {
    const keys = expandLessonAssignedKeys(
      { halfPageIds: ["1-A", "1-B"] },
      (id) => {
        if (id === "1-A") {
          return { surahFrom: 1, ayahFrom: 1, surahTo: 1, ayahTo: 2 };
        }
        if (id === "1-B") {
          return { surahFrom: 1, ayahFrom: 3, surahTo: 1, ayahTo: 3 };
        }
        return undefined;
      },
    );

    expect([...keys].toSorted()).toEqual(["1:1", "1:2", "1:3"]);
  });

  it("skips unknown half IDs", () => {
    const keys = expandLessonAssignedKeys(
      { halfPageIds: ["999-A"] },
      () => undefined,
    );
    expect(keys.size).toBe(0);
  });

  it("expands ayah-range mode when halfPageIds empty", () => {
    const keys = expandLessonAssignedKeys(
      {
        halfPageIds: [],
        surahFrom: 1,
        ayahFrom: 5,
        surahTo: 1,
        ayahTo: 7,
      },
      () => undefined,
    );
    expect([...keys].toSorted()).toEqual(["1:5", "1:6", "1:7"]);
  });

  it("prefers half IDs over ayah fields when both present", () => {
    const keys = expandLessonAssignedKeys(
      {
        halfPageIds: ["2-A"],
        surahFrom: 1,
        ayahFrom: 1,
        surahTo: 1,
        ayahTo: 50,
      },
      (id) =>
        id === "2-A"
          ? { surahFrom: 2, ayahFrom: 1, surahTo: 2, ayahTo: 1 }
          : undefined,
    );
    expect([...keys]).toEqual(["2:1"]);
  });

  it("returns empty set when neither mode is populated", () => {
    const keys = expandLessonAssignedKeys({ halfPageIds: [] }, () => undefined);
    expect(keys.size).toBe(0);
  });
});

describe("groupStampsByHalf", () => {
  const isInHalf = (
    _page: number,
    half: "A" | "B",
    surah: number,
    ayah: number,
  ): boolean => {
    if (half === "A") return surah === 1 && ayah <= 2;
    return surah === 1 && ayah >= 3;
  };

  it("splits stamps into A and B", () => {
    const stamps = [
      { surah: 1, ayah: 1, type: "TAJWEED" },
      { surah: 1, ayah: 3, type: "HIFZ" },
      { surah: 1, ayah: 2, type: "TAJWEED" },
    ];
    const { A, B } = groupStampsByHalf(1, stamps, isInHalf);
    expect(A).toEqual([
      { surah: 1, ayah: 1, type: "TAJWEED" },
      { surah: 1, ayah: 2, type: "TAJWEED" },
    ]);
    expect(B).toEqual([{ surah: 1, ayah: 3, type: "HIFZ" }]);
  });

  it("drops stamps that match neither half", () => {
    const { A, B } = groupStampsByHalf(
      1,
      [{ surah: 99, ayah: 1, type: "HIFZ" }],
      isInHalf,
    );
    expect(A).toEqual([]);
    expect(B).toEqual([]);
  });
});
