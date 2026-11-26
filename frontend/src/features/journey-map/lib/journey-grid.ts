export const JUZ_COUNT = 30;
export const BOARD_COLUMNS = 6;
export const BOARD_ROWS = 5;

export interface BoardCell {
  row: number;
  /** Visual column: 0 is the left edge in every locale. */
  col: number;
}

interface BoardStep {
  rowDelta: number;
  colDelta: number;
}

/**
 * Juz 1 is top-right and every row runs in the opposite direction to the one
 * above it, so the juz order reads as one snake path across the board.
 */
export function boardCellForJuz(juz: number): BoardCell {
  if (!Number.isInteger(juz) || juz < 1 || juz > JUZ_COUNT) {
    throw new RangeError(`Juz must be an integer from 1 to ${JUZ_COUNT}, got ${juz}`);
  }
  const index = juz - 1;
  const row = Math.floor(index / BOARD_COLUMNS);
  const indexInRow = index % BOARD_COLUMNS;
  const col = row % 2 === 0 ? BOARD_COLUMNS - 1 - indexInRow : indexInRow;
  return { row, col };
}

export function juzAtBoardCell(cell: BoardCell): number | null {
  const { row, col } = cell;
  if (row < 0 || row >= BOARD_ROWS || col < 0 || col >= BOARD_COLUMNS) {
    return null;
  }
  const indexInRow = row % 2 === 0 ? BOARD_COLUMNS - 1 - col : col;
  return row * BOARD_COLUMNS + indexInRow + 1;
}

/** Arrow keys move one visual cell; any other key or a blocked edge keeps the juz. */
export function nextJuzForArrowKey(juz: number, key: string): number {
  const step = boardStepForArrowKey(key);
  if (step === null) {
    return juz;
  }
  const cell = boardCellForJuz(juz);
  const target = {
    row: cell.row + step.rowDelta,
    col: cell.col + step.colDelta,
  };
  return juzAtBoardCell(target) ?? juz;
}

function boardStepForArrowKey(key: string): BoardStep | null {
  switch (key) {
    case "ArrowLeft":
      return { rowDelta: 0, colDelta: -1 };
    case "ArrowRight":
      return { rowDelta: 0, colDelta: 1 };
    case "ArrowUp":
      return { rowDelta: -1, colDelta: 0 };
    case "ArrowDown":
      return { rowDelta: 1, colDelta: 0 };
    default:
      return null;
  }
}
