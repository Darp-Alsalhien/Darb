import { useTranslation } from "react-i18next";
import { Link } from "react-router-dom";

import { Badge } from "@/components/ui/badge.tsx";
import { Skeleton } from "@/components/ui/skeleton.tsx";
import { rollupHalfCoverageToPage } from "@/features/memorization/api/rollup-half-coverage-to-page.ts";
import type { CoverageEntry } from "@/features/memorization/types/index.ts";
import { usePageWords } from "@/features/mushaf/hooks/use-page-words.ts";
import {
  getPagePreviewText,
  mushafPageLineCount,
} from "@/features/mushaf/lib/page-words.ts";

interface PageHalfGridProps {
  studentId: string;
  localePrefix: string;
  circleId: string;
  pages: number[];
  coverage?: CoverageEntry[];
  isLoading?: boolean;
  viewMode?: "tiles" | "list";
}

function PagePreviewText({
  page,
  variant = "overlay",
}: {
  page: number;
  variant?: "overlay" | "inline";
}) {
  const { data, isLoading } = usePageWords(page);
  const preview = data ? getPagePreviewText(data) : "";

  if (isLoading) {
    if (variant === "inline") {
      return (
        <Skeleton className="h-8 w-full rounded-md opacity-40" aria-hidden />
      );
    }
    return (
      <Skeleton
        className="pointer-events-none absolute inset-x-2 top-10 bottom-8 z-0 rounded-md opacity-40"
        aria-hidden
      />
    );
  }

  if (!preview) {
    return null;
  }

  const lineCount = mushafPageLineCount(page);

  if (variant === "inline") {
    return (
      <p
        className="font-arabic relative line-clamp-2 whitespace-pre-line text-sm text-muted-foreground"
        dir="rtl"
        aria-hidden
      >
        {preview}
      </p>
    );
  }

  // Madinah plate: page 1 ≈ 7 lines; pages 2+ = 15 lines (cqh divides the clip box).
  return (
    <div
      className="pointer-events-none absolute inset-x-2 top-10 bottom-8 z-0 overflow-hidden [container-type:size]"
      aria-hidden
    >
      <p
        className="font-arabic h-full whitespace-pre-line text-center text-[10px] text-muted-foreground opacity-40 [mask-image:linear-gradient(to_bottom,black_75%,transparent)]"
        dir="rtl"
        style={{ lineHeight: `calc(100cqh / ${lineCount})` }}
      >
        {preview}
      </p>
    </div>
  );
}

export function PageHalfGrid({
  studentId,
  localePrefix,
  circleId,
  pages,
  coverage = [],
  isLoading,
  viewMode = "tiles",
}: PageHalfGridProps) {
  const { t } = useTranslation("app");

  if (isLoading) {
    if (viewMode === "list") {
      return (
        <div className="flex flex-col gap-2">
          {Array.from({ length: 8 }, (_, i) => (
            <Skeleton key={i} className="h-14 w-full rounded-lg" />
          ))}
        </div>
      );
    }
    return (
      <div className="grid grid-cols-2 gap-3 sm:grid-cols-3 md:grid-cols-4 lg:grid-cols-5">
        {Array.from({ length: 12 }, (_, i) => (
          <Skeleton key={i} className="aspect-[3/4] rounded-lg" />
        ))}
      </div>
    );
  }

  const pageItems = pages.map((page) => {
    const rollup = rollupHalfCoverageToPage(page, coverage);
    const to = `/${localePrefix}/memorization/student/${studentId}/page/${page}/half/A?circleId=${circleId}`;
    const badgeVariant =
      rollup.kind === "grade" || rollup.kind === "assessed"
        ? "default"
        : "secondary";

    let badgeText = t("memorization.pageLabel", { page });
    if (rollup.kind === "partial") {
      badgeText = `${t("memorization.pageLabel", { page })} · ${t("memorization.pageCoveragePartial")}`;
    } else if (rollup.kind === "assessed") {
      badgeText = `${t("memorization.pageLabel", { page })} · ${t("memorization.assessed")}`;
    } else if (rollup.kind === "grade") {
      badgeText = `${t("memorization.pageLabel", { page })} · ${t(`memorization.grades.${rollup.grade}`)}`;
    }

    return { page, to, badgeVariant, badgeText } as const;
  });

  if (viewMode === "list") {
    return (
      <div className="flex flex-col gap-2">
        {pageItems.map(({ page, to, badgeVariant, badgeText }) => (
          <Link
            key={page}
            to={to}
            className="flex items-center gap-3 rounded-lg border bg-card p-3 transition-colors hover:bg-primary/10"
          >
            <span className="w-10 shrink-0 text-lg font-semibold tabular-nums">
              {page}
            </span>
            <div className="min-w-0 flex-1">
              <PagePreviewText page={page} variant="inline" />
            </div>
            <Badge variant={badgeVariant} className="shrink-0 text-[10px]">
              {badgeText}
            </Badge>
          </Link>
        ))}
      </div>
    );
  }

  return (
    <div className="grid grid-cols-2 gap-3 sm:grid-cols-3 md:grid-cols-4 lg:grid-cols-5">
      {pageItems.map(({ page, to, badgeVariant, badgeText }) => (
        <div
          key={page}
          className="flex flex-col overflow-hidden rounded-lg border bg-card"
        >
          <Link
            to={to}
            className="relative flex aspect-[3/4] flex-col bg-muted transition-colors hover:bg-primary/10"
          >
            <span className="absolute start-2 top-2 z-10 rounded bg-background/90 px-1.5 py-0.5 text-base font-semibold tabular-nums text-foreground">
              {page}
            </span>
            <PagePreviewText page={page} variant="overlay" />
            <div className="relative z-[1] mt-auto flex justify-end p-1">
              <Badge variant={badgeVariant} className="text-[10px]">
                {badgeText}
              </Badge>
            </div>
          </Link>
        </div>
      ))}
    </div>
  );
}
