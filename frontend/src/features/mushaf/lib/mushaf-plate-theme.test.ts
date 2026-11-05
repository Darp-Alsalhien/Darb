import assert from "node:assert/strict";
import { afterEach, beforeEach, describe, it } from "node:test";

import {
  getMushafPlateTheme,
  MUSHAF_PLATE_THEME_STORAGE_KEY,
  setMushafPlateTheme,
} from "./mushaf-plate-theme.ts";

const memory = new Map<string, string>();

const localStorageMock: Storage = {
  get length() {
    return memory.size;
  },
  clear() {
    memory.clear();
  },
  getItem(key: string) {
    return memory.has(key) ? memory.get(key)! : null;
  },
  key(index: number) {
    return [...memory.keys()][index] ?? null;
  },
  removeItem(key: string) {
    memory.delete(key);
  },
  setItem(key: string, value: string) {
    memory.set(key, String(value));
  },
};

describe("mushaf-plate-theme persistence", () => {
  beforeEach(() => {
    memory.clear();
    Object.defineProperty(globalThis, "localStorage", {
      configurable: true,
      value: localStorageMock,
    });
  });

  afterEach(() => {
    memory.clear();
  });

  it("defaults to day when unset", () => {
    assert.equal(getMushafPlateTheme(), "day");
  });

  it("persists and reads night theme", () => {
    setMushafPlateTheme("night");
    assert.equal(
      localStorage.getItem(MUSHAF_PLATE_THEME_STORAGE_KEY),
      "night",
    );
    assert.equal(getMushafPlateTheme(), "night");
  });

  it("persists day theme", () => {
    setMushafPlateTheme("night");
    setMushafPlateTheme("day");
    assert.equal(localStorage.getItem(MUSHAF_PLATE_THEME_STORAGE_KEY), "day");
    assert.equal(getMushafPlateTheme(), "day");
  });

  it("ignores invalid stored values", () => {
    localStorage.setItem(MUSHAF_PLATE_THEME_STORAGE_KEY, "sepia");
    assert.equal(getMushafPlateTheme(), "day");
  });

  it("uses a distinct key from app theme", () => {
    assert.equal(MUSHAF_PLATE_THEME_STORAGE_KEY, "darb.mushaf-plate-theme");
    assert.notEqual(MUSHAF_PLATE_THEME_STORAGE_KEY, "darb.app-theme");
  });
});
