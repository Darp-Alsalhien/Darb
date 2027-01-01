import { TriangleAlertIcon } from "lucide-react";
import { useTranslation } from "react-i18next";

import { Button } from "@/components/ui/button";
import {
  Empty,
  EmptyContent,
  EmptyDescription,
  EmptyHeader,
  EmptyMedia,
  EmptyTitle,
} from "@/components/ui/empty";
import { cn } from "@/lib/utils";

type ErrorStateProps = {
  title?: string;
  description?: string;
  onRetry?: () => void;
  className?: string;
};

export function ErrorState({
  title,
  description,
  onRetry,
  className,
}: ErrorStateProps) {
  const { t } = useTranslation("staff");

  return (
    <Empty
      role="alert"
      className={cn("border border-destructive/40 bg-card", className)}
    >
      <EmptyHeader>
        <EmptyMedia variant="icon" className="text-destructive" aria-hidden="true">
          <TriangleAlertIcon />
        </EmptyMedia>
        <EmptyTitle>{title ?? t("ui.errorTitle")}</EmptyTitle>
        <EmptyDescription>{description ?? t("ui.errorDescription")}</EmptyDescription>
      </EmptyHeader>
      {onRetry ? (
        <EmptyContent>
          <Button variant="outline" onClick={onRetry}>
            {t("ui.retry")}
          </Button>
        </EmptyContent>
      ) : null}
    </Empty>
  );
}
