import { ChevronDownIcon } from "lucide-react";
import { useTranslation } from "react-i18next";

const RULES = [
  "attendance",
  "recitation",
  "best",
  "self",
  "goal",
  "level",
  "streak",
  "week",
  "challenge",
] as const;

export function PointsRules() {
  const { t } = useTranslation("journey");

  return (
    <details className="group rounded-xl border border-border bg-card">
      <summary className="flex min-h-12 cursor-pointer list-none items-center justify-between gap-3 rounded-xl px-4 py-3 font-semibold focus-visible:ring-2 focus-visible:ring-ring focus-visible:outline-hidden sm:px-6 [&::-webkit-details-marker]:hidden">
        {t("rules.title")}
        <ChevronDownIcon
          aria-hidden="true"
          className="size-5 shrink-0 transition-transform group-open:rotate-180 motion-reduce:transition-none"
        />
      </summary>
      <ul className="flex list-disc flex-col gap-2 pe-4 pb-4 ps-9 text-sm sm:pe-6 sm:ps-11">
        {RULES.map((rule) => (
          <li key={rule}>{t(`rules.${rule}`)}</li>
        ))}
      </ul>
    </details>
  );
}
