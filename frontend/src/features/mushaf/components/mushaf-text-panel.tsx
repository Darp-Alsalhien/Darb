import { useTranslation } from "react-i18next";

import type { MemorizationStamp } from "@/features/memorization/types/index.ts";
import {
  stampKey,
  type SelectionGrain,
} from "@/features/memorization/hooks/use-stamp-session.ts";
import {
  formatSurahHeader,
  surahHasSeparateBasmala,
} from "@/features/mushaf/data/surah-names.ts";
import {
  formatAyahEndMark,
  getAyahText,
  tokenizeAyahText,
  type PageWords,
} from "@/features/mushaf/lib/page-words.ts";
import { cn } from "@/lib/utils";

interface MushafTextPanelProps {
  ayahs: Array<{ surah: number; ayah: number }>;
  ayahTextMap?: Map<string, string>;
  /** When set, surah openings show name header + centered basmala (ayah 0). */
  pageWords?: PageWords | null;
  stamps: MemorizationStamp[];
  /** `null`/`undefined` = no homework mask; `Set` = stars + quiet + click gate. */
  assignedKeys?: Set<string> | null;
  readonly?: boolean;
  selectionGrain?: SelectionGrain;
  onAyahClick?: (surah: number, ayah: number) => void;
  onWordClick?: (surah: number, ayah: number, wordIndex: number) => void;
  /** Range grain: highlight start ayah from first click. */
  rangeAnchor?: { surah: number; ayah: number } | null;
  className?: string;
}

function stampsForAyah(
  stamps: MemorizationStamp[],
  surah: number,
  ayah: number,
): MemorizationStamp[] {
  const key = stampKey({ surah, ayah });
  return stamps.filter((stamp) => stampKey(stamp) === key);
}

function isAyahLevelStamp(stamp: MemorizationStamp): boolean {
  return stamp.wordIndex == null;
}

function SurahOpeningChrome({
  surah,
  basmalaText,
}: {
  surah: number;
  basmalaText: string;
}) {
  const header = formatSurahHeader(surah);
  if (!header && !basmalaText) {
    return null;
  }

  return (
    <div
      className="flex flex-col items-center gap-2 px-2 py-3"
      dir="rtl"
      data-testid={`surah-opening-${surah}`}
    >
      {header ? (
        <div
          className="w-full max-w-sm border-y py-2.5 text-center"
          style={{
            borderColor:
              "color-mix(in srgb, var(--mushaf-plate-marker) 45%, transparent)",
          }}
        >
          <p
            className="font-arabic text-lg tracking-wide sm:text-xl"
            style={{ color: "var(--mushaf-plate-marker)" }}
          >
            {header}
          </p>
        </div>
      ) : null}
      {basmalaText ? (
        <p
          className="font-arabic text-center text-xl leading-[2] sm:text-2xl"
          style={{ color: "var(--mushaf-plate-ink)" }}
          data-testid={`basmala-${surah}`}
        >
          {basmalaText}
        </p>
      ) : null}
    </div>
  );
}

function AyahRow({
  surah,
  ayah,
  text,
  stamps,
  assigned,
  masked,
  readonly,
  selectionGrain,
  onAyahClick,
  onWordClick,
  rangeAnchor,
  placeholder,
  assignedLabel,
}: {
  surah: number;
  ayah: number;
  text?: string;
  stamps: MemorizationStamp[];
  assigned: boolean;
  masked: boolean;
  readonly?: boolean;
  selectionGrain: SelectionGrain;
  onAyahClick?: (surah: number, ayah: number) => void;
  onWordClick?: (surah: number, ayah: number, wordIndex: number) => void;
  rangeAnchor?: { surah: number; ayah: number } | null;
  placeholder: string;
  assignedLabel: string;
}) {
  const ayahStamps = stampsForAyah(stamps, surah, ayah);
  const ayahLevelStamps = ayahStamps.filter(isAyahLevelStamp);
  const hasTajweed = ayahStamps.some((s) => s.type === "TAJWEED");
  const hasHifz = ayahStamps.some((s) => s.type === "HIFZ");
  const hasAyahLevelTint = ayahLevelStamps.some(
    (s) => s.type === "TAJWEED" || s.type === "HIFZ",
  );
  const stampedWords = new Set(
    ayahStamps
      .filter((s) => s.wordIndex != null)
      .map((s) => s.wordIndex as number),
  );
  const quiet = masked && !assigned;
  const wordGrain = selectionGrain === "word";
  const rowInteractive =
    !wordGrain && !readonly && !!onAyahClick && assigned;
  const wordInteractive = wordGrain && !readonly && !!onWordClick && assigned;
  const isRangeAnchor =
    rangeAnchor != null &&
    rangeAnchor.surah === surah &&
    rangeAnchor.ayah === ayah;

  const words = text ? tokenizeAyahText(text) : [];

  const endMark = text ? formatAyahEndMark(ayah) : "";
  const ayahEndMark = endMark ? (
    <span
      className="ms-1 inline text-sm opacity-70"
      style={{ color: "var(--mushaf-plate-muted)" }}
      aria-hidden
    >
      {endMark}
    </span>
  ) : null;

  const textBody =
    wordGrain && text ? (
      <span
        className="font-arabic flex-1 text-xl leading-[2] sm:text-2xl"
        dir="rtl"
        style={{ color: "var(--mushaf-plate-ink)" }}
      >
        {words.map((word, wordIndex) => {
          const tinted = stampedWords.has(wordIndex);
          const wordClass = cn(
            "rounded-sm px-0.5",
            wordInteractive &&
              "cursor-pointer hover:bg-[color-mix(in_srgb,var(--mushaf-plate-ink)_8%,transparent)]",
            tinted &&
              "bg-[color-mix(in_srgb,var(--mushaf-plate-marker)_18%,transparent)]",
          );
          if (wordInteractive) {
            return (
              <button
                key={wordIndex}
                type="button"
                onClick={(e) => {
                  e.stopPropagation();
                  onWordClick?.(surah, ayah, wordIndex);
                }}
                className={wordClass}
              >
                {word}
                {wordIndex < words.length - 1 ? " " : null}
              </button>
            );
          }
          return (
            <span key={wordIndex} className={wordClass}>
              {word}
              {wordIndex < words.length - 1 ? " " : null}
            </span>
          );
        })}
        {ayahEndMark}
      </span>
    ) : (
      <span
        className="font-arabic flex-1 text-xl leading-[2] sm:text-2xl"
        dir="rtl"
        style={{ color: "var(--mushaf-plate-ink)" }}
      >
        {text ?? placeholder}
        {ayahEndMark}
      </span>
    );

  const rowClassName = cn(
    "flex w-full items-start gap-2 rounded-md px-2 py-1.5 text-start transition-colors",
    rowInteractive &&
      "cursor-pointer hover:bg-[color-mix(in_srgb,var(--mushaf-plate-ink)_8%,transparent)]",
    !rowInteractive && "cursor-default",
    hasAyahLevelTint &&
      "bg-[color-mix(in_srgb,var(--mushaf-plate-marker)_12%,transparent)]",
    isRangeAnchor &&
      "ring-1 ring-[color-mix(in_srgb,var(--mushaf-plate-marker)_40%,transparent)]",
  );

  const meta = (
    <>
      <span
        className="flex shrink-0 items-center gap-1 text-xs font-medium tabular-nums"
        style={{ color: "var(--mushaf-plate-muted)" }}
      >
        {masked && assigned ? (
          <span aria-label={assignedLabel} className="leading-none">
            ★
          </span>
        ) : null}
        {surah}:{ayah}
      </span>
      {textBody}
      <span className="flex shrink-0 gap-1 pt-1">
        {hasTajweed ? (
          <span
            className="size-2.5 rounded-full"
            style={{ backgroundColor: "var(--mushaf-plate-marker)" }}
            title="Tajweed"
          />
        ) : null}
        {hasHifz ? (
          <span className="size-2.5 rounded-full bg-red-500" title="Hifz" />
        ) : null}
      </span>
    </>
  );

  if (rowInteractive) {
    return (
      <button
        type="button"
        disabled={!rowInteractive}
        onClick={() => onAyahClick?.(surah, ayah)}
        className={rowClassName}
        style={quiet ? { opacity: 0.55 } : undefined}
      >
        {meta}
      </button>
    );
  }

  return (
    <div
      className={rowClassName}
      style={quiet ? { opacity: 0.55 } : undefined}
    >
      {meta}
    </div>
  );
}

const plateSurfaceClass =
  "overflow-hidden rounded-lg border shadow-sm [background:var(--mushaf-plate-bg)] [border-color:var(--mushaf-plate-border)] [color:var(--mushaf-plate-ink)]";

export function MushafTextPanel({
  ayahs,
  ayahTextMap,
  pageWords = null,
  stamps,
  assignedKeys = null,
  readonly,
  selectionGrain = "ayah",
  onAyahClick,
  onWordClick,
  rangeAnchor = null,
  className,
}: MushafTextPanelProps) {
  const { t } = useTranslation("app");
  const placeholder = t("memorization.ayahPlaceholder");
  const assignedLabel = t("memorization.assignedAyah");
  const masked = assignedKeys != null;

  return (
    <div className={cn(plateSurfaceClass, className)}>
      <div className="flex max-h-[min(70vh,640px)] flex-col gap-0.5 overflow-y-auto p-4">
        {ayahs.map(({ surah, ayah }) => {
          const key = stampKey({ surah, ayah });
          const assigned = !masked || assignedKeys.has(key);
          const isSurahStart = ayah === 1;
          const basmalaText =
            isSurahStart && pageWords && surahHasSeparateBasmala(surah)
              ? getAyahText(pageWords, surah, 0).trim()
              : "";

          return (
            <div key={key}>
              {isSurahStart ? (
                <SurahOpeningChrome surah={surah} basmalaText={basmalaText} />
              ) : null}
              <AyahRow
                surah={surah}
                ayah={ayah}
                text={ayahTextMap?.get(key)}
                stamps={stamps}
                assigned={assigned}
                masked={masked}
                readonly={readonly}
                selectionGrain={selectionGrain}
                onAyahClick={onAyahClick}
                onWordClick={onWordClick}
                rangeAnchor={rangeAnchor}
                placeholder={placeholder}
                assignedLabel={assignedLabel}
              />
            </div>
          );
        })}
      </div>
    </div>
  );
}
