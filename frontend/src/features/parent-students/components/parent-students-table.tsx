import { useState } from "react";
import { useTranslation } from "react-i18next";
import { toast } from "sonner";

import { ConfirmDeleteDialog } from "@/components/shared/confirm-delete-dialog.tsx";
import { DataTable } from "@/components/shared/data-table.tsx";
import { Badge } from "@/components/ui/badge";
import { Button } from "@/components/ui/button";
import { ParentStudentFormDialog } from "@/features/parent-students/components/parent-student-form-dialog.tsx";
import {
  useDeleteParentStudent,
  useParentStudents,
} from "@/features/parent-students/hooks/use-parent-students.ts";
import type { ParentStudentResponse } from "@/features/parent-students/types/index.ts";
import { formatShortId } from "@/lib/format/ids.ts";
import { toMutationError } from "@/lib/errors/map-api-error.ts";
import { usePagination } from "@/lib/hooks/use-pagination.ts";

export function ParentStudentsTable() {
  const { t } = useTranslation("app");
  const { params, setPage } = usePagination();
  const { data, isLoading, isError, refetch } = useParentStudents(params);
  const deleteMutation = useDeleteParentStudent();
  const [formOpen, setFormOpen] = useState(false);
  const [editing, setEditing] = useState<ParentStudentResponse | null>(null);
  const [deleting, setDeleting] = useState<ParentStudentResponse | null>(null);

  async function handleDelete(auditReason?: string) {
    if (!deleting) return;
    try {
      await deleteMutation.mutateAsync({ id: deleting.id, auditReason });
      toast.success(t("parentStudents.deleteSuccess"));
      setDeleting(null);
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
            id: "parent",
            header: t("parentStudents.parentUserId"),
            cell: (row) => row.parentName ?? formatShortId(row.parentUserId),
          },
          {
            id: "student",
            header: t("parentStudents.studentId"),
            cell: (row) => row.studentName ?? formatShortId(row.studentId),
          },
          {
            id: "relationship",
            header: t("parentStudents.relationship"),
            cell: (row) => row.relationship ?? "—",
          },
          {
            id: "isPrimary",
            header: t("parentStudents.isPrimary"),
            cell: (row) =>
              row.isPrimary ? (
                <Badge>{t("parentStudents.primaryYes")}</Badge>
              ) : (
                "—"
              ),
          },
          {
            id: "notifications",
            header: t("parentStudents.receivesNotifications"),
            cell: (row) =>
              row.receivesNotifications
                ? t("parentStudents.notificationsYes")
                : t("parentStudents.notificationsNo"),
          },
          {
            id: "actions",
            header: "",
            className: "w-32 text-end",
            cell: (row) => (
              <div className="flex justify-end gap-1">
                <Button
                  variant="ghost"
                  size="sm"
                  onClick={() => {
                    setEditing(row);
                    setFormOpen(true);
                  }}
                >
                  {t("actions.edit")}
                </Button>
                <Button
                  variant="ghost"
                  size="sm"
                  className="text-destructive"
                  onClick={() => setDeleting(row)}
                >
                  {t("actions.delete")}
                </Button>
              </div>
            ),
          },
        ]}
      />
      <ParentStudentFormDialog
        open={formOpen}
        onOpenChange={(open) => {
          setFormOpen(open);
          if (!open) setEditing(null);
        }}
        link={editing}
      />
      <ConfirmDeleteDialog
        open={Boolean(deleting)}
        onOpenChange={(open) => {
          if (!open) setDeleting(null);
        }}
        audited
        onConfirm={(reason) => void handleDelete(reason)}
        isPending={deleteMutation.isPending}
      />
    </>
  );
}
