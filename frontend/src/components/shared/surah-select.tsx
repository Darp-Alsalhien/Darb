import { useTranslation } from "react-i18next";

import {
  Select,
  SelectContent,
  SelectItem,
  SelectTrigger,
  SelectValue,
} from "@/components/ui/select.tsx";
import { SURAHS, surahOptionLabel } from "@/lib/quran/surahs.ts";

const NONE = "none";

type SurahSelectProps = {
  id: string;
  value: number | undefined;
  onChange: (surah: number | undefined) => void;
  /** When set, the list offers a first choice that clears the surah. */
  emptyLabel?: string;
};

/** Picks a surah from the full list of 114, showing "78 · النبأ / An-Naba". */
export function SurahSelect({ id, value, onChange, emptyLabel }: SurahSelectProps) {
  const { t } = useTranslation("app");
  const selected = value === undefined ? (emptyLabel ? NONE : "") : String(value);

  return (
    <Select
      value={selected}
      onValueChange={(next) =>
        onChange(next && next !== NONE ? Number(next) : undefined)
      }
    >
      <SelectTrigger id={id} className="w-full">
        <SelectValue placeholder={t("onboarding.selectPlaceholder")} />
      </SelectTrigger>
      <SelectContent className="max-h-72">
        {emptyLabel ? <SelectItem value={NONE}>{emptyLabel}</SelectItem> : null}
        {SURAHS.map((surah) => (
          <SelectItem key={surah.number} value={String(surah.number)}>
            {surahOptionLabel(surah)}
          </SelectItem>
        ))}
      </SelectContent>
    </Select>
  );
}
