import { useMemo } from "react";
import { useTranslation } from "react-i18next";

import { Badge } from "@/components/ui/badge.tsx";
import { Button } from "@/components/ui/button.tsx";
import {
  Dialog,
  DialogClose,
  DialogContent,
  DialogDescription,
  DialogFooter,
  DialogHeader,
  DialogTitle,
} from "@/components/ui/dialog.tsx";
import { Skeleton } from "@/components/ui/skeleton.tsx";
import { useMemorizationCoverage } from "@/features/memorization/hooks/use-mushaf-memorization.ts";
import { getSurahNameAr } from "@/features/mushaf/data/surah-names.ts";

import { JourneyFigure } from "./journey-figure.tsx";
import { JourneyStamp } from "./journey-stamp.tsx";
import type { PageCardModel } from "../lib/journey-view-model.ts";

interface JourneyPassportDialogProps {
  studentId: string;
  circleId: string;
  page: PageCardModel | null;
  // The dialog is portalled to <body>, so it cannot inherit the pack variables from the shell.
  cssVars: Record<string, string>;
  open: boolean;
  onOpenChange: (open: boolean) => void;
}

export function JourneyPassportDialog({
  studentId,
  circleId,
  page,
  cssVars,
  open,
  onOpenChange,
}: JourneyPassportDialogProps) {
  const { t } = useTranslation("app");

  if (!page) return null;

  const surahNames = page.surahNumbers
    .map((surah) => getSurahNameAr(surah))
    .join(" · ");

  return (
    <Dialog open={open} onOpenChange={onOpenChange}>
      <DialogContent
        showCloseButton={false}
        className="bg-[var(--journey-card)] text-[var(--journey-card-ink)] motion-reduce:animate-none!"
        style={cssVars}
      >
        <DialogHeader>
          <DialogTitle>{t("journey.passportTitle")}</DialogTitle>
          <DialogDescription>
            {t("journey.pageLabel", { page: page.page })}
          </DialogDescription>
        </DialogHeader>

        <div className="flex flex-wrap items-center gap-2">
          <JourneyStamp state={page.stamp} size={20} />
          <span className="text-sm font-medium">
            {t(`journey.pageState.${page.stamp}`)}
          </span>
          {page.isNextStop ? (
            <Badge variant="secondary">{t("journey.nextStop")}</Badge>
          ) : null}
          {page.hasSelf ? (
            <Badge variant="outline">{t("journey.youAreHere")}</Badge>
          ) : null}
        </div>

        <section className="flex flex-col gap-1">
          <h3 className="text-sm">{t("journey.passportSurahs")}</h3>
          <p lang="ar" dir="rtl" className="text-base font-medium">
            {surahNames}
          </p>
        </section>

        {open ? (
          <JourneyPassportHalves
            studentId={studentId}
            circleId={circleId}
            page={page}
          />
        ) : null}

        {page.peers.length > 0 ? (
          <section className="flex flex-col gap-2">
            <h3 className="text-sm font-medium">
              {t("journey.classmatesOnPage")}
            </h3>
            <ul className="flex flex-col gap-1">
              {page.peers.map((peer) => (
                <li
                  key={peer.studentId}
                  className="flex items-center gap-2 text-sm"
                >
                  <JourneyFigure
                    figure={peer.figure}
                    size={20}
                    className="text-[var(--journey-peer)]"
                  />
                  <span>{peer.displayName}</span>
                </li>
              ))}
            </ul>
          </section>
        ) : null}

        <DialogFooter>
          <DialogClose render={<Button variant="outline" />}>
            {t("journey.close")}
          </DialogClose>
        </DialogFooter>
      </DialogContent>
    </Dialog>
  );
}

// Mounted only while a passport is open so the half-grain request runs on demand.
function JourneyPassportHalves({
  studentId,
  circleId,
  page,
}: {
  studentId: string;
  circleId: string;
  page: PageCardModel;
}) {
  const { t } = useTranslation("app");
  const { data, isLoading, isError } = useMemorizationCoverage(
    studentId,
    circleId,
    "half",
  );

  const recordedHalfKeys = useMemo(
    () =>
      new Set(
        (data?.entries ?? [])
          .filter((entry) => entry.assessed)
          .map((entry) => entry.key),
      ),
    [data?.entries],
  );

  const halfSlots = [
    { key: `${page.page}-A`, label: t("journey.halfA") },
    { key: `${page.page}-B`, label: t("journey.halfB") },
  ];

  return (
    <section className="flex flex-col gap-2">
      <p className="text-sm">
        {t("journey.halvesRecorded", {
          done: page.assessedHalves,
          total: page.totalHalves,
        })}
      </p>
      {isLoading ? (
        <Skeleton className="h-16 w-full rounded-lg" />
      ) : (
        <div className="grid grid-cols-2 gap-2">
          {halfSlots.map((slot) => {
            const recorded = recordedHalfKeys.has(slot.key);
            return (
              <div
                key={slot.key}
                className="flex items-center gap-3 rounded-lg border border-current/20 p-3"
              >
                {isError ? null : (
                  <JourneyStamp state={recorded ? "sprout" : "fog"} size={24} />
                )}
                <div className="flex flex-col">
                  <span className="text-sm font-medium">{slot.label}</span>
                  <span className="text-xs">
                    {isError
                      ? "—"
                      : t(
                          recorded ? "journey.halfRecorded" : "journey.halfPending",
                        )}
                  </span>
                </div>
              </div>
            );
          })}
        </div>
      )}
    </section>
  );
}
