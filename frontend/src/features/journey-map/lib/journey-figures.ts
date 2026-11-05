export const JOURNEY_FIGURE_KEYS = [
  "lantern",
  "camel",
  "dove",
  "star",
  "boat",
  "falcon",
  "moon",
  "palm",
  "kite",
  "owl",
  "fox",
  "key",
] as const;

export type JourneyFigureKey = (typeof JOURNEY_FIGURE_KEYS)[number];

const FNV_OFFSET_BASIS_32 = 0x811c9dc5;
const FNV_PRIME_32 = 0x01000193;

/**
 * Derived from the id instead of stored, so a student keeps the same figure
 * without any new persistence.
 */
export function figureKeyForStudent(studentId: string): JourneyFigureKey {
  let hash = FNV_OFFSET_BASIS_32;
  for (let index = 0; index < studentId.length; index++) {
    hash ^= studentId.charCodeAt(index);
    hash = Math.imul(hash, FNV_PRIME_32);
  }
  return JOURNEY_FIGURE_KEYS[(hash >>> 0) % JOURNEY_FIGURE_KEYS.length];
}
