import assert from "node:assert/strict";
import { afterEach, beforeEach, describe, it } from "node:test";

import {
  APP_THEME_STORAGE_KEY,
  applyAppTheme,
  getAppTheme,
  setAppTheme,
} from "./app-theme.ts";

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

class FakeClassList {
  private readonly tokens = new Set<string>();

  add(...tokens: string[]) {
    for (const token of tokens) this.tokens.add(token);
  }

  remove(...tokens: string[]) {
    for (const token of tokens) this.tokens.delete(token);
  }

  contains(token: string) {
    return this.tokens.has(token);
  }

  toggle(token: string, force?: boolean) {
    if (force === true) {
      this.tokens.add(token);
      return true;
    }
    if (force === false) {
      this.tokens.delete(token);
      return false;
    }
    if (this.tokens.has(token)) {
      this.tokens.delete(token);
      return false;
    }
    this.tokens.add(token);
    return true;
  }
}

const classList = new FakeClassList();

describe("app-theme persistence", () => {
  beforeEach(() => {
    memory.clear();
    classList.remove("dark");
    Object.defineProperty(globalThis, "localStorage", {
      configurable: true,
      value: localStorageMock,
    });
    Object.defineProperty(globalThis, "document", {
      configurable: true,
      value: {
        documentElement: { classList },
      },
    });
  });

  afterEach(() => {
    memory.clear();
    classList.remove("dark");
  });

  it("defaults to light when unset", () => {
    assert.equal(getAppTheme(), "light");
  });

  it("persists and reads dark theme", () => {
    setAppTheme("dark");
    assert.equal(localStorage.getItem(APP_THEME_STORAGE_KEY), "dark");
    assert.equal(getAppTheme(), "dark");
    assert.equal(document.documentElement.classList.contains("dark"), true);
  });

  it("persists light and clears dark class", () => {
    applyAppTheme("dark");
    setAppTheme("light");
    assert.equal(localStorage.getItem(APP_THEME_STORAGE_KEY), "light");
    assert.equal(getAppTheme(), "light");
    assert.equal(document.documentElement.classList.contains("dark"), false);
  });

  it("ignores invalid stored values", () => {
    localStorage.setItem(APP_THEME_STORAGE_KEY, "neon");
    assert.equal(getAppTheme(), "light");
  });
});
