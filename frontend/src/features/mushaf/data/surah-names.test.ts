import assert from "node:assert/strict";
import { describe, it } from "node:test";

import {
  formatSurahHeader,
  getSurahNameAr,
  surahHasSeparateBasmala,
} from "./surah-names.ts";

describe("getSurahNameAr", () => {
  it("returns Arabic names for valid surahs", () => {
    assert.equal(getSurahNameAr(1), "الفاتحة");
    assert.equal(getSurahNameAr(2), "البقرة");
    assert.equal(getSurahNameAr(114), "الناس");
  });

  it("returns empty for out of range", () => {
    assert.equal(getSurahNameAr(0), "");
    assert.equal(getSurahNameAr(115), "");
  });
});

describe("formatSurahHeader", () => {
  it("prefixes سورة", () => {
    assert.equal(formatSurahHeader(2), "سورة البقرة");
  });
});

describe("surahHasSeparateBasmala", () => {
  it("skips Fatiha and Tawbah", () => {
    assert.equal(surahHasSeparateBasmala(1), false);
    assert.equal(surahHasSeparateBasmala(9), false);
    assert.equal(surahHasSeparateBasmala(2), true);
  });
});
