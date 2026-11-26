import { useCallback, useMemo, useState } from "react";

import type { MemorizationStamp, StampType } from "../types/index.ts";

const MAX_STAMPS = 50;
const NEAR_CAP = 45;

export type SelectionGrain = "word" | "ayah" | "range";

export interface StampSessionState {
  stamps: MemorizationStamp[];
  activeType: StampType;
  selectionGrain: SelectionGrain;
  tajweedCount: number;
  hifzCount: number;
  canAdd: boolean;
  nearCap: boolean;
}

export interface UseStampSessionOptions {
  initialStamps?: MemorizationStamp[];
  readonly?: boolean;
}

export function stampKey(stamp: Pick<MemorizationStamp, "surah" | "ayah">): string {
  return `${stamp.surah}:${stamp.ayah}`;
}

export function stampTargetKey(
  stamp: Pick<MemorizationStamp, "type" | "surah" | "ayah" | "wordIndex">,
): string {
  const wordPart = stamp.wordIndex == null ? "full" : String(stamp.wordIndex);
  return `${stamp.type}:${stamp.surah}:${stamp.ayah}:${wordPart}`;
}

/** Merge A+B attempt stamps for full-page UI; dedupe by type+ayah+wordIndex. */
export function mergeAttemptStamps(
  a: MemorizationStamp[] | undefined,
  b: MemorizationStamp[] | undefined,
): MemorizationStamp[] {
  const seen = new Set<string>();
  const out: MemorizationStamp[] = [];
  for (const stamp of [...(a ?? []), ...(b ?? [])]) {
    const key = stampTargetKey(stamp);
    if (seen.has(key)) continue;
    seen.add(key);
    out.push(stamp);
  }
  return out;
}

/** Same type+target removes; otherwise append if under max. */
export function toggleStampInList(
  stamps: MemorizationStamp[],
  stamp: MemorizationStamp,
  max = MAX_STAMPS,
): MemorizationStamp[] {
  const key = stampTargetKey(stamp);
  const idx = stamps.findIndex((s) => stampTargetKey(s) === key);
  if (idx >= 0) return stamps.filter((_, i) => i !== idx);
  if (stamps.length >= max) return stamps;
  return [...stamps, stamp];
}

/** Range paints on: add-if-missing per ayah, never toggle-off. */
export function paintAyahRangeStamps(
  stamps: MemorizationStamp[],
  ayahs: { surah: number; ayah: number }[],
  type: StampType,
  max = MAX_STAMPS,
): MemorizationStamp[] {
  let next = stamps;
  for (const { surah, ayah } of ayahs) {
    const stamp: MemorizationStamp = { type, surah, ayah, wordIndex: null };
    if (next.some((s) => stampTargetKey(s) === stampTargetKey(stamp))) continue;
    if (next.length >= max) break;
    next = [...next, stamp];
  }
  return next;
}

function normalizeStamp(
  stamp: Omit<MemorizationStamp, "type"> & { type?: StampType },
  activeType: StampType,
): MemorizationStamp {
  return {
    type: stamp.type ?? activeType,
    surah: stamp.surah,
    ayah: stamp.ayah,
    wordIndex: stamp.wordIndex ?? null,
    x: stamp.x,
    y: stamp.y,
  };
}

export function useStampSession(options: UseStampSessionOptions = {}) {
  const { initialStamps = [], readonly = false } = options;
  const [stamps, setStamps] = useState<MemorizationStamp[]>(initialStamps);
  const [activeType, setActiveType] = useState<StampType>("TAJWEED");
  const [selectionGrain, setSelectionGrain] = useState<SelectionGrain>("ayah");

  const counts = useMemo(() => {
    let tajweedCount = 0;
    let hifzCount = 0;
    for (const stamp of stamps) {
      if (stamp.type === "TAJWEED") tajweedCount++;
      else hifzCount++;
    }
    return { tajweedCount, hifzCount };
  }, [stamps]);

  const canAdd = !readonly && stamps.length < MAX_STAMPS;
  const nearCap = stamps.length >= NEAR_CAP;

  const toggleStamp = useCallback(
    (stamp: Omit<MemorizationStamp, "type"> & { type?: StampType }) => {
      if (readonly) return false;
      const next = normalizeStamp(stamp, activeType);
      setStamps((prev) => toggleStampInList(prev, next));
      return true;
    },
    [activeType, readonly],
  );

  // ponytail: addStamp is toggle — same type+target removes
  const addStamp = toggleStamp;

  const addImageStamp = useCallback(
    (x: number, y: number, surah: number, ayah: number) => {
      return toggleStamp({ surah, ayah, x, y, wordIndex: null });
    },
    [toggleStamp],
  );

  const addAyahStamp = useCallback(
    (surah: number, ayah: number) => {
      return toggleStamp({ surah, ayah, wordIndex: null });
    },
    [toggleStamp],
  );

  const addWordStamp = useCallback(
    (surah: number, ayah: number, wordIndex: number) => {
      return toggleStamp({ surah, ayah, wordIndex });
    },
    [toggleStamp],
  );

  const addAyahRange = useCallback(
    (ayahs: { surah: number; ayah: number }[]) => {
      if (readonly) return false;
      setStamps((prev) => paintAyahRangeStamps(prev, ayahs, activeType));
      return true;
    },
    [activeType, readonly],
  );

  const undoLast = useCallback(() => {
    if (readonly) return;
    setStamps((prev) => prev.slice(0, -1));
  }, [readonly]);

  const resetStamps = useCallback((next: MemorizationStamp[] = []) => {
    setStamps(next);
  }, []);

  const state: StampSessionState = {
    stamps,
    activeType,
    selectionGrain,
    ...counts,
    canAdd,
    nearCap,
  };

  return {
    ...state,
    setActiveType,
    setSelectionGrain,
    addStamp,
    toggleStamp,
    addImageStamp,
    addAyahStamp,
    addWordStamp,
    addAyahRange,
    undoLast,
    resetStamps,
  };
}
