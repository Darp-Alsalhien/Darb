import { useTranslation } from "react-i18next";

import { Badge } from "@/components/ui/badge.tsx";
import { Button } from "@/components/ui/button.tsx";
import { Card } from "@/components/ui/card.tsx";
import { formatDate } from "@/lib/format/dates.ts";
import { surahName } from "@/lib/quran/surahs.ts";
import type { PageResponse } from "@/lib/types/api.ts";

import type { MemorizationProgressResponse } from "../types/index.ts";

/** Logged by the student and not yet graded by staff. */
// eslint-disable-next-line react-refresh/only-export-components
export const isWaiting = (row: MemorizationProgressResponse) =>
  !!row.selfReported && !row.verified;

/** Read-only view for students and parents. */
export function RecitationCards({
  data,
  isSelf,
  onPageChange,
}: {
  data: PageResponse<MemorizationProgressResponse>;
  isSelf: boolean;
  onPageChange: (page: number) => void;
}) {
  const { t, i18n } = useTranslation(["app", "journey"]);

  return (
    <div className="flex flex-col gap-4">
      <ul className="grid gap-3 md:grid-cols-2">
        {data.content.map((row) => (
          <li key={row.id} className="min-w-0">
            <Card className="h-full flex-row flex-wrap items-center justify-between gap-2 p-4">
              <div className="min-w-0">
                <h2 className="text-lg leading-snug">
                  {t("journey:recitation.surah", {
                    surah: surahName(row.surahNumber, i18n.language),
                  })}
                </h2>
                <p className="text-sm">
                  {t("journey:recitation.ayahs", { from: row.ayahFrom, to: row.ayahTo })}
                </p>
                <p className="text-sm text-muted-foreground">
                  {formatDate(row.sessionDate, i18n.language)}
                </p>
              </div>
              <div className="ms-auto flex flex-col items-end gap-1">
                {isWaiting(row) ? (
                  <Badge variant="outline">
                    {t(isSelf ? "journey:recitation.waiting" : "journey:recitation.waitingOther")}
                  </Badge>
                ) : (
                  <>
                    {row.grade ? (
                      <Badge variant="secondary">
                        {t(`memorization.grades.${row.grade}`)}
                      </Badge>
                    ) : null}
                    {row.tajweedScore != null ? (
                      <span className="text-xs text-muted-foreground">
                        {t("journey:recitation.tajweed", { score: row.tajweedScore })}
                      </span>
                    ) : null}
                  </>
                )}
              </div>
            </Card>
          </li>
        ))}
      </ul>
      {data.totalPages > 1 ? (
        <div className="flex flex-wrap items-center justify-between gap-2">
          <p className="text-sm text-muted-foreground">
            {t("table.pageInfo", {
              page: data.pageNumber + 1,
              total: data.totalPages,
              count: data.totalElements,
            })}
          </p>
          <div className="ms-auto flex gap-2">
            <Button
              variant="outline"
              disabled={data.pageNumber <= 0}
              onClick={() => onPageChange(data.pageNumber - 1)}
            >
              {t("table.previous")}
            </Button>
            <Button
              variant="outline"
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
