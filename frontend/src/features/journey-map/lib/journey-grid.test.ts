import assert from "node:assert/strict";
import { describe, it } from "node:test";

import {
  BOARD_COLUMNS,
  BOARD_ROWS,
  JUZ_COUNT,
  boardCellForJuz,
  juzAtBoardCell,
  nextJuzForArrowKey,
} from "./journey-grid.ts";

const ALL_JUZ = Array.from({ length: JUZ_COUNT }, (_, index) => index + 1);

describe("boardCellForJuz", () => {
  it("places juz 1 at the top-right and juz 6 at the top-left", () => {
    assert.deepEqual(boardCellForJuz(1), { row: 0, col: BOARD_COLUMNS - 1 });
    assert.deepEqual(boardCellForJuz(6), { row: 0, col: 0 });
  });

  it("turns the snake at the end of each row", () => {
    assert.deepEqual(boardCellForJuz(7), { row: 1, col: 0 });
    assert.deepEqual(boardCellForJuz(12), { row: 1, col: BOARD_COLUMNS - 1 });
    assert.deepEqual(boardCellForJuz(30), { row: 4, col: 0 });
  });

  it("covers every board cell exactly once", () => {
    const cellKeys = new Set(
      ALL_JUZ.map((juz) => {
        const cell = boardCellForJuz(juz);
        return `${cell.row}:${cell.col}`;
      }),
    );
    assert.equal(cellKeys.size, BOARD_ROWS * BOARD_COLUMNS);
  });

  it("rejects juz numbers outside 1..30", () => {
    assert.throws(() => boardCellForJuz(0), RangeError);
    assert.throws(() => boardCellForJuz(31), RangeError);
    assert.throws(() => boardCellForJuz(1.5), RangeError);
  });
});

describe("juzAtBoardCell", () => {
  it("inverts boardCellForJuz for all thirty juz", () => {
    for (const juz of ALL_JUZ) {
      assert.equal(juzAtBoardCell(boardCellForJuz(juz)), juz);
    }
  });

  it("returns null for cells outside the board", () => {
    assert.equal(juzAtBoardCell({ row: -1, col: 0 }), null);
    assert.equal(juzAtBoardCell({ row: BOARD_ROWS, col: 0 }), null);
    assert.equal(juzAtBoardCell({ row: 0, col: -1 }), null);
    assert.equal(juzAtBoardCell({ row: 0, col: BOARD_COLUMNS }), null);
  });
});

describe("nextJuzForArrowKey", () => {
  it("moves one visual cell in each arrow direction", () => {
    assert.equal(nextJuzForArrowKey(1, "ArrowLeft"), 2);
    assert.equal(nextJuzForArrowKey(6, "ArrowRight"), 5);
    assert.equal(nextJuzForArrowKey(1, "ArrowDown"), 12);
    assert.equal(nextJuzForArrowKey(7, "ArrowUp"), 6);
  });

  it("keeps the juz at board edges", () => {
    assert.equal(nextJuzForArrowKey(1, "ArrowRight"), 1);
    assert.equal(nextJuzForArrowKey(1, "ArrowUp"), 1);
    assert.equal(nextJuzForArrowKey(6, "ArrowLeft"), 6);
    assert.equal(nextJuzForArrowKey(30, "ArrowDown"), 30);
    assert.equal(nextJuzForArrowKey(30, "ArrowLeft"), 30);
  });

  it("keeps the juz for keys that are not arrows", () => {
    assert.equal(nextJuzForArrowKey(15, "Enter"), 15);
    assert.equal(nextJuzForArrowKey(15, "Home"), 15);
    assert.equal(nextJuzForArrowKey(15, "toString"), 15);
  });
});
