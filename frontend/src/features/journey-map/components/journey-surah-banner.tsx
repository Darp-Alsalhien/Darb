import { cn } from "../../../lib/utils.ts";

interface JourneySurahBannerProps {
  surah: number;
  name: string;
  className?: string;
}

/** Flag on a page tile at the exact page where a surah begins. Real text, inverse of the card colours for contrast. */
export function JourneySurahBanner({ surah, name, className }: JourneySurahBannerProps) {
  return (
    <span
      className={cn(
        "flex w-full min-w-0 items-center justify-center gap-0.5 rounded-md bg-[var(--journey-card-ink)] px-1 py-0.5 text-[11px] leading-tight font-semibold text-[var(--journey-card)]",
        className,
      )}
    >
      <span className="shrink-0 tabular-nums">{surah}.</span>
      <span className="min-w-0 truncate">{name}</span>
    </span>
  );
}
