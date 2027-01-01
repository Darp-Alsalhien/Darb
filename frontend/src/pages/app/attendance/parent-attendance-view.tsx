import { useEffect, useState } from "react";
import { useTranslation } from "react-i18next";
import { useSearchParams } from "react-router-dom";

import { ErrorState } from "@/components/shared/error-state.tsx";
import { SectionCard } from "@/components/shared/section-card.tsx";
import { Button } from "@/components/ui/button.tsx";
import { Skeleton } from "@/components/ui/skeleton.tsx";
import { AttendanceDayList } from "@/features/family/components/attendance-day-list.tsx";
import { NoChildState } from "@/features/family/components/no-child.tsx";
import { QueryContent } from "@/features/family/components/query-content.tsx";
import { useChildAttendance } from "@/features/family/lib/queries.ts";
import { useMyChildren } from "@/features/parent-students/hooks/use-parent-students.ts";
import type { StudentResponse } from "@/features/students/types/index.ts";

const STEP = 12;

function ChildAttendance({ child, recordId }: { child: StudentResponse; recordId: string | null }) {
  const { t } = useTranslation("family");
  const query = useChildAttendance(child.id);
  const [limit, setLimit] = useState(STEP);
  const name = child.fullName ?? "";
  const loaded = !!query.data;

  useEffect(() => {
    if (recordId && loaded) {
      document.getElementById(`session-${recordId}`)?.scrollIntoView({ block: "center" });
    }
  }, [recordId, loaded]);

  return (
    <SectionCard title={name}>
      <QueryContent
        query={query}
        empty={t("attendance.emptyAll")}
        isEmpty={(page) => page.content.length === 0}
      >
        {(page) => {
          // Always long enough to reach the record an excuse link points at.
          const needed = page.content.findIndex((r) => r.id === recordId) + 1;
          const shown = Math.max(limit, needed);
          return (
            <div className="flex flex-col gap-3">
              <AttendanceDayList
                records={page.content.slice(0, shown)}
                childName={name}
                highlightId={recordId}
              />
              {page.content.length > shown ? (
                <Button variant="outline" className="self-start" onClick={() => setLimit(shown + STEP)}>
                  {t("attendance.showMore")}
                </Button>
              ) : null}
            </div>
          );
        }}
      </QueryContent>
    </SectionCard>
  );
}

export function ParentAttendanceView() {
  const { t } = useTranslation("family");
  const children = useMyChildren();
  const [params, setParams] = useSearchParams();

  if (children.data === undefined) {
    return children.isError ? (
      <ErrorState description={t("children.error")} onRetry={() => void children.refetch()} />
    ) : (
      <Skeleton className="h-64 w-full" />
    );
  }
  if (children.data.length === 0) return <NoChildState />;

  const selected =
    children.data.find((c) => c.id === params.get("child")) ?? children.data[0];

  return (
    <div className="flex max-w-3xl flex-col gap-4">
      {children.data.length > 1 ? (
        <div role="group" aria-label={t("common.childSwitcher")} className="flex flex-wrap gap-2">
          {children.data.map((child) => (
            <Button
              key={child.id}
              variant={child.id === selected.id ? "default" : "outline"}
              aria-pressed={child.id === selected.id}
              className="h-auto max-w-full rounded-full px-4 py-2 whitespace-normal"
              onClick={() => setParams({ child: child.id }, { replace: true })}
            >
              <bdi>{child.fullName}</bdi>
            </Button>
          ))}
        </div>
      ) : null}
      <ChildAttendance key={selected.id} child={selected} recordId={params.get("record")} />
    </div>
  );
}
