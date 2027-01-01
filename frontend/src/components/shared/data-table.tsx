import { type ReactNode, useSyncExternalStore } from "react";
import { useTranslation } from "react-i18next";

import { ErrorState } from "@/components/shared/error-state.tsx";
import { Button } from "@/components/ui/button";
import { Skeleton } from "@/components/ui/skeleton";
import {
  Table,
  TableBody,
  TableCell,
  TableHead,
  TableHeader,
  TableRow,
} from "@/components/ui/table";
import type { PageResponse } from "@/lib/types/api.ts";

type Column<T> = {
  id: string;
  header: string;
  cell: (row: T) => ReactNode;
  className?: string;
};

type DataTableProps<T> = {
  columns: Column<T>[];
  data?: PageResponse<T>;
  isLoading?: boolean;
  emptyMessage?: string;
  /** Pass the query's refetch: shown with "Try again" when nothing could be loaded. */
  onRetry?: () => void;
  isError?: boolean;
  onPageChange?: (page: number) => void;
};

// Matches Tailwind's `sm` breakpoint. Only one layout is mounted, so cell content is never duplicated.
const PHONE_QUERY = "(max-width: 639.98px)";

function subscribeToPhoneQuery(onChange: () => void) {
  const query = window.matchMedia(PHONE_QUERY);
  query.addEventListener("change", onChange);
  return () => query.removeEventListener("change", onChange);
}

const isPhoneViewport = () => window.matchMedia(PHONE_QUERY).matches;

export function DataTable<T>({
  columns,
  data,
  isLoading,
  emptyMessage,
  isError,
  onRetry,
  onPageChange,
}: DataTableProps<T>) {
  const { t } = useTranslation("app");
  const rows = data?.content ?? [];
  const isPhone = useSyncExternalStore(subscribeToPhoneQuery, isPhoneViewport);
  // Row actions (and unlabelled columns) sit at the bottom of a card, without a label.
  const isFooter = (column: Column<T>) => column.id === "actions" || !column.header;
  const fields = columns.filter((column) => !isFooter(column));
  const footers = columns.filter(isFooter);

  if (isLoading) {
    return (
      <div className="flex flex-col gap-2">
        {Array.from({ length: 5 }).map((_, index) => (
          <Skeleton key={index} className="h-10 w-full" />
        ))}
      </div>
    );
  }

  if (isError && !data) {
    return <ErrorState onRetry={onRetry} />;
  }

  if (rows.length === 0) {
    return (
      <p className="rounded-lg border border-dashed border-border px-4 py-8 text-center text-sm text-muted-foreground">
        {emptyMessage ?? t("table.empty")}
      </p>
    );
  }

  return (
    <div className="flex flex-col gap-4">
      {isPhone ? (
        <ul className="flex flex-col gap-3">
          {rows.map((row, rowIndex) => (
            <li
              key={rowIndex}
              className="min-w-0 rounded-xl border border-border bg-card p-4 text-sm shadow-xs"
            >
              <dl className="flex flex-col gap-2">
                {fields.map((column) => (
                  <div
                    key={column.id}
                    className="flex flex-wrap items-baseline justify-between gap-x-4 gap-y-1"
                  >
                    <dt className="text-muted-foreground">{column.header}</dt>
                    <dd className="ms-auto min-w-0 text-end font-medium wrap-anywhere">
                      {column.cell(row)}
                    </dd>
                  </div>
                ))}
              </dl>
              {footers.map((column) => (
                <div
                  key={column.id}
                  className="mt-3 flex flex-wrap justify-end gap-2 border-t border-border pt-3 empty:hidden *:flex-wrap"
                >
                  {column.cell(row)}
                </div>
              ))}
            </li>
          ))}
        </ul>
      ) : (
        <div className="overflow-hidden rounded-lg border border-border bg-card">
          <Table>
            <TableHeader>
              <TableRow>
                {columns.map((column) => (
                  <TableHead key={column.id} className={column.className}>
                    {column.header || (
                      <span className="sr-only">{t("ui.actions", { ns: "staff" })}</span>
                    )}
                  </TableHead>
                ))}
              </TableRow>
            </TableHeader>
            <TableBody>
              {rows.map((row, rowIndex) => (
                <TableRow key={rowIndex} className="[content-visibility:auto]">
                  {columns.map((column) => (
                    <TableCell key={column.id} className={column.className}>
                      {column.cell(row)}
                    </TableCell>
                  ))}
                </TableRow>
              ))}
            </TableBody>
          </Table>
        </div>
      )}
      {data && data.totalPages > 1 && onPageChange ? (
        <div className="flex flex-wrap items-center justify-between gap-x-4 gap-y-2">
          <p className="text-sm text-muted-foreground">
            {t("table.pageInfo", {
              page: data.pageNumber + 1,
              total: data.totalPages,
              count: data.totalElements,
            })}
          </p>
          <div className="ms-auto flex items-center gap-2">
            <Button
              variant="outline"
              size="sm"
              disabled={data.pageNumber <= 0}
              onClick={() => onPageChange(data.pageNumber - 1)}
            >
              {t("table.previous")}
            </Button>
            <Button
              variant="outline"
              size="sm"
              disabled={data.last}
              onClick={() => onPageChange(data.pageNumber + 1)}
            >
              {t("table.next")}
            </Button>
          </div>
        </div>
      ) : null}
    </div>
  );
}
