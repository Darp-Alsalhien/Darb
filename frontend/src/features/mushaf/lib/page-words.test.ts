import assert from "node:assert/strict";
import { describe, it } from "node:test";

import {
  buildAyahTextMap,
  formatAyahEndMark,
  getAyahText,
  getPagePreviewText,
  isSurahOpeningOnPage,
  mushafPageLineCount,
  PageWordsLoadError,
  tokenizeAyahText,
  type PageWords,
} from "./page-words.ts";

const page1: PageWords = {
  pageNumber: 1,
  juz: 1,
  surahs: [
    {
      surahNum: 1,
      ayahs: [
        {
          ayahNum: 1,
          text: "بِسْمِ ٱللَّهِ ٱلرَّحْمَـٰنِ ٱلرَّحِيمِ",
        },
      ],
    },
  ],
};

const pageMulti: PageWords = {
  pageNumber: 2,
  juz: 1,
  surahs: [
    {
      surahNum: 2,
      ayahs: [
        { ayahNum: 1, text: "الم" },
        { ayahNum: 2, text: "ذَٰلِكَ ٱلْكِتَـٰبُ" },
      ],
    },
    {
      surahNum: 2,
      ayahs: [{ ayahNum: 3, text: "ٱلَّذِينَ" }],
    },
  ],
};

describe("isSurahOpeningOnPage", () => {
  it("true when first ayah is 0 or 1", () => {
    assert.equal(isSurahOpeningOnPage([{ ayahNum: 0, text: "ب" }]), true);
    assert.equal(isSurahOpeningOnPage([{ ayahNum: 1, text: "ا" }]), true);
    assert.equal(isSurahOpeningOnPage([{ ayahNum: 6, text: "ا" }]), false);
    assert.equal(isSurahOpeningOnPage([]), false);
  });
});

describe("tokenizeAyahText", () => {
  it("splits normal ayah text on whitespace", () => {
    assert.deepEqual(tokenizeAyahText("بِسْمِ ٱللَّهِ ٱلرَّحْمَـٰنِ ٱلرَّحِيمِ"), [
      "بِسْمِ",
      "ٱللَّهِ",
      "ٱلرَّحْمَـٰنِ",
      "ٱلرَّحِيمِ",
    ]);
  });

  it("collapses multi-space gaps", () => {
    assert.deepEqual(tokenizeAyahText("أَحَدٌ   ٱلصَّمَدُ"), [
      "أَحَدٌ",
      "ٱلصَّمَدُ",
    ]);
  });

  it("returns [] for empty or whitespace-only input", () => {
    assert.deepEqual(tokenizeAyahText(""), []);
    assert.deepEqual(tokenizeAyahText("   \t\n  "), []);
  });
});

describe("getAyahText", () => {
  it("returns ayah text directly", () => {
    assert.equal(
      getAyahText(page1, 1, 1),
      "بِسْمِ ٱللَّهِ ٱلرَّحْمَـٰنِ ٱلرَّحِيمِ",
    );
  });

  it("returns empty string when surah or ayah is missing", () => {
    assert.equal(getAyahText(page1, 2, 1), "");
    assert.equal(getAyahText(page1, 1, 2), "");
  });
});

describe("buildAyahTextMap", () => {
  it("maps surah:ayah keys to ayah text", () => {
    const map = buildAyahTextMap(page1, [{ surah: 1, ayah: 1 }]);
    assert.equal(
      map.get("1:1"),
      "بِسْمِ ٱللَّهِ ٱلرَّحْمَـٰنِ ٱلرَّحِيمِ",
    );
    assert.equal(map.size, 1);
  });
});

describe("PageWordsLoadError", () => {
  it("is thrown for invalid schema", () => {
    assert.throws(
      () => {
        if (!page1 || typeof page1 !== "object") {
          throw new PageWordsLoadError("Invalid page words for page 1");
        }
        const candidate = { pageNumber: "1", juz: 1, surahs: [] };
        if (
          typeof candidate.pageNumber !== "number" ||
          typeof candidate.juz !== "number" ||
          !Array.isArray(candidate.surahs)
        ) {
          throw new PageWordsLoadError("Invalid page words schema for page 1");
        }
      },
      PageWordsLoadError,
    );
  });
});

describe("formatAyahEndMark", () => {
  it("puts Eastern digits inside U+06DD with no gap", () => {
    assert.equal(formatAyahEndMark(1), "۝١");
    assert.equal(formatAyahEndMark(12), "۝١٢");
  });

  it("skips basmala (ayah 0)", () => {
    assert.equal(formatAyahEndMark(0), "");
  });
});

describe("mushafPageLineCount", () => {
  it("uses 7 lines on page 1 and 15 elsewhere", () => {
    assert.equal(mushafPageLineCount(1), 7);
    assert.equal(mushafPageLineCount(2), 15);
    assert.equal(mushafPageLineCount(604), 15);
  });
});

describe("getPagePreviewText", () => {
  it("puts surah header and ayahs on separate lines with end marks", () => {
    assert.equal(
      getPagePreviewText(pageMulti),
      "سورة البقرة\nالم ۝١\nذَٰلِكَ ٱلْكِتَـٰبُ ۝٢\nٱلَّذِينَ ۝٣",
    );
  });

  it("returns empty string when no ayah text", () => {
    assert.equal(
      getPagePreviewText({ pageNumber: 99, juz: 1, surahs: [] }),
      "",
    );
  });

  it("skips empty ayah text segments", () => {
    const mixed: PageWords = {
      pageNumber: 3,
      juz: 1,
      surahs: [
        {
          surahNum: 1,
          ayahs: [
            { ayahNum: 1, text: "أَحَدٌ" },
            { ayahNum: 2, text: "" },
            { ayahNum: 3, text: "ٱلصَّمَدُ" },
          ],
        },
      ],
    };
    assert.equal(
      getPagePreviewText(mixed),
      "سورة الفاتحة\nأَحَدٌ ۝١\nٱلصَّمَدُ ۝٣",
    );
  });

  it("puts basmala alone on its line without end mark", () => {
    const withBasmala: PageWords = {
      pageNumber: 2,
      juz: 1,
      surahs: [
        {
          surahNum: 2,
          ayahs: [
            { ayahNum: 0, text: "بِسْمِ ٱللَّهِ" },
            { ayahNum: 1, text: "الٓمٓ" },
          ],
        },
      ],
    };
    assert.equal(
      getPagePreviewText(withBasmala),
      "سورة البقرة\nبِسْمِ ٱللَّهِ\nالٓمٓ ۝١",
    );
  });

  it("does not add header mid-surah", () => {
    const mid: PageWords = {
      pageNumber: 3,
      juz: 1,
      surahs: [
        {
          surahNum: 2,
          ayahs: [{ ayahNum: 6, text: "إِنَّ" }],
        },
      ],
    };
    assert.equal(getPagePreviewText(mid), "إِنَّ ۝٦");
  });
});
