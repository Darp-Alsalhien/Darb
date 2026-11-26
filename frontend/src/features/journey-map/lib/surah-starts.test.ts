import assert from "node:assert/strict";
import { describe, it } from "node:test";

import { JUZ_PAGE_STARTS } from "../../mushaf/data/juz-page-starts.ts";
import { surahStartPage, surahStartsInJuz } from "./surah-starts.ts";

const SURAH_COUNT = 114;
const JUZ_COUNT = JUZ_PAGE_STARTS.length;

describe("surahStartPage", () => {
  it("matches known Madinah mushaf start pages", () => {
    const truth: Array<[number, number]> = [
      [1, 1],
      [2, 2],
      [3, 50],
      [4, 77],
      [78, 582],
      [114, 604],
    ];
    for (const [surah, page] of truth) {
      assert.equal(surahStartPage(surah), page, `surah ${surah}`);
    }
  });

  it("resolves every surah and never goes backwards", () => {
    let previous = 0;
    for (let surah = 1; surah <= SURAH_COUNT; surah++) {
      const page = surahStartPage(surah);
      assert.ok(page >= previous, `surah ${surah} starts before surah ${surah - 1}`);
      previous = page;
    }
  });

  it("rejects surahs outside 1..114", () => {
    assert.throws(() => surahStartPage(0));
    assert.throws(() => surahStartPage(SURAH_COUNT + 1));
  });
});

describe("surahStartsInJuz", () => {
  it("lists the surahs starting in juz 1", () => {
    assert.deepEqual(surahStartsInJuz(1), [
      { surah: 1, page: 1 },
      { surah: 2, page: 2 },
    ]);
  });

  it("is ascending by page then surah", () => {
    for (let juz = 1; juz <= JUZ_COUNT; juz++) {
      const starts = surahStartsInJuz(juz);
      for (let i = 1; i < starts.length; i++) {
        const [a, b] = [starts[i - 1]!, starts[i]!];
        assert.ok(a.page < b.page || (a.page === b.page && a.surah < b.surah));
      }
    }
  });

  it("covers every surah exactly once across all juz", () => {
    const surahs = Array.from({ length: JUZ_COUNT }, (_, index) =>
      surahStartsInJuz(index + 1).map((start) => start.surah),
    ).flat();
    assert.deepEqual(
      [...surahs].sort((a, b) => a - b),
      Array.from({ length: SURAH_COUNT }, (_, index) => index + 1),
    );
  });

  it("returns every surah of a page that starts several", () => {
    const onLastPage = surahStartsInJuz(30).filter((start) => start.page === 604);
    assert.deepEqual(onLastPage, [
      { surah: 112, page: 604 },
      { surah: 113, page: 604 },
      { surah: 114, page: 604 },
    ]);
  });
});

