import { useTranslation } from "react-i18next";

import { ErrorState } from "@/components/shared/error-state.tsx";
import { PageHeader } from "@/components/shared/page-header.tsx";
import { Skeleton } from "@/components/ui/skeleton.tsx";
import { NeedsAttention } from "@/features/family/components/attention.tsx";
import { ChildCard } from "@/features/family/components/child-card.tsx";
import { NoChildState } from "@/features/family/components/no-child.tsx";
import { useMyChildren } from "@/features/parent-students/hooks/use-parent-students.ts";

export function ParentDashboard() {
  const { t } = useTranslation("family");
  const children = useMyChildren();

  return (
    <div className="flex flex-col gap-6">
      <PageHeader title={t("dashboard.title")} description={t("dashboard.description")} />
      {children.data === undefined ? (
        children.isError ? (
          <ErrorState
            description={t("children.error")}
            onRetry={() => void children.refetch()}
          />
        ) : (
          <div className="grid gap-4 md:grid-cols-2">
            <Skeleton className="h-96 w-full" />
            <Skeleton className="h-96 w-full" />
          </div>
        )
      ) : children.data.length === 0 ? (
        <NoChildState />
      ) : (
        <>
          <NeedsAttention items={children.data} />
          <div className="grid gap-4 md:grid-cols-2 2xl:grid-cols-3">
            {children.data.map((child) => (
              <ChildCard key={child.id} child={child} />
            ))}
          </div>
        </>
      )}
    </div>
  );
}
