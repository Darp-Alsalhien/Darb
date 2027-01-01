import { useMutation, useQueryClient } from "@tanstack/react-query";
import { useState } from "react";
import { useTranslation } from "react-i18next";
import { toast } from "sonner";

import { ErrorState } from "@/components/shared/error-state.tsx";
import { SectionCard } from "@/components/shared/section-card.tsx";
import { StatCard } from "@/components/shared/stat-card.tsx";
import {
  AlertDialog,
  AlertDialogAction,
  AlertDialogCancel,
  AlertDialogContent,
  AlertDialogDescription,
  AlertDialogFooter,
  AlertDialogHeader,
  AlertDialogTitle,
} from "@/components/ui/alert-dialog";
import { Button } from "@/components/ui/button";
import { Skeleton } from "@/components/ui/skeleton";
import { Spinner } from "@/components/ui/spinner";
import { journeyKeys, useJourney } from "@/features/journey/index.ts";
import type { Journey } from "@/features/journey/index.ts";
import { mutateData } from "@/lib/api/pagination.ts";
import { toMutationError } from "@/lib/errors/map-api-error.ts";

import { studentKeys } from "../hooks/query-keys.ts";

export function StudentProgress({ studentId, canEdit }: { studentId: string; canEdit: boolean }) {
  const { t } = useTranslation(["staff", "app"]);
  const journey = useJourney(studentId);
  const data = journey.data;

  return (
    <SectionCard title={t("progress.title")}>
      {journey.isError ? (
        <ErrorState onRetry={() => void journey.refetch()} />
      ) : !data ? (
        <Skeleton className="h-40 w-full" />
      ) : (
        <div className="flex flex-col gap-4">
          <div className="grid grid-cols-2 gap-3 lg:grid-cols-4">
            <StatCard title={t("progress.juz")} value={t("progress.juzOf", { count: data.memorizedJuz })} />
            <StatCard
              title={t("progress.points")}
              value={data.totalPoints}
              description={t("progress.level", { level: data.level.number })}
            />
            <StatCard
              title={t("progress.streak")}
              value={data.currentStreak}
              description={t("progress.longest", { total: data.longestStreak })}
            />
            <StatCard
              title={t("progress.week")}
              value={t("progress.weekValue", {
                attended: data.week.sessionsAttended,
                scheduled: data.week.sessionsScheduled,
              })}
              description={t("progress.recitations", { total: data.week.recitations })}
            />
          </div>
          {canEdit ? <JuzControl key={data.memorizedJuz} studentId={studentId} current={data.memorizedJuz} /> : null}
        </div>
      )}
    </SectionCard>
  );
}

function JuzControl({ studentId, current }: { studentId: string; current: number }) {
  const { t } = useTranslation(["staff", "app"]);
  const queryClient = useQueryClient();
  const [value, setValue] = useState(current);
  const [confirming, setConfirming] = useState(false);
  const save = useMutation({
    mutationFn: (memorizedJuz: number) =>
      mutateData<Journey>(`/api/v1/journey/student/${studentId}/juz`, {
        method: "PUT",
        body: JSON.stringify({ memorizedJuz }),
      }),
    onSuccess: (journey) => {
      queryClient.setQueryData(journeyKeys.student(studentId), journey);
      void queryClient.invalidateQueries({ queryKey: studentKeys.all });
      toast.success(t("progress.juzSaved"));
    },
    onError: (error) => {
      toast.error(toMutationError(error, t).message);
    },
  });

  return (
    <div className="flex flex-col gap-2 border-t border-border pt-4">
      <label htmlFor="memorized-juz" className="font-medium">
        {t("progress.setJuz")}
      </label>
      <p className="text-sm text-muted-foreground">{t("progress.setJuzHint")}</p>
      <div className="flex flex-wrap items-center gap-2">
        {/* The native picker is the quickest way to choose 0–30 on a phone. */}
        <select
          id="memorized-juz"
          className="h-11 w-28 rounded-md border border-input bg-card px-3 text-base focus-visible:ring-2 focus-visible:ring-ring"
          value={value}
          onChange={(event) => setValue(Number(event.target.value))}
        >
          {Array.from({ length: 31 }, (_, juz) => (
            <option key={juz} value={juz}>
              {juz}
            </option>
          ))}
        </select>
        <Button
          className="min-h-11"
          disabled={save.isPending || value === current}
          onClick={() => (value < current ? setConfirming(true) : save.mutate(value))}
        >
          {save.isPending ? <Spinner data-icon="inline-start" /> : null}
          {t("progress.saveJuz")}
        </Button>
      </div>
      <AlertDialog open={confirming} onOpenChange={setConfirming}>
        <AlertDialogContent>
          <AlertDialogHeader>
            <AlertDialogTitle>{t("progress.lowerTitle")}</AlertDialogTitle>
            <AlertDialogDescription>
              {t("progress.lowerDescription", { from: current, to: value })}
            </AlertDialogDescription>
          </AlertDialogHeader>
          <AlertDialogFooter>
            <AlertDialogCancel>{t("app:actions.cancel")}</AlertDialogCancel>
            <AlertDialogAction
              onClick={() => {
                setConfirming(false);
                save.mutate(value);
              }}
            >
              {t("progress.lowerConfirm")}
            </AlertDialogAction>
          </AlertDialogFooter>
        </AlertDialogContent>
      </AlertDialog>
    </div>
  );
}
