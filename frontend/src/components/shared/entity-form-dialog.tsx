import { useTranslation } from "react-i18next";
import { useRef, type ReactNode } from "react";

import { Button } from "@/components/ui/button";
import {
  Dialog,
  DialogContent,
  DialogDescription,
  DialogFooter,
  DialogHeader,
  DialogTitle,
} from "@/components/ui/dialog";
import { Spinner } from "@/components/ui/spinner";

/** Validation is async and errors render a moment later, so look for a short while. */
function focusFirstInvalid(root: HTMLElement | null, attempts = 20) {
  window.setTimeout(() => {
    const invalid = root?.querySelector<HTMLElement>('[aria-invalid="true"]');
    if (invalid) invalid.focus();
    else if (attempts > 1) focusFirstInvalid(root, attempts - 1);
  }, 50);
}

type EntityFormDialogProps = {
  open: boolean;
  onOpenChange: (open: boolean) => void;
  title: string;
  description?: string;
  children: ReactNode;
  submitLabel: string;
  onSubmit: () => void;
  isPending?: boolean;
};

export function EntityFormDialog({
  open,
  onOpenChange,
  title,
  description,
  children,
  submitLabel,
  onSubmit,
  isPending,
}: EntityFormDialogProps) {
  const { t } = useTranslation("staff");
  const contentRef = useRef<HTMLDivElement>(null);

  return (
    <Dialog open={open} onOpenChange={onOpenChange}>
      <DialogContent ref={contentRef} className="sm:max-w-lg">
        <DialogHeader>
          <DialogTitle>{title}</DialogTitle>
          {description ? <DialogDescription>{description}</DialogDescription> : null}
        </DialogHeader>
        {children}
        <DialogFooter>
          <Button
            type="button"
            variant="outline"
            onClick={() => onOpenChange(false)}
            disabled={isPending}
          >
            {t("ui.cancel")}
          </Button>
          <Button type="button" disabled={isPending} onClick={() => {
              onSubmit();
              focusFirstInvalid(contentRef.current);
            }}
          >
            {isPending ? <Spinner data-icon="inline-start" /> : null}
            {submitLabel}
          </Button>
        </DialogFooter>
      </DialogContent>
    </Dialog>
  );
}
