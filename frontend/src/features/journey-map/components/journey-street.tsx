import { useId } from "react";
import { useTranslation } from "react-i18next";
import { cn } from "../../../lib/utils.ts";
import { getSurahNameAr } from "../../mushaf/data/surah-names.ts";
import { surahStartsInJuz, type SurahStart } from "../lib/surah-starts.ts";
import type { JourneyModel, PageCardModel, PageStampState } from "../lib/journey-view-model.ts";
import { JourneyPeerMarks } from "./journey-board.tsx";
import { JourneyStamp } from "./journey-stamp.tsx";
import { JourneySurahBanner } from "./journey-surah-banner.tsx";

const PAGE_STATE_CLASS_NAME: Record<PageStampState, string> = {
  stamped: "border-2 bg-[var(--journey-card)]",
  sprout: "border-2 bg-[var(--journey-fill)]",
  fog: "border-2 border-dashed bg-[color-mix(in_srgb,var(--journey-card)_55%,transparent)]",
};

const PAGE_STATE_BORDER_COLOR: Record<PageStampState, string> = {
  stamped: "var(--journey-stamp)",
  sprout: "var(--journey-sprout)",
  fog: "color-mix(in srgb, var(--journey-ink) 40%, transparent)",
};

interface JourneyStreetProps {
  juz: number;
  model: JourneyModel;
  onOpenPage: (page: number) => void;
  onBack: () => void;
}

export function JourneyStreet({ juz, model, onOpenPage, onBack }: JourneyStreetProps) {
  const { t } = useTranslation("app");
  const headingId = useId();
  const peersIdPrefix = useId();
  const juzPages = model.pages.filter((page) => page.juz === juz);
  const surahStarts = surahStartsInJuz(juz);
  const startsByPage = new Map<number, SurahStart[]>();
  for (const start of surahStarts) {
    startsByPage.set(start.page, [...(startsByPage.get(start.page) ?? []), start]);
  }

  return (
    <section aria-labelledby={headingId} className="flex flex-col gap-4 text-[var(--journey-ink)]">
      <div className="flex flex-wrap items-center justify-between gap-3">
        <nav aria-label={t("journey.breadcrumbAria")}>
          <button
            type="button"
            onClick={onBack}
            className="min-h-11 rounded-full border-2 border-[color-mix(in_srgb,var(--journey-ink)_40%,transparent)] px-4 text-sm font-semibold motion-safe:transition focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-[color-mix(in_srgb,var(--journey-self)_100%,transparent)]"
          >
            {t("journey.backToBoard")}
          </button>
        </nav>
        <h2 id={headingId} className="text-lg font-bold">
          {t("journey.juzLabel", { juz })}
        </h2>
      </div>
      <p className="text-sm">{t("journey.streetHint")}</p>
      {surahStarts.length > 0 && (
        // Decorative: each banner on its page tile already announces the surah start.
        <ul aria-hidden="true" className="flex flex-wrap gap-1.5 text-xs font-semibold">
          {surahStarts.map(({ surah }) => (
            <li
              key={surah}
              className="rounded-full border border-[color-mix(in_srgb,var(--journey-ink)_40%,transparent)] px-2.5 py-1"
            >
              {surah}. {getSurahNameAr(surah)}
            </li>
          ))}
        </ul>
      )}
      <div className="grid grid-cols-4 gap-2 sm:grid-cols-6 sm:gap-3">
        {juzPages.map((page) => (
          <JourneyPageCard
            key={page.page}
            page={page}
            surahStarts={startsByPage.get(page.page) ?? []}
            peersId={`${peersIdPrefix}-peers-${page.page}`}
            onOpen={() => onOpenPage(page.page)}
          />
        ))}
      </div>
    </section>
  );
}

function JourneyPageCard({
  page,
  surahStarts,
  peersId,
  onOpen,
}: {
  page: PageCardModel;
  surahStarts: readonly SurahStart[];
  peersId: string;
  onOpen: () => void;
}) {
  const { t } = useTranslation("app");
  const firstSurah = page.surahNumbers[0];
  const surahName = firstSurah === undefined ? "" : getSurahNameAr(firstSurah);
  const accessibleName = [
    t("journey.pageLabel", { page: page.page }),
    t(`journey.pageState.${page.stamp}`),
    ...surahStarts.map(({ surah }) => t("journey.surahStartsHere", { name: getSurahNameAr(surah) })),
    page.isNextStop && t("journey.nextStop"),
    page.hasSelf && t("journey.youAreHere"),
  ]
    .filter(Boolean)
    .join(", ");

  return (
    <button
      type="button"
      aria-label={accessibleName}
      aria-describedby={page.peers.length > 0 ? peersId : undefined}
      onClick={onOpen}
      className={cn(
        "relative flex min-h-14 min-w-14 flex-col items-center justify-center gap-0.5 rounded-xl px-1 py-1 text-base leading-none font-bold text-[var(--journey-card-ink)] shadow-sm motion-safe:transition motion-safe:duration-200 motion-safe:hover:-translate-y-0.5 focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-[color-mix(in_srgb,var(--journey-self)_100%,transparent)]",
        PAGE_STATE_CLASS_NAME[page.stamp],
        page.hasSelf && "ring-4 ring-[color-mix(in_srgb,var(--journey-self)_100%,transparent)]",
        page.hasSelf && "motion-safe:animate-[journey-self-arrive_400ms_ease-out_both]",
      )}
      style={{ borderColor: PAGE_STATE_BORDER_COLOR[page.stamp] }}
    >
      {page.page}
      {surahStarts.map(({ surah }) => (
        <JourneySurahBanner key={surah} surah={surah} name={getSurahNameAr(surah)} />
      ))}
      {surahName && surahStarts.length === 0 && (
        <span className="hidden text-xs leading-none font-normal sm:block">{surahName}</span>
      )}
      <JourneyStamp state={page.stamp} size={14} />
      {page.isNextStop && (
        <span
          aria-hidden="true"
          className="absolute top-1.5 left-1.5 size-2 rounded-full bg-[var(--journey-gate)]"
        />
      )}
      <JourneyPeerMarks
        peers={page.peers}
        figureSize={12}
        figureClassName="sm:size-3.5"
        namesId={peersId}
      />
    </button>
  );
}
