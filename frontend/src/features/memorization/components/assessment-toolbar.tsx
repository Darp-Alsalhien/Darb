import { useTranslation } from "react-i18next";

import { Button } from "@/components/ui/button.tsx";
import type { SelectionGrain } from "@/features/memorization/hooks/use-stamp-session.ts";
import type { StampType } from "@/features/memorization/types/index.ts";

const GRAIN_OPTIONS: { value: SelectionGrain; labelKey: string }[] = [
  { value: "word", labelKey: "memorization.selectionGrainWord" },
  { value: "ayah", labelKey: "memorization.selectionGrainAyah" },
  { value: "range", labelKey: "memorization.selectionGrainRange" },
];

interface AssessmentToolbarProps {
  activeType: StampType;
  onTypeChange: (type: StampType) => void;
  selectionGrain: SelectionGrain;
  onSelectionGrainChange: (grain: SelectionGrain) => void;
  onUndo: () => void;
  onSave: () => void;
  tajweedCount: number;
  hifzCount: number;
  isSaving?: boolean;
  canUndo?: boolean;
  nearCap?: boolean;
  previewLabel?: string | null;
}

export function AssessmentToolbar({
  activeType,
  onTypeChange,
  selectionGrain,
  onSelectionGrainChange,
  onUndo,
  onSave,
  tajweedCount,
  hifzCount,
  isSaving,
  canUndo = true,
  nearCap = false,
  previewLabel = null,
}: AssessmentToolbarProps) {
  const { t } = useTranslation("app");

  return (
    <div className="flex flex-col gap-2 rounded-lg border bg-muted/30 p-2">
      <div className="flex flex-wrap items-center gap-2">
        <Button
          type="button"
          size="sm"
          variant={activeType === "TAJWEED" ? "default" : "outline"}
          onClick={() => onTypeChange("TAJWEED")}
        >
          {t("memorization.stampTajweed")}
        </Button>
        <Button
          type="button"
          size="sm"
          variant={activeType === "HIFZ" ? "default" : "outline"}
          onClick={() => onTypeChange("HIFZ")}
        >
          {t("memorization.stampHifz")}
        </Button>
        {GRAIN_OPTIONS.map(({ value, labelKey }) => (
          <Button
            key={value}
            type="button"
            size="sm"
            variant={selectionGrain === value ? "default" : "outline"}
            onClick={() => onSelectionGrainChange(value)}
          >
            {t(labelKey)}
          </Button>
        ))}
        <Button
          type="button"
          size="sm"
          variant="outline"
          onClick={onUndo}
          disabled={!canUndo}
        >
          {t("memorization.undo")}
        </Button>
        <Button type="button" size="sm" onClick={onSave} disabled={isSaving}>
          {isSaving ? t("memorization.saving") : t("actions.save")}
        </Button>
        <span className="ms-auto text-sm text-muted-foreground tabular-nums">
          {t("memorization.stampCounts", { tajweed: tajweedCount, hifz: hifzCount })}
        </span>
      </div>
      <p className="text-sm text-muted-foreground">
        {previewLabel ?? t("memorization.selectionPreviewEmpty")}
      </p>
      {nearCap ? (
        <p className="text-sm text-amber-700 dark:text-amber-400">
          {t("memorization.stampCapWarning")}
        </p>
      ) : null}
    </div>
  );
}

export function ReadonlyStampSummary({
  stampCount,
  tajweedCount,
  hifzCount,
}: {
  stampCount: number;
  tajweedCount: number;
  hifzCount: number;
}) {
  const { t } = useTranslation("app");

  if (stampCount === 0) {
    return (
      <p className="text-sm text-muted-foreground">{t("memorization.noStamps")}</p>
    );
  }

  return (
    <p className="text-sm text-muted-foreground tabular-nums">
      {t("memorization.stampCounts", { tajweed: tajweedCount, hifz: hifzCount })}
    </p>
  );
}
