import { useState } from "react";
import { useTranslation } from "react-i18next";
import { toast } from "sonner";

import { DataTable } from "@/components/shared/data-table.tsx";
import { AuditReasonField } from "@/components/shared/audit-reason-field.tsx";
import { useAuditReason } from "@/lib/hooks/use-audit-reason.ts";
import { EntityFormDialog } from "@/components/shared/entity-form-dialog.tsx";
import { Button } from "@/components/ui/button";
import { EnrollmentStatusBadge } from "@/features/enrollments/components/enrollment-status-badge.tsx";
import {
  useEnrollments,
  useUpdateEnrollment,
} from "@/features/enrollments/hooks/use-enrollments.ts";
import type { EnrollmentResponse } from "@/features/enrollments/types/index.ts";
import { formatDate } from "@/lib/format/dates.ts";
import { formatShortId } from "@/lib/format/ids.ts";
import { toMutationError } from "@/lib/errors/map-api-error.ts";
import { usePagination } from "@/lib/hooks/use-pagination.ts";

type EnrollmentsTableProps = {
  canManage: boolean;
};

export function EnrollmentsTable({ canManage }: EnrollmentsTableProps) {
  const { t, i18n } = useTranslation("app");
  const { params, setPage } = usePagination();
  const { data, isLoading, isError, refetch } = useEnrollments(params);
  const updateMutation = useUpdateEnrollment();

  const audit = useAuditReason();
  const [asking, setAsking] = useState<{ enrollment: EnrollmentResponse; status: "ACTIVE" | "REJECTED" } | null>(null);

  async function updateStatus(
    enrollment: EnrollmentResponse,
    status: "ACTIVE" | "REJECTED",
    auditReason?: string,
  ) {
    if (audit.required && !auditReason) {
      audit.reset();
      setAsking({ enrollment, status });
      return;
    }
    try {
      await updateMutation.mutateAsync({
        id: enrollment.id,
        body: { status, auditReason },
      });
      toast.success(
        status === "ACTIVE"
          ? t("enrollments.approveSuccess")
          : t("enrollments.rejectSuccess"),
      );
      setAsking(null);
    } catch (error) {
      toast.error(toMutationError(error, t).message);
    }
  }

  return (
    <>
    <DataTable
      data={data}
      isLoading={isLoading}
        isError={isError}
        onRetry={() => void refetch()}
      onPageChange={setPage}
      columns={[
        {
          id: "student",
          header: t("enrollments.studentId"),
          cell: (row) => row.studentName ?? formatShortId(row.studentId),
        },
        {
          id: "circle",
          header: t("enrollments.circleId"),
          cell: (row) => row.circleName ?? formatShortId(row.circleId),
        },
        {
          id: "status",
          header: t("enrollments.status"),
          cell: (row) => <EnrollmentStatusBadge status={row.status} />,
        },
        {
          id: "enrolledDate",
          header: t("enrollments.enrolledDate"),
          cell: (row) => (row.enrolledDate ? formatDate(row.enrolledDate, i18n.language) : "—"),
        },
        {
          id: "notes",
          header: t("enrollments.notes"),
          cell: (row) => (
            <span className="line-clamp-1 max-w-48 text-muted-foreground">
              {row.notes ?? "—"}
            </span>
          ),
        },
        ...(canManage
          ? [
              {
                id: "actions",
                header: "",
                className: "w-40 text-end",
                cell: (row: EnrollmentResponse) =>
                  row.status === "PENDING" ? (
                    <div className="flex justify-end gap-1">
                      <Button
                        variant="outline"
                        size="sm"
                        disabled={updateMutation.isPending}
                        onClick={() => void updateStatus(row, "ACTIVE")}
                      >
                        {t("actions.approve")}
                      </Button>
                      <Button
                        variant="ghost"
                        size="sm"
                        className="text-destructive"
                        disabled={updateMutation.isPending}
                        onClick={() => void updateStatus(row, "REJECTED")}
                      >
                        {t("actions.reject")}
                      </Button>
                    </div>
                  ) : null,
              },
            ]
          : []),
      ]}
    />
    <EntityFormDialog
      open={asking !== null}
      onOpenChange={(open) => !open && setAsking(null)}
      title={t("staff:audit.title")}
      description={asking ? `${asking.enrollment.studentName} · ${asking.enrollment.circleName}` : undefined}
      submitLabel={asking?.status === "REJECTED" ? t("actions.reject") : t("actions.approve")}
      isPending={updateMutation.isPending}
      onSubmit={() => {
        const { ok, reason } = audit.check();
        if (ok && asking) void updateStatus(asking.enrollment, asking.status, reason);
      }}
    >
      <AuditReasonField audit={audit} />
    </EntityFormDialog>
    </>
  );
}
