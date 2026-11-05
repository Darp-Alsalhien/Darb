import { useTranslation } from "react-i18next";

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
import { TOTAL_MUSHAF_PAGES } from "@/features/mushaf/data/juz-page-starts.ts";
import { toMutationError } from "@/lib/errors/map-api-error.ts";

import type { StudentJourneyProfile } from "../api/journey-peers-api.ts";
import { useJourneyProfile } from "../hooks/use-journey-profile.ts";
import { journeyLevelLabel } from "../lib/journey-peer-rows.ts";

interface JourneyStudentDialogProps {
  // Kept after the dialog closes so it can finish its exit animation and restore focus.
  studentId: string | null;
  viewerStudentId: string;
  // The dialog is portalled to <body>, so it cannot inherit the pack variables from the shell.
  cssVars: Record<string, string>;
  open: boolean;
  onOpenChange: (open: boolean) => void;
}

export function JourneyStudentDialog({
  studentId,
  viewerStudentId,
  cssVars,
  open,
  onOpenChange,
}: JourneyStudentDialogProps) {
  const { t } = useTranslation("app");
  const { data, isLoading, error } = useJourneyProfile(
    open ? studentId : null,
    viewerStudentId,
  );

  return (
    <Dialog open={open} onOpenChange={onOpenChange}>
      <DialogContent
        showCloseButton={false}
        className="max-h-[85dvh] overflow-y-auto bg-[var(--journey-card)] text-[var(--journey-card-ink)] motion-reduce:animate-none!"
        style={cssVars}
      >
        <DialogHeader>
          <DialogTitle>{data?.displayName ?? t("journey.studentDialog.title")}</DialogTitle>
          <DialogDescription>
            {data
              ? circlesText(data, t("journey.studentDialog.noCircles"))
              : t("journey.studentDialog.subtitle")}
          </DialogDescription>
        </DialogHeader>

        {isLoading ? (
          <div className="flex flex-col gap-2" aria-busy="true">
            <Skeleton className="h-5 w-2/3" />
            <Skeleton className="h-5 w-1/2" />
            <Skeleton className="h-16 w-full" />
          </div>
        ) : null}
        {error ? (
          <p role="alert" className="text-sm">
            {toMutationError(error, t).message}
          </p>
        ) : null}
        {data ? <JourneyStudentProfileBody profile={data} /> : null}

        <DialogFooter>
          <DialogClose render={<Button variant="outline" className="min-h-11" />}>
            {t("journey.close")}
          </DialogClose>
        </DialogFooter>
      </DialogContent>
    </Dialog>
  );
}

function circlesText(profile: StudentJourneyProfile, emptyText: string): string {
  return profile.circles.length > 0
    ? profile.circles.map((circle) => circle.name).join(", ")
    : emptyText;
}

function JourneyStudentProfileBody({ profile }: { profile: StudentJourneyProfile }) {
  const { t, i18n } = useTranslation("app");

  return (
    <div className="flex flex-col gap-4">
      <section className="flex flex-col gap-1 text-sm">
        <p className="font-medium">
          {t("journey.studentDialog.reached", {
            level: journeyLevelLabel(profile.furthestPage, t),
          })}
        </p>
        <p>
          {t("journey.studentDialog.pagesComplete", {
            done: profile.pagesComplete,
            total: TOTAL_MUSHAF_PAGES,
          })}
        </p>
        <p>
          {profile.lastSessionDate
            ? t("journey.studentDialog.lastSession", {
                date: formatDate(profile.lastSessionDate, i18n.language),
              })
            : t("journey.studentDialog.noSessions")}
        </p>
      </section>

      <section className="flex flex-col gap-2">
        <h3 className="text-sm font-medium">{t("journey.studentDialog.achievements")}</h3>
        {profile.achievements.length > 0 ? (
          <ul className="flex flex-col gap-2">
            {profile.achievements.map((achievement) => (
              <li key={achievement.id} className="flex flex-col text-sm">
                <span className="font-medium">{achievement.title}</span>
                <span className="text-xs">{achievement.description}</span>
                {achievement.awardedDate ? (
                  <span className="text-xs opacity-80">
                    {formatDate(achievement.awardedDate, i18n.language)}
                  </span>
                ) : null}
              </li>
            ))}
          </ul>
        ) : (
          <p className="text-sm">{t("journey.studentDialog.noAchievements")}</p>
        )}
      </section>

      <section className="flex flex-col gap-2">
        <h3 className="text-sm font-medium">{t("journey.studentDialog.recent")}</h3>
        {profile.recent.length > 0 ? (
          <ul className="flex flex-col gap-1">
            {profile.recent.map((attempt, index) => (
              <li
                key={`${attempt.sessionDate}-${attempt.page}-${attempt.half}-${index}`}
                className="flex flex-wrap justify-between gap-x-3 text-sm"
              >
                <span>{formatDate(attempt.sessionDate, i18n.language)}</span>
                <span>
                  {t("journey.pageLabel", { page: attempt.page })} ·{" "}
                  {t(attempt.half === "A" ? "journey.halfA" : "journey.halfB")}
                </span>
              </li>
            ))}
          </ul>
        ) : (
          <p className="text-sm">{t("journey.studentDialog.noRecent")}</p>
        )}
      </section>
    </div>
  );
}

// Session dates are calendar dates without a zone; formatting in UTC keeps the day from shifting.
function formatDate(isoDate: string, language: string): string {
  const date = new Date(isoDate);
  if (Number.isNaN(date.getTime())) return isoDate;
  return new Intl.DateTimeFormat(language, { dateStyle: "medium", timeZone: "UTC" }).format(
    date,
  );
}
