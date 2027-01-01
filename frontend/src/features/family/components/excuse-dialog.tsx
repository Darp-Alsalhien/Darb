import { useState, type FormEvent } from "react";
import { useTranslation } from "react-i18next";
import { toast } from "sonner";

import { Button } from "@/components/ui/button.tsx";
import {
  Dialog,
  DialogContent,
  DialogDescription,
  DialogFooter,
  DialogHeader,
  DialogTitle,
} from "@/components/ui/dialog.tsx";
import { useSubmitExcuse } from "@/features/attendance/hooks/use-attendance.ts";
import type { AttendanceResponse } from "@/features/attendance/types/index.ts";

import { formatDay } from "../lib/dates.ts";

const REASONS = ["SICK", "FAMILY", "TRAVEL", "PERSONAL", "OTHER"] as const;

type ExcuseDialogProps = {
  record: AttendanceResponse | null;
  childName: string;
  onClose: () => void;
};

export function ExcuseDialog({ record, childName, onClose }: ExcuseDialogProps) {
  const { t, i18n } = useTranslation(["family", "app"]);
  const [reason, setReason] = useState<string>(REASONS[0]);
  const submit = useSubmitExcuse({
    onSuccess: () => {
      toast.success(t("excuse.success"));
      onClose();
    },
    onError: () => toast.error(t("excuse.error")),
  });

  function handleSubmit(event: FormEvent) {
    event.preventDefault();
    if (!record || submit.isPending) return;
    submit.mutate({ id: record.id, body: { absenceReason: reason } });
  }

  return (
    <Dialog open={record !== null} onOpenChange={(open) => !open && onClose()}>
      <DialogContent>
        <DialogHeader>
          <DialogTitle>{t("excuse.title")}</DialogTitle>
          <DialogDescription>
            {record
              ? t("excuse.description", {
                  name: childName,
                  date: formatDay(record.sessionDate, i18n.language),
                  circle: record.circleName,
                })
              : null}
          </DialogDescription>
          <p className="text-sm text-muted-foreground">{t("excuse.streakNote")}</p>
        </DialogHeader>
        <form className="flex flex-col gap-4" onSubmit={handleSubmit}>
          <label className="flex flex-col gap-2 text-sm font-medium">
            {t("excuse.reason")}
            <select
              value={reason}
              onChange={(event) => setReason(event.target.value)}
              className="h-10 w-full rounded-lg border border-input bg-background px-3 text-sm focus-visible:ring-2 focus-visible:ring-ring focus-visible:outline-hidden"
            >
              {REASONS.map((value) => (
                <option key={value} value={value}>
                  {t(`app:attendance.absenceReasons.${value}`)}
                </option>
              ))}
            </select>
          </label>
          <DialogFooter>
            <Button type="button" variant="outline" onClick={onClose}>
              {t("excuse.cancel")}
            </Button>
            <Button type="submit" disabled={submit.isPending}>
              {submit.isPending ? t("excuse.sending") : t("excuse.send")}
            </Button>
          </DialogFooter>
        </form>
      </DialogContent>
    </Dialog>
  );
}
