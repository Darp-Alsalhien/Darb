import type { TFunction } from "i18next";

import { TOTAL_MUSHAF_PAGES, getJuzForPage } from "../../mushaf/data/juz-page-starts.ts";
import type { PeerJourneyMarker } from "../api/journey-peers-api.ts";
import { figureKeyForStudent } from "./journey-figures.ts";
import type { JourneyPeerFigure } from "./journey-view-model.ts";

export interface JourneyPeerRow extends JourneyPeerFigure {
  isSelf: boolean;
}

function landmarkPageOf(landmarkKey: string): number {
  const page = Number(landmarkKey);
  return Number.isInteger(page) && page >= 1 && page <= TOTAL_MUSHAF_PAGES ? page : 0;
}

/** Includes the viewer (the board model leaves them out); furthest page first, then name. */
export function buildPeerRows(markers: readonly PeerJourneyMarker[]): JourneyPeerRow[] {
  return markers
    .map(
      (marker): JourneyPeerRow => ({
        studentId: marker.studentId,
        displayName: marker.displayName,
        figure: figureKeyForStudent(marker.studentId),
        circles: marker.circles,
        landmarkPage: landmarkPageOf(marker.landmarkKey),
        isSelf: marker.isSelf,
      }),
    )
    .sort(
      (a, b) =>
        b.landmarkPage - a.landmarkPage || a.displayName.localeCompare(b.displayName),
    );
}

/** `page` 0 means nothing assessed yet. */
export function journeyLevelLabel(page: number, t: TFunction): string {
  if (page < 1) {
    return t("journey.notStarted");
  }
  return t("journey.levelLabel", { juz: getJuzForPage(page), page });
}
