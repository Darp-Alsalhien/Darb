import { HeartIcon } from "lucide-react";
import { useTranslation } from "react-i18next";

import { ErrorState } from "@/components/shared/error-state.tsx";
import { SectionCard } from "@/components/shared/section-card.tsx";
import { Skeleton } from "@/components/ui/skeleton.tsx";
import { formatRelative } from "@/lib/format/dates.ts";

import { useEncouragements } from "../hooks/use-journey.ts";

/** The newest encouragement a parent sent. */
export function EncouragementCard({
  studentId,
  className,
}: {
  studentId: string;
  className?: string;
}) {
  const { t, i18n } = useTranslation("journey");
  const { data, isPending, isError, refetch } = useEncouragements(studentId);
  const latest = data?.[0];

  return (
    <SectionCard className={className} title={t("encouragement.title")}>
      {isError ? (
        <ErrorState onRetry={() => void refetch()} />
      ) : isPending ? (
        <Skeleton className="h-20 w-full" />
      ) : latest ? (
        <figure className="m-0 flex items-start gap-3 rounded-xl bg-accent/15 p-4">
          <HeartIcon aria-hidden="true" className="mt-1 size-6 shrink-0 text-primary" />
          <div className="min-w-0">
            <blockquote className="m-0 font-serif text-2xl font-semibold wrap-break-word">
              {t(`encouragement.codes.${latest.code}`)}
            </blockquote>
            <figcaption className="mt-1 text-sm text-muted-foreground">
              {t("encouragement.from", { name: latest.parentName })}
              {" · "}
              <time dateTime={latest.createdAt}>
                {formatRelative(latest.createdAt, i18n.language)}
              </time>
            </figcaption>
          </div>
        </figure>
      ) : (
        <p className="text-sm text-muted-foreground">{t("encouragement.empty")}</p>
      )}
    </SectionCard>
  );
}
