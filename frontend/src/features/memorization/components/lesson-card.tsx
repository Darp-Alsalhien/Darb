import { useTranslation } from "react-i18next";
import { Link } from "react-router-dom";
import { BookOpenIcon } from "lucide-react";

import { Button } from "@/components/ui/button.tsx";
import {
  Card,
  CardContent,
  CardDescription,
  CardHeader,
  CardTitle,
} from "@/components/ui/card.tsx";
import {
  getAllHalves,
  isAyahInHalf,
  parseHalfPageId,
  type PageHalf,
} from "@/features/mushaf/index.ts";
import type { LessonAssignmentResponse } from "@/features/memorization/types/index.ts";
import { DEFAULT_LOCALE } from "@/i18n/index.ts";

interface LessonCardProps {
  lesson: LessonAssignmentResponse;
  studentId: string;
  localePrefix: string;
}

function hasAyahRange(lesson: LessonAssignmentResponse): boolean {
  return (
    lesson.surahFrom != null &&
    lesson.ayahFrom != null &&
    lesson.surahTo != null &&
    lesson.ayahTo != null
  );
}

function resolvePrimaryTarget(
  lesson: LessonAssignmentResponse,
): { page: number; half: PageHalf } | null {
  const primaryHalfId = lesson.halfPageIds[0];
  if (primaryHalfId) {
    try {
      return parseHalfPageId(primaryHalfId);
    } catch {
      return null;
    }
  }

  if (!hasAyahRange(lesson)) return null;

  for (const half of getAllHalves()) {
    if (isAyahInHalf(half.page, half.half, lesson.surahFrom!, lesson.ayahFrom!)) {
      return { page: half.page, half: half.half };
    }
  }
  return null;
}

export function LessonCard({ lesson, studentId, localePrefix }: LessonCardProps) {
  const { t } = useTranslation("app");
  const target = resolvePrimaryTarget(lesson);
  if (!target) return null;

  const { page, half } = target;
  const ayahMode = hasAyahRange(lesson) && lesson.halfPageIds.length === 0;
  const halfLabel =
    half === "A" ? t("memorization.halfA") : t("memorization.halfB");

  return (
    <Card className="border-primary/30 bg-primary/5">
      <CardHeader className="pb-2">
        <CardTitle className="flex items-center gap-2 text-lg">
          <BookOpenIcon className="size-5" aria-hidden />
          {t("memorization.currentLesson")}
        </CardTitle>
        <CardDescription>{t("memorization.lessonDescription")}</CardDescription>
      </CardHeader>
      <CardContent className="flex flex-col gap-3 sm:flex-row sm:items-center sm:justify-between">
        <div className="flex flex-col gap-1">
          {ayahMode ? (
            <span className="text-base font-semibold">
              {t("memorization.pageLabel", { page })} ·{" "}
              {t("memorization.lessonAyahRange", {
                from: `${lesson.surahFrom}:${lesson.ayahFrom}`,
                to: `${lesson.surahTo}:${lesson.ayahTo}`,
              })}
            </span>
          ) : (
            <>
              <span className="text-base font-semibold">
                {t("memorization.pageLabel", { page })} · {halfLabel}
              </span>
              {lesson.halfPageIds.length > 1 ? (
                <span className="text-sm text-muted-foreground">
                  {t("memorization.halfPagesCount", {
                    count: lesson.halfPageIds.length,
                  })}
                </span>
              ) : null}
            </>
          )}
          {lesson.note ? (
            <p className="text-sm text-muted-foreground">{lesson.note}</p>
          ) : null}
        </div>
        <Button asChild>
          <Link
            to={`/${localePrefix ?? DEFAULT_LOCALE}/memorization/student/${studentId}/page/${page}/half/${half}?circleId=${lesson.circleId}`}
          >
            {t("memorization.openLesson")}
          </Link>
        </Button>
      </CardContent>
    </Card>
  );
}
