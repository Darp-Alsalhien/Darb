import { useMutation, useQueryClient } from "@tanstack/react-query";
import { useRef, useState } from "react";
import { useTranslation } from "react-i18next";

import { Alert, AlertDescription, AlertTitle } from "@/components/ui/alert.tsx";
import { Button } from "@/components/ui/button.tsx";
import {
  Dialog,
  DialogContent,
  DialogDescription,
  DialogHeader,
  DialogTitle,
} from "@/components/ui/dialog.tsx";
import { journeyKeys, type Encouragement, type EncouragementCode } from "@/features/journey";
import { ApiError } from "@/lib/api-client.ts";
import { mutateData } from "@/lib/api/pagination.ts";

import { Motif } from "./motifs.tsx";

const CODES: EncouragementCode[] = ["MASHALLAH", "PROUD", "KEEP_GOING", "WELL_DONE", "DUA"];

type EncourageDialogProps = {
  studentId: string;
  childName: string;
  open: boolean;
  onOpenChange: (open: boolean) => void;
};

export function EncourageDialog({ open, onOpenChange, ...child }: EncourageDialogProps) {
  return (
    <Dialog open={open} onOpenChange={onOpenChange}>
      <DialogContent className="sm:max-w-lg">
        {/* Unmounted with the popup, so every opening starts fresh. */}
        <EncourageForm {...child} onDone={() => onOpenChange(false)} />
      </DialogContent>
    </Dialog>
  );
}

function EncourageForm({
  studentId,
  childName,
  onDone,
}: {
  studentId: string;
  childName: string;
  onDone: () => void;
}) {
  const { t } = useTranslation("family");
  const queryClient = useQueryClient();
  const [sent, setSent] = useState<EncouragementCode | null>(null);
  // State updates too late to stop a double press; the ref does not.
  const busy = useRef(false);
  const send = useMutation({
    mutationFn: (code: EncouragementCode) =>
      mutateData<Encouragement>("/api/v1/encouragements", {
        method: "POST",
        body: JSON.stringify({ studentId, code }),
      }),
    onSuccess: (_data, code) => {
      setSent(code);
      void queryClient.invalidateQueries({
        queryKey: journeyKeys.encouragements(studentId),
      });
    },
    onSettled: () => {
      busy.current = false;
    },
  });
  const limited = send.error instanceof ApiError && send.error.status === 400;

  if (sent) {
    return (
      <div role="status" className="flex flex-col items-center gap-3 py-2 text-center">
        <Motif code={sent} className="size-16 text-primary" />
        <DialogTitle className="pe-0">{t("encourage.sentTitle", { name: childName })}</DialogTitle>
        <DialogDescription>
          {t("encourage.sentDescription", { message: t(`encourage.cards.${sent}`) })}
        </DialogDescription>
        <Button autoFocus onClick={onDone}>
          {t("encourage.done")}
        </Button>
      </div>
    );
  }

  return (
    <>
      <DialogHeader>
        <DialogTitle>{t("encourage.title", { name: childName })}</DialogTitle>
        <DialogDescription>{t("encourage.description")}</DialogDescription>
      </DialogHeader>
      {send.isError ? (
        <Alert variant={limited ? "default" : "destructive"}>
          <AlertTitle>
            {limited ? t("encourage.limitTitle") : t("encourage.errorTitle")}
          </AlertTitle>
          <AlertDescription>
            {limited ? t("encourage.limitDescription") : t("encourage.errorDescription")}
          </AlertDescription>
        </Alert>
      ) : null}
      <ul className="grid grid-cols-2 gap-3">
        {CODES.map((code) => (
          <li key={code} className="last:col-span-2">
            <button
              type="button"
              // aria-disabled keeps focus on the pressed card while it sends.
              aria-disabled={send.isPending || limited}
              onClick={() => {
                if (busy.current || limited) return;
                busy.current = true;
                send.mutate(code);
              }}
              className="flex h-full min-h-28 w-full flex-col items-center justify-center gap-2 rounded-xl border border-border bg-card p-3 text-center text-sm leading-snug font-semibold text-foreground transition-colors hover:border-accent hover:bg-accent/10 focus-visible:ring-2 focus-visible:ring-ring focus-visible:outline-hidden aria-disabled:cursor-not-allowed aria-disabled:opacity-60"
            >
              <Motif code={code} className="text-primary" />
              {t(`encourage.cards.${code}`)}
            </button>
          </li>
        ))}
      </ul>
    </>
  );
}
