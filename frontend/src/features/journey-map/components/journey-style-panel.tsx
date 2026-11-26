import { CheckIcon } from "lucide-react";
import type { CSSProperties, ReactNode } from "react";
import { useTranslation } from "react-i18next";

import { cn } from "@/lib/utils.ts";

import {
  JOURNEY_MAP_PACKS,
  JOURNEY_MAP_PACK_IDS,
  type JourneyBackdropKind,
  type JourneyMapPackId,
} from "../lib/journey-map-packs.ts";

interface JourneyStylePanelProps {
  value: JourneyMapPackId;
  onChange: (packId: JourneyMapPackId) => void;
  disabled?: boolean;
}

// Tiny scene per world, drawn only with the pack variables so it matches the real board.
const SWATCH_SCENES: Record<JourneyBackdropKind, ReactNode> = {
  walls: (
    <>
      <path d="M0 40H80V48H0Z" fill="var(--journey-fill)" />
      {[4, 22, 40, 58].map((x) => (
        <rect key={x} x={x} y="34" width="12" height="8" fill="var(--journey-fill)" />
      ))}
    </>
  ),
  leaves: (
    <>
      <ellipse cx="14" cy="36" rx="9" ry="4" fill="var(--journey-fill)" transform="rotate(-30 14 36)" />
      <ellipse cx="62" cy="14" rx="9" ry="4" fill="var(--journey-fill)" transform="rotate(30 62 14)" />
      <ellipse cx="44" cy="40" rx="9" ry="4" fill="var(--journey-fill)" transform="rotate(-30 44 40)" />
    </>
  ),
  stars: (
    <>
      {[
        [10, 10],
        [30, 36],
        [52, 12],
        [70, 30],
      ].map(([cx, cy]) => (
        <circle key={`${cx}-${cy}`} cx={cx} cy={cy} r="2" fill="var(--journey-stamp)" />
      ))}
    </>
  ),
  ridges: (
    <path
      d="M0 44L18 26L30 38L50 18L80 44Z"
      fill="var(--journey-fill)"
    />
  ),
};

const SWATCH_PATH = "M6 40C26 40 20 20 40 24S60 8 74 8";

export function JourneyStylePanel({ value, onChange, disabled }: JourneyStylePanelProps) {
  const { t } = useTranslation("app");

  return (
    <fieldset className="flex flex-col gap-3" disabled={disabled}>
      <legend className="text-sm font-medium">{t("journey.stylePanel.title")}</legend>
      <p className="text-sm text-muted-foreground">{t("journey.stylePanel.description")}</p>
      <div className="grid grid-cols-2 gap-3 sm:grid-cols-4">
        {JOURNEY_MAP_PACK_IDS.map((id) => {
          const pack = JOURNEY_MAP_PACKS[id];
          const selected = id === value;
          return (
            <label
              key={id}
              className={cn(
                "flex min-h-11 cursor-pointer flex-col gap-2 rounded-xl border p-2 has-focus-visible:ring-2 has-focus-visible:ring-ring has-disabled:cursor-not-allowed has-disabled:opacity-50",
                selected ? "border-transparent ring-2 ring-primary" : "border-border",
              )}
            >
              <input
                type="radio"
                name="journey-world"
                value={id}
                checked={selected}
                onChange={() => onChange(id)}
                className="sr-only"
              />
              <svg
                aria-hidden="true"
                viewBox="0 0 80 48"
                className="w-full rounded-lg"
                style={pack.cssVars as CSSProperties}
              >
                <rect width="80" height="48" fill="var(--journey-bg)" />
                {SWATCH_SCENES[pack.backdrop]}
                <path
                  d={SWATCH_PATH}
                  fill="none"
                  stroke="var(--journey-path)"
                  strokeWidth="3"
                  strokeLinecap="round"
                />
                <circle cx="74" cy="8" r="4" fill="var(--journey-self)" />
              </svg>
              <span className="flex flex-wrap items-center justify-between gap-x-2 text-sm">
                <span className="font-medium">{t(`journey.packs.${id}`)}</span>
                {selected ? (
                  <span className="flex items-center gap-1 text-xs">
                    <CheckIcon aria-hidden="true" className="size-4" />
                    {t("journey.stylePanel.current")}
                  </span>
                ) : null}
              </span>
            </label>
          );
        })}
      </div>
    </fieldset>
  );
}
