import { useMemo, useState, type CSSProperties } from "react";
import { useTranslation } from "react-i18next";
import { toast } from "sonner";

import { EmptyState } from "@/components/shared/empty-state.tsx";
import { Skeleton } from "@/components/ui/skeleton.tsx";
import { useMosque, useUpdateMosque } from "@/features/mosques/hooks/use-mosques.ts";
import { useMemorizationCoverage } from "@/features/memorization/hooks/use-mushaf-memorization.ts";
import { getJuzForPage } from "@/features/mushaf/data/juz-page-starts.ts";
import { getAllHalves } from "@/features/mushaf/lib/mushaf-map.ts";
import { toMutationError } from "@/lib/errors/map-api-error.ts";

import { JourneyBoard } from "./journey-board.tsx";
import { JourneyFigureSprite } from "./journey-figure.tsx";
import { JourneyPassportDialog } from "./journey-passport-dialog.tsx";
import { JourneyPeerFilterBar } from "./journey-peer-filter-bar.tsx";
import { JourneyPeerList } from "./journey-peer-list.tsx";
import { JourneyStreet } from "./journey-street.tsx";
import { JourneyStudentDialog } from "./journey-student-dialog.tsx";
import { JourneyStylePanel } from "./journey-style-panel.tsx";
import { JourneyWorldBackdrop } from "./journey-world-backdrop.tsx";
import type { PeerJourneyMarker } from "../api/journey-peers-api.ts";
import { useJourneyPeers } from "../hooks/use-journey-peers.ts";
import {
  JOURNEY_MAP_PACKS,
  mergeJourneyMapPackIntoSettings,
  parseJourneyMapPackFromMosqueSettings,
  type JourneyMapPackId,
} from "../lib/journey-map-packs.ts";
import {
  filterPeers,
  peerCircleOptions,
  type PeerFilter,
} from "../lib/journey-peer-filter.ts";
import { buildPeerRows } from "../lib/journey-peer-rows.ts";
import { buildJourneyModel } from "../lib/journey-view-model.ts";

type JourneyView =
  | { kind: "board" }
  | { kind: "street"; juz: number }
  | { kind: "passport"; juz: number };

const MUSHAF_HALVES = getAllHalves();
const NO_MARKERS: readonly PeerJourneyMarker[] = [];

interface JourneyMapShellProps {
  mosqueId: string | null;
  studentId: string;
  circleId: string;
  canPickPack: boolean;
}

export function JourneyMapShell({
  mosqueId,
  studentId,
  circleId,
  canPickPack,
}: JourneyMapShellProps) {
  const { t, i18n } = useTranslation("app");
  const [view, setView] = useState<JourneyView>({ kind: "board" });
  // Kept after the passport closes so the dialog still has a page during its exit and can restore focus.
  const [passportPageNumber, setPassportPageNumber] = useState(1);
  // Lets the board focus the juz the student left, so focus is not lost when the street closes.
  const [lastJuz, setLastJuz] = useState<number | null>(null);
  // Tagged with the student/circle it was chosen for, so a new student or circle falls back to the default.
  const scopeKey = `${studentId}:${circleId}`;
  const [filterChoice, setFilterChoice] = useState<{
    scopeKey: string;
    filter: PeerFilter;
  } | null>(null);
  // Kept after the dialog closes so it can finish its exit and restore focus.
  const [detailStudentId, setDetailStudentId] = useState<string | null>(null);
  const [detailOpen, setDetailOpen] = useState(false);

  const { data: coverage, isLoading: coverageLoading } =
    useMemorizationCoverage(studentId, circleId, "page");
  const { data: peersData } = useJourneyPeers(studentId);
  const { data: mosque } = useMosque(mosqueId ?? "", {
    enabled: Boolean(mosqueId),
  });
  const updateMosque = useUpdateMosque();

  const packId = parseJourneyMapPackFromMosqueSettings(mosque?.settings);
  const pack = JOURNEY_MAP_PACKS[packId];
  const packStyle = pack.cssVars as CSSProperties;

  const markers = peersData?.markers ?? NO_MARKERS;
  const circleOptions = useMemo(() => peerCircleOptions(markers), [markers]);
  const defaultFilter = useMemo<PeerFilter>(
    () =>
      circleOptions.some((circle) => circle.id === circleId)
        ? { kind: "circle", circleId }
        : { kind: "mosque" },
    [circleOptions, circleId],
  );
  const peerFilter =
    filterChoice?.scopeKey === scopeKey ? filterChoice.filter : defaultFilter;
  const visibleMarkers = useMemo(
    () => filterPeers(markers, peerFilter),
    [markers, peerFilter],
  );
  const peerRows = useMemo(() => buildPeerRows(visibleMarkers), [visibleMarkers]);

  const model = useMemo(
    () =>
      buildJourneyModel({
        studentId,
        pageEntries: coverage?.entries ?? [],
        halves: MUSHAF_HALVES,
        peers: visibleMarkers,
      }),
    [studentId, coverage?.entries, visibleMarkers],
  );

  const selfJuz = model.selfPage >= 1 ? getJuzForPage(model.selfPage) : 1;
  const streetJuz = view.kind === "board" ? null : view.juz;
  // Pages are stored in mushaf order, so page n sits at index n - 1.
  const passportPage = model.pages[passportPageNumber - 1] ?? null;
  const isRtl = i18n.language?.startsWith("ar");

  async function handlePackChange(next: JourneyMapPackId) {
    if (!mosqueId || !mosque) return;
    try {
      // MosqueUpdateRequest @NotBlank on name/city/addressState — echo them; settings-only body 400s.
      await updateMosque.mutateAsync({
        id: mosqueId,
        body: {
          name: mosque.name,
          city: mosque.city ?? "",
          addressState: mosque.addressState ?? "",
          settings: mergeJourneyMapPackIntoSettings(mosque.settings, next),
        },
      });
      toast.success(t("journey.packSaved"));
    } catch (error) {
      toast.error(toMutationError(error, t).message);
    }
  }

  if (coverageLoading && !coverage) {
    return <Skeleton className="h-56 w-full rounded-xl" />;
  }

  return (
    <div className="flex flex-col gap-4">
      {canPickPack && mosqueId ? (
        <JourneyStylePanel
          value={packId}
          onChange={(id) => void handlePackChange(id)}
          disabled={updateMosque.isPending}
        />
      ) : null}

      {markers.length > 0 ? (
        <JourneyPeerFilterBar
          value={peerFilter}
          options={circleOptions}
          myCircleId={circleId}
          onChange={(filter) => setFilterChoice({ scopeKey, filter })}
        />
      ) : null}

      <div
        className="relative overflow-hidden rounded-2xl border border-border/40 bg-[var(--journey-bg)] text-[var(--journey-ink)] shadow-sm"
        style={packStyle}
        dir={isRtl ? "rtl" : "ltr"}
      >
        <JourneyWorldBackdrop kind={pack.backdrop} />
        <JourneyFigureSprite />
        <div className="relative p-2 sm:p-4">
          {streetJuz === null ? (
            <JourneyBoard
              model={model}
              selfJuz={selfJuz}
              focusJuz={lastJuz}
              world={pack.backdrop}
              onOpenJuz={(juz) => {
                setLastJuz(juz);
                setView({ kind: "street", juz });
              }}
            />
          ) : (
            <JourneyStreet
              juz={streetJuz}
              model={model}
              onOpenPage={(page) => {
                setPassportPageNumber(page);
                setView({ kind: "passport", juz: streetJuz });
              }}
              onBack={() => setView({ kind: "board" })}
            />
          )}
          <JourneyPeerList
            peers={peerRows}
            onSelect={(selectedId) => {
              setDetailStudentId(selectedId);
              setDetailOpen(true);
            }}
          />
        </div>
      </div>

      {!coverage?.entries?.length ? (
        <EmptyState
          title={t("journey.emptyTitle")}
          description={t("journey.emptyDescription")}
        />
      ) : null}

      <JourneyPassportDialog
        studentId={studentId}
        circleId={circleId}
        page={passportPage}
        cssVars={pack.cssVars}
        open={view.kind === "passport"}
        onOpenChange={(open) => {
          if (!open && view.kind === "passport") {
            setView({ kind: "street", juz: view.juz });
          }
        }}
      />

      <JourneyStudentDialog
        studentId={detailStudentId}
        viewerStudentId={studentId}
        cssVars={pack.cssVars}
        open={detailOpen}
        onOpenChange={setDetailOpen}
      />
    </div>
  );
}
