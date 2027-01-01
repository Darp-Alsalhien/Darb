import { useTranslation } from "react-i18next";

import { AuditReasonField } from "@/components/shared/audit-reason-field.tsx";
import { useAuditReason } from "@/lib/hooks/use-audit-reason.ts";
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

type ConfirmDeleteDialogProps = {
  open: boolean;
  onOpenChange: (open: boolean) => void;
  title?: string;
  description?: string;
  onConfirm: (auditReason?: string) => void;
  isPending?: boolean;
  /** The server logs this delete, so a super admin is asked why. */
  audited?: boolean;
};

export function ConfirmDeleteDialog({ open, onOpenChange, ...body }: ConfirmDeleteDialogProps) {
  return (
    <AlertDialog open={open} onOpenChange={onOpenChange}>
      <AlertDialogContent>
        {/* Mounted only while open, so the reason starts empty every time. */}
        <ConfirmDeleteBody {...body} />
      </AlertDialogContent>
    </AlertDialog>
  );
}

function ConfirmDeleteBody({
  title,
  description,
  onConfirm,
  isPending,
  audited,
}: Omit<ConfirmDeleteDialogProps, "open" | "onOpenChange">) {
  const { t } = useTranslation("app");
  const audit = useAuditReason();

  return (
    <>
      <AlertDialogHeader>
        <AlertDialogTitle>{title ?? t("confirmDelete.title")}</AlertDialogTitle>
        <AlertDialogDescription>
          {description ?? t("confirmDelete.description")}
        </AlertDialogDescription>
      </AlertDialogHeader>
      {audited ? <AuditReasonField audit={audit} /> : null}
      <AlertDialogFooter>
        <AlertDialogCancel disabled={isPending}>{t("cancel", { ns: "common" })}</AlertDialogCancel>
        <AlertDialogAction
          variant="destructive"
          disabled={isPending}
          onClick={(event) => {
            event.preventDefault();
            const { ok, reason } = audited ? audit.check() : { ok: true, reason: undefined };
            if (ok) onConfirm(reason);
            else document.getElementById(audit.inputId)?.focus();
          }}
        >
          {t("confirmDelete.confirm")}
        </AlertDialogAction>
      </AlertDialogFooter>
    </>
  );
}
