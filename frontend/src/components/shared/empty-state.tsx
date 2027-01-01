import type { ReactNode } from "react";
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

type EmptyStateProps = {
  title?: string;
  description?: string;
  icon?: ReactNode;
  actionLabel?: string;
  onAction?: () => void;
  /** Custom action, e.g. a link. Takes precedence over actionLabel/onAction. */
  action?: ReactNode;
  className?: string;
};

export function EmptyState({
  title,
  description,
  icon,
  actionLabel,
  onAction,
  action,
  className,
}: EmptyStateProps) {
  const { t } = useTranslation("app");
  const content =
    action ??
    (actionLabel && onAction ? (
      <Button onClick={onAction}>{actionLabel}</Button>
    ) : null);

  return (
    <Empty className={cn("border border-dashed border-border bg-card/50", className)}>
      <EmptyHeader>
        {icon ? (
          <EmptyMedia variant="icon" aria-hidden="true">
            {icon}
          </EmptyMedia>
        ) : null}
        <EmptyTitle>{title ?? t("empty.title")}</EmptyTitle>
        <EmptyDescription>{description ?? t("empty.description")}</EmptyDescription>
      </EmptyHeader>
      {content ? <EmptyContent>{content}</EmptyContent> : null}
    </Empty>
  );
}
