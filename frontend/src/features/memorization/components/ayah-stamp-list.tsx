import { useTranslation } from "react-i18next";

import type { MemorizationStamp } from "@/features/memorization/types/index.ts";
import { stampKey } from "@/features/memorization/hooks/use-stamp-session.ts";
import { tokenizeAyahText } from "@/features/mushaf/lib/page-words.ts";
import { cn } from "@/lib/utils";

interface AyahStampListProps {
  ayahs: Array<{ surah: number; ayah: number }>;
  stamps: MemorizationStamp[];
  /** Full ayah text by stampKey; used to resolve wordIndex → token. */
  ayahTextMap?: Map<string, string>;
  /** `null`/`undefined` = no homework mask; `Set` = stars + quiet + click gate. */
  assignedKeys?: Set<string> | null;
  readonly?: boolean;
  onAyahClick?: (surah: number, ayah: number) => void;
}

function wordChipLabel(
  ayahTextMap: Map<string, string> | undefined,
  key: string,
  wordIndex: number,
): string {
  const text = ayahTextMap?.get(key);
  if (text == null) return `#${wordIndex}`;
  return tokenizeAyahText(text)[wordIndex] ?? `#${wordIndex}`;
}

export function AyahStampList({
  ayahs,
  stamps,
  ayahTextMap,
  assignedKeys = null,
  readonly,
  onAyahClick,
}: AyahStampListProps) {
  const { t } = useTranslation("app");
  const assignedLabel = t("memorization.assignedAyah");
  const masked = assignedKeys != null;

  // ponytail: Map group is enough; order follows `ayahs`, not stamp insertion
  const stampsByAyah = new Map<string, MemorizationStamp[]>();
  for (const stamp of stamps) {
    const key = stampKey(stamp);
    const list = stampsByAyah.get(key) ?? [];
    list.push(stamp);
    stampsByAyah.set(key, list);
  }

  return (
    <ul className="flex flex-col gap-0.5 overflow-y-auto text-sm">
      {ayahs.map(({ surah, ayah }) => {
        const key = stampKey({ surah, ayah });
        const ayahStamps = stampsByAyah.get(key) ?? [];
        const assigned = !masked || assignedKeys.has(key);
        const quiet = masked && !assigned;
        const interactive = !readonly && !!onAyahClick && assigned;

        return (
          <li key={key} className="rounded-md">
            <button
              type="button"
              disabled={!interactive}
              onClick={() => onAyahClick?.(surah, ayah)}
              className={cn(
                "flex w-full items-center gap-2 rounded-md px-2 py-1 text-start transition-colors",
                interactive ? "hover:bg-muted cursor-pointer" : "cursor-default",
                ayahStamps.length > 0 && "bg-muted/40",
              )}
              style={quiet ? { opacity: 0.55 } : undefined}
            >
              <span className="flex shrink-0 items-center gap-1 font-medium tabular-nums text-muted-foreground">
                {masked && assigned ? (
                  <span aria-label={assignedLabel} className="leading-none">
                    ★
                  </span>
                ) : null}
                {surah}:{ayah}
              </span>
            </button>
            {ayahStamps.length > 0 ? (
              <ul className="ms-7 flex flex-wrap gap-1 pb-1 pe-2">
                {ayahStamps.map((stamp) => {
                  const typeLabel =
                    stamp.type === "TAJWEED"
                      ? t("memorization.stampTajweed")
                      : t("memorization.stampHifz");
                  const wordIndex = stamp.wordIndex;
                  return (
                    <li
                      key={`${stamp.type}:${wordIndex ?? "full"}`}
                      className={cn(
                        "inline-flex max-w-full items-center gap-1 rounded border px-1.5 py-0.5 text-xs leading-tight",
                        stamp.type === "TAJWEED"
                          ? "border-amber-500/50 text-amber-800 dark:text-amber-200"
                          : "border-red-500/50 text-red-800 dark:text-red-200",
                      )}
                    >
                      <span className="shrink-0">{typeLabel}</span>
                      {wordIndex != null ? (
                        <span
                          className="font-arabic truncate rounded bg-muted px-1"
                          dir="rtl"
                        >
                          {wordChipLabel(ayahTextMap, key, wordIndex)}
                        </span>
                      ) : null}
                    </li>
                  );
                })}
              </ul>
            ) : null}
          </li>
        );
      })}
    </ul>
  );
}
