import { useMemo, useState, type ReactNode } from "react";
import { useTranslation } from "react-i18next";
import { useSearchParams } from "react-router-dom";
import { toast } from "sonner";

import { ConfirmDeleteDialog } from "@/components/shared/confirm-delete-dialog.tsx";
import { DataTable } from "@/components/shared/data-table.tsx";
import { SuperAdminMosqueScopeBar } from "@/components/shared/super-admin-mosque-scope-bar.tsx";
import { Badge } from "@/components/ui/badge";
import { Button } from "@/components/ui/button";
import {
  Select,
  SelectContent,
  SelectItem,
  SelectTrigger,
  SelectValue,
} from "@/components/ui/select";
import { CircleCards } from "@/features/circles/components/circle-cards.tsx";
import { CircleFormDialog } from "@/features/circles/components/circle-form-dialog.tsx";
import { resolveCircleViewMode } from "@/features/circles/lib/circle-view-mode.ts";
import { formatSchedule } from "@/features/circles/lib/format-schedule.ts";
import {
  useCircles,
  useDeleteCircle,
} from "@/features/circles/hooks/use-circles.ts";
import type { CircleResponse } from "@/features/circles/types/index.ts";
import { useIsMobile } from "@/hooks/use-mobile.ts";
import { toMutationError } from "@/lib/errors/map-api-error.ts";
import { usePagination } from "@/lib/hooks/use-pagination.ts";

const PAGE_SIZE_OPTIONS = [20, 100];

// ponytail: local copy of DataTable page-number window; extract if a third view needs it
function getVisiblePageNumbers(currentPage: number, totalPages: number): number[] {
  if (totalPages <= 0) return [];
  if (totalPages <= 7) {
    return Array.from({ length: totalPages }, (_, i) => i + 1);
  }
  const current = currentPage + 1;
  const pages = new Set<number>([1, totalPages]);
  for (let i = current - 1; i <= current + 1; i++) {
    if (i >= 1 && i <= totalPages) pages.add(i);
  }
  return [...pages].sort((a, b) => a - b);
}

type CirclesTableProps = {
  canWrite: boolean;
  /** Optional set of circle IDs to filter by (e.g. for student enrollment filtering) */
  circleIds?: Set<string>;
};

export function CirclesTable({ canWrite, circleIds }: CirclesTableProps) {
  const { t } = useTranslation("app");
  const [searchParams] = useSearchParams();
  const isMobile = useIsMobile();
  const effectiveView = resolveCircleViewMode(searchParams, isMobile);
  const { params, setPage, setSize, setFilter } = usePagination();
  const { data, isLoading } = useCircles(circleIds ? { page: 0, size: 500 } : params);
  const deleteMutation = useDeleteCircle();
  const [formOpen, setFormOpen] = useState(false);
  const [editing, setEditing] = useState<CircleResponse | null>(null);
  const [deleting, setDeleting] = useState<CircleResponse | null>(null);

  const filteredData = useMemo(() => {
    if (!data || !circleIds) return data;
    const filtered = data.content.filter((c) => circleIds.has(c.id));
    return { ...data, content: filtered, totalElements: filtered.length };
  }, [data, circleIds]);

  async function handleDelete() {
    if (!deleting) return;
    try {
      await deleteMutation.mutateAsync(deleting.id);
      toast.success(t("circles.deleteSuccess"));
      setDeleting(null);
    } catch (error) {
      toast.error(toMutationError(error, t).message);
    }
  }

  function openEdit(circle: CircleResponse) {
    setEditing(circle);
    setFormOpen(true);
  }

  return (
    <>
      {!circleIds ? (
        <SuperAdminMosqueScopeBar
          mosqueId={params.mosqueId}
          q={params.q}
          nameFilter={{
            label: t("superAdminScope.filterHalaqaName"),
            placeholder: t("superAdminScope.filterHalaqaNamePlaceholder"),
          }}
          onApply={({ mosqueId, q }) => setFilter({ mosqueId, q })}
        />
      ) : null}
      {effectiveView === "cards" ? (
        <div className="flex flex-col gap-4">
          <CircleCards
            circles={filteredData?.content ?? []}
            isLoading={isLoading}
            canWrite={canWrite}
            onEdit={openEdit}
            onDelete={setDeleting}
          />
          {/* ponytail: DataTable columns={[]} still paints an empty table; footer only */}
          {!isLoading &&
          filteredData &&
          filteredData.content.length > 0 ? (
            <div className="flex flex-wrap items-center justify-between gap-4">
              <div className="flex flex-wrap items-center gap-4">
                <p className="text-sm text-muted-foreground">
                  {t("table.pageInfo", {
                    page: filteredData.pageNumber + 1,
                    total: filteredData.totalPages,
                    count: filteredData.totalElements,
                  })}
                </p>
                <div className="flex items-center gap-2">
                  <span className="text-sm text-muted-foreground">
                    {t("table.rowsPerPage")}
                  </span>
                  <Select
                    value={String(params.size)}
                    onValueChange={(value) => setSize(Number(value))}
                  >
                    <SelectTrigger className="h-8 w-[4.5rem]">
                      <SelectValue />
                    </SelectTrigger>
                    <SelectContent>
                      {PAGE_SIZE_OPTIONS.map((option) => (
                        <SelectItem key={option} value={String(option)}>
                          {option}
                        </SelectItem>
                      ))}
                    </SelectContent>
                  </Select>
                </div>
              </div>
              {filteredData.totalPages > 1 ? (
                <div className="flex items-center gap-1">
                  <Button
                    variant="outline"
                    size="sm"
                    disabled={filteredData.pageNumber <= 0}
                    onClick={() => setPage(filteredData.pageNumber - 1)}
                  >
                    {t("table.previous")}
                  </Button>
                  {getVisiblePageNumbers(
                    filteredData.pageNumber,
                    filteredData.totalPages,
                  ).flatMap((page, index, visiblePages) => {
                    const items: ReactNode[] = [];
                    if (index > 0 && visiblePages[index - 1]! < page - 1) {
                      items.push(
                        <span
                          key={`ellipsis-${page}`}
                          className="px-1 text-sm text-muted-foreground"
                          aria-hidden
                        >
                          …
                        </span>,
                      );
                    }
                    items.push(
                      <Button
                        key={page}
                        variant={
                          page === filteredData.pageNumber + 1
                            ? "default"
                            : "outline"
                        }
                        size="sm"
                        className="min-w-8 px-2"
                        onClick={() => setPage(page - 1)}
                      >
                        {page}
                      </Button>,
                    );
                    return items;
                  })}
                  <Button
                    variant="outline"
                    size="sm"
                    disabled={filteredData.last}
                    onClick={() => setPage(filteredData.pageNumber + 1)}
                  >
                    {t("table.next")}
                  </Button>
                </div>
              ) : null}
            </div>
          ) : null}
        </div>
      ) : (
        <DataTable
          data={filteredData}
          isLoading={isLoading}
          onPageChange={setPage}
          onSizeChange={setSize}
          pageSize={params.size}
          columns={[
            {
              id: "name",
              header: t("circles.name"),
              cell: (row) => <span className="font-medium">{row.name}</span>,
            },
            {
              id: "teacher",
              header: t("circles.teacher"),
              cell: (row) => row.teacherName?.trim() || "—",
            },
            {
              id: "level",
              header: t("circles.level"),
              cell: (row) => t(`enums.circleLevel.${row.level}`),
            },
            {
              id: "type",
              header: t("circles.type"),
              cell: (row) => t(`enums.circleType.${row.type}`),
            },
            {
              id: "schedule",
              header: t("circles.schedule"),
              cell: (row) => (
                <span className="text-muted-foreground">{formatSchedule(row)}</span>
              ),
            },
            {
              id: "capacity",
              header: t("circles.capacity"),
              cell: (row) => row.capacity ?? "—",
            },
            {
              id: "status",
              header: t("circles.status"),
              cell: (row) => (
                <Badge variant={row.status === "ACTIVE" ? "default" : "outline"}>
                  {t(`enums.circleStatus.${row.status}`)}
                </Badge>
              ),
            },
            ...(canWrite
              ? [
                  {
                    id: "actions",
                    header: "",
                    className: "w-32 text-end",
                    cell: (row: CircleResponse) => (
                      <div className="flex justify-end gap-1">
                        <Button
                          variant="ghost"
                          size="sm"
                          disabled={row.status === "ENDED"}
                          onClick={() => openEdit(row)}
                        >
                          {t("actions.edit")}
                        </Button>
                        <Button
                          variant="ghost"
                          size="sm"
                          className="text-destructive"
                          disabled={row.status === "ENDED"}
                          onClick={() => setDeleting(row)}
                        >
                          {t("actions.delete")}
                        </Button>
                      </div>
                    ),
                  },
                ]
              : []),
          ]}
        />
      )}
      {canWrite ? (
        <>
          <CircleFormDialog
            open={formOpen}
            onOpenChange={(open) => {
              setFormOpen(open);
              if (!open) setEditing(null);
            }}
            circle={editing}
          />
          <ConfirmDeleteDialog
            open={Boolean(deleting)}
            onOpenChange={(open) => {
              if (!open) setDeleting(null);
            }}
            onConfirm={() => void handleDelete()}
            isPending={deleteMutation.isPending}
          />
        </>
      ) : null}
    </>
  );
}
