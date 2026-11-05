import { describe, expect, it } from "vitest";

import {
  mergeAttemptStamps,
  paintAyahRangeStamps,
  stampTargetKey,
  toggleStampInList,
} from "./use-stamp-session.ts";

describe("mergeAttemptStamps", () => {
  it("keeps multiple wordIndex stamps for same surah+ayah+type", () => {
    const word0 = {
      type: "TAJWEED" as const,
      surah: 1,
      ayah: 1,
      wordIndex: 0,
    };
    const word2 = {
      type: "TAJWEED" as const,
      surah: 1,
      ayah: 1,
      wordIndex: 2,
    };
    const full = {
      type: "TAJWEED" as const,
      surah: 1,
      ayah: 1,
      wordIndex: null,
    };
    const hifzSameAyah = {
      type: "HIFZ" as const,
      surah: 1,
      ayah: 1,
      wordIndex: 0,
    };

    const merged = mergeAttemptStamps([word0, full], [word2, word0, hifzSameAyah]);

    expect(merged).toEqual([word0, full, word2, hifzSameAyah]);
  });
});

describe("stampTargetKey", () => {
  it("uses full when wordIndex is null or undefined", () => {
    expect(
      stampTargetKey({ type: "TAJWEED", surah: 1, ayah: 2, wordIndex: null }),
    ).toBe("TAJWEED:1:2:full");
    expect(stampTargetKey({ type: "HIFZ", surah: 1, ayah: 2 })).toBe(
      "HIFZ:1:2:full",
    );
  });

  it("includes numeric wordIndex", () => {
    expect(
      stampTargetKey({ type: "TAJWEED", surah: 2, ayah: 5, wordIndex: 3 }),
    ).toBe("TAJWEED:2:5:3");
  });
});

describe("toggleStampInList", () => {
  it("adds then removes same type+target (dedup toggle)", () => {
    const a = {
      type: "TAJWEED" as const,
      surah: 1,
      ayah: 1,
      wordIndex: null,
    };
    const once = toggleStampInList([], a);
    expect(once).toEqual([a]);
    expect(toggleStampInList(once, a)).toEqual([]);
  });

  it("keeps word and full-ayah stamps distinct", () => {
    const full = {
      type: "TAJWEED" as const,
      surah: 1,
      ayah: 1,
      wordIndex: null,
    };
    const word = {
      type: "TAJWEED" as const,
      surah: 1,
      ayah: 1,
      wordIndex: 0,
    };
    const both = toggleStampInList(toggleStampInList([], full), word);
    expect(both).toHaveLength(2);
    expect(toggleStampInList(both, word)).toEqual([full]);
  });

  it("does not add past max", () => {
    const stamps = [
      { type: "HIFZ" as const, surah: 1, ayah: 1, wordIndex: null },
    ];
    expect(
      toggleStampInList(
        stamps,
        { type: "HIFZ", surah: 1, ayah: 2, wordIndex: null },
        1,
      ),
    ).toEqual(stamps);
  });
});

describe("paintAyahRangeStamps", () => {
  it("expands ayahs as full-ayah stamps (range paints on)", () => {
    const next = paintAyahRangeStamps(
      [],
      [
        { surah: 1, ayah: 1 },
        { surah: 1, ayah: 2 },
      ],
      "TAJWEED",
    );
    expect(next).toEqual([
      { type: "TAJWEED", surah: 1, ayah: 1, wordIndex: null },
      { type: "TAJWEED", surah: 1, ayah: 2, wordIndex: null },
    ]);
  });

  it("skips existing targets instead of toggling off", () => {
    const existing = [
      { type: "TAJWEED" as const, surah: 1, ayah: 1, wordIndex: null },
    ];
    const next = paintAyahRangeStamps(
      existing,
      [
        { surah: 1, ayah: 1 },
        { surah: 1, ayah: 2 },
      ],
      "TAJWEED",
    );
    expect(next).toEqual([
      { type: "TAJWEED", surah: 1, ayah: 1, wordIndex: null },
      { type: "TAJWEED", surah: 1, ayah: 2, wordIndex: null },
    ]);
  });
});
