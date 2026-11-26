import assert from "node:assert/strict";
import { describe, it } from "node:test";

import { JOURNEY_FIGURE_KEYS, figureKeyForStudent } from "./journey-figures.ts";

const GENERATED_STUDENT_COUNT = 1200;

describe("JOURNEY_FIGURE_KEYS", () => {
  it("lists twelve distinct figures", () => {
    assert.equal(JOURNEY_FIGURE_KEYS.length, 12);
    assert.equal(new Set(JOURNEY_FIGURE_KEYS).size, 12);
  });
});

describe("figureKeyForStudent", () => {
  it("returns the same figure for the same student every time", () => {
    assert.equal(figureKeyForStudent("student-42"), figureKeyForStudent("student-42"));
  });

  it("matches FNV-1a reference values modulo the figure count", () => {
    assert.equal(figureKeyForStudent(""), "camel");
    assert.equal(figureKeyForStudent("a"), "boat");
  });

  it("reaches every figure across a generated student population", () => {
    const seen = new Set<string>();
    for (let index = 0; index < GENERATED_STUDENT_COUNT; index++) {
      seen.add(figureKeyForStudent(`student-${index}`));
    }
    assert.deepEqual([...seen].sort(), [...JOURNEY_FIGURE_KEYS].sort());
  });
});
