import { useMemo, useState } from "react";
import { useTranslation } from "react-i18next";
import { Link } from "react-router-dom";
import { toast } from "sonner";

import { PageHeader } from "@/components/shared/page-header.tsx";
import { Alert, AlertDescription } from "@/components/ui/alert.tsx";
import { Button } from "@/components/ui/button.tsx";
import { Field, FieldLabel } from "@/components/ui/field.tsx";
import {
  Select,
  SelectContent,
  SelectItem,
  SelectTrigger,
  SelectValue,
} from "@/components/ui/select.tsx";
import { Tabs, TabsContent, TabsList, TabsTrigger } from "@/components/ui/tabs.tsx";
import { Textarea } from "@/components/ui/textarea.tsx";
import {
  buildAyahTextMap,
  expandAyahRange,
  getHalfPage,
  isAyahInHalf,
  MushafTextPanel,
  parseHalfPageId,
  usePageWords,
  type PageHalf,
} from "@/features/mushaf/index.ts";
import { useMushafPlateTheme } from "@/features/mushaf/hooks/use-mushaf-plate-theme.ts";
import { toMutationError } from "@/lib/errors/map-api-error.ts";
import type { RecitationGrade } from "@/lib/types/api.ts";
import { cn } from "@/lib/utils";

import { AssessmentToolbar, ReadonlyStampSummary } from "./assessment-toolbar.tsx";
import { AyahStampList } from "./ayah-stamp-list.tsx";
import {
  expandLessonAssignedKeys,
  groupStampsByHalf,
} from "../lib/assigned-ayah-keys.ts";
import {
  getHomeworkChromeScope,
  halvesForHomeworkLine,
} from "../lib/homework-chrome.ts";
import {
  useCreateMemorizationAttempt,
  useLessonAssignment,
  useMemorizationAttempt,
} from "../hooks/use-mushaf-memorization.ts";
import {
  mergeAttemptStamps,
  stampKey,
  useStampSession,
} from "../hooks/use-stamp-session.ts";
import type { MemorizationAttemptResponse } from "../types/index.ts";

function getHalfEntryById(id: string) {
  try {
    const { page, half } = parseHalfPageId(id);
    return getHalfPage(page, half);
  } catch {
    return undefined;
  }
}

const GRADES: RecitationGrade[] = [
  "EXCELLENT",
  "VERY_GOOD",
  "GOOD",
  "ACCEPTABLE",
  "POOR",
];

function todayLocalDate(): string {
  return new Date().toISOString().slice(0, 10);
}

interface HalfPageViewerProps {
  studentId: string;
  localePrefix: string;
  circleId: string;
  page: number;
  half: PageHalf;
  readonly: boolean;
  /** Display name for recording-for chrome in PageHeader. */
  studentName?: string;
}

interface HalfPageSessionProps {
  studentId: string;
  localePrefix: string;
  circleId: string;
  page: number;
  half: PageHalf;
  readonly: boolean;
  existingAttempt: MemorizationAttemptResponse | null | undefined;
  juz: number;
}

function HalfPageSession({
  studentId,
  localePrefix,
  circleId,
  page,
  half,
  readonly,
  existingAttempt,
  juz,
}: HalfPageSessionProps) {
  const { t } = useTranslation("app");
  const [grade, setGrade] = useState<RecitationGrade | undefined>(
    existingAttempt?.grade,
  );
  const [notes, setNotes] = useState(existingAttempt?.notes ?? "");
  const [plateTheme, setPlateTheme] = useMushafPlateTheme();
  const sessionDate = todayLocalDate();

  const { data: pageWords, isError: pageWordsError } = usePageWords(page);
  const { data: lesson } = useLessonAssignment(studentId, circleId);
  const createAttempt = useCreateMemorizationAttempt(studentId);

  const pageAyahs = useMemo(() => {
    const halfA = getHalfPage(page, "A");
    const halfB = getHalfPage(page, "B");
    return [...expandAyahRange(halfA), ...expandAyahRange(halfB)];
  }, [page]);

  const assignedKeys = useMemo(() => {
    if (!lesson) return null;
    const allKeys = expandLessonAssignedKeys(lesson, getHalfEntryById);
    const pageKeySet = new Set(pageAyahs.map((ayah) => stampKey(ayah)));
    const onPage = new Set<string>();
    for (const key of allKeys) {
      if (pageKeySet.has(key)) onPage.add(key);
    }
    return onPage;
  }, [lesson, pageAyahs]);

  const ayahTextMap = useMemo(
    () => (pageWords ? buildAyahTextMap(pageWords, pageAyahs) : undefined),
    [pageWords, pageAyahs],
  );

  const {
    stamps,
    activeType,
    setActiveType,
    selectionGrain,
    setSelectionGrain,
    tajweedCount,
    hifzCount,
    nearCap,
    addAyahStamp,
    addWordStamp,
    addAyahRange,
    undoLast,
  } = useStampSession({
    initialStamps: existingAttempt?.stamps ?? [],
    readonly,
  });

  const [rangeAnchor, setRangeAnchor] = useState<{
    surah: number;
    ayah: number;
  } | null>(null);

  function handleAyahClick(surah: number, ayah: number) {
    if (selectionGrain === "word") return;
    if (selectionGrain === "ayah") {
      addAyahStamp(surah, ayah);
      return;
    }
    // range: first click anchors, second paints inclusive slice in display order
    if (!rangeAnchor) {
      setRangeAnchor({ surah, ayah });
      return;
    }
    const startIdx = pageAyahs.findIndex(
      (a) => a.surah === rangeAnchor.surah && a.ayah === rangeAnchor.ayah,
    );
    const endIdx = pageAyahs.findIndex(
      (a) => a.surah === surah && a.ayah === ayah,
    );
    if (startIdx >= 0 && endIdx >= 0) {
      const lo = Math.min(startIdx, endIdx);
      const hi = Math.max(startIdx, endIdx);
      addAyahRange(
        pageAyahs.slice(lo, hi + 1).map((a) => ({
          surah: a.surah,
          ayah: a.ayah,
        })),
      );
    }
    setRangeAnchor(null);
  }

  function handleWordClick(surah: number, ayah: number, wordIndex: number) {
    if (selectionGrain !== "word") return;
    addWordStamp(surah, ayah, wordIndex);
  }

  function handleSelectionGrainChange(grain: typeof selectionGrain) {
    setSelectionGrain(grain);
    if (grain !== "range") setRangeAnchor(null);
  }

  const previewLabel =
    selectionGrain === "range" && rangeAnchor
      ? `${rangeAnchor.surah}:${rangeAnchor.ayah}…`
      : undefined;

  async function handleSave() {
    try {
      const { A, B } = groupStampsByHalf(page, stamps, isAyahInHalf);
      const noteValue = notes.trim() || undefined;
      const upserts: Array<Promise<unknown>> = [];

      if (A.length > 0) {
        upserts.push(
          createAttempt.mutateAsync({
            circleId,
            page,
            half: "A",
            sessionDate,
            grade,
            notes: noteValue,
            stamps: A,
          }),
        );
      }
      if (B.length > 0) {
        upserts.push(
          createAttempt.mutateAsync({
            circleId,
            page,
            half: "B",
            sessionDate,
            grade,
            notes: noteValue,
            stamps: B,
          }),
        );
      }
      if (upserts.length === 0) {
        upserts.push(
          createAttempt.mutateAsync({
            circleId,
            page,
            half,
            sessionDate,
            grade,
            notes: noteValue,
            stamps: [],
          }),
        );
      }

      await Promise.all(upserts);
      toast.success(t("memorization.attemptSaved"));
    } catch (error) {
      const { message } = toMutationError(error, t);
      toast.error(message || t("memorization.attemptSaveError"));
    }
  }

  const mushafPanel = (
    <div className="flex flex-col gap-3">
      {pageWordsError ? (
        <Alert variant="destructive">
          <AlertDescription>{t("memorization.pageWordsLoadError")}</AlertDescription>
        </Alert>
      ) : null}
      <div className="flex flex-wrap gap-2">
        <Button
          type="button"
          size="sm"
          variant={plateTheme === "day" ? "default" : "outline"}
          onClick={() => setPlateTheme("day")}
          aria-pressed={plateTheme === "day"}
        >
          {t("memorization.plateThemeDay")}
        </Button>
        <Button
          type="button"
          size="sm"
          variant={plateTheme === "night" ? "default" : "outline"}
          onClick={() => setPlateTheme("night")}
          aria-pressed={plateTheme === "night"}
        >
          {t("memorization.plateThemeNight")}
        </Button>
      </div>
      <div data-mushaf-plate={plateTheme}>
        <MushafTextPanel
          ayahs={pageAyahs}
          ayahTextMap={ayahTextMap}
          pageWords={pageWords}
          stamps={stamps}
          assignedKeys={assignedKeys}
          readonly={readonly}
          selectionGrain={selectionGrain}
          rangeAnchor={rangeAnchor}
          onAyahClick={readonly ? undefined : handleAyahClick}
          onWordClick={readonly ? undefined : handleWordClick}
        />
      </div>
    </div>
  );

  const ayahPanel = (
    <div className="flex min-h-0 flex-1 flex-col gap-3">
      <AyahStampList
        ayahs={pageAyahs}
        stamps={stamps}
        ayahTextMap={ayahTextMap}
        assignedKeys={assignedKeys}
        readonly={readonly}
        onAyahClick={readonly ? undefined : handleAyahClick}
      />
      <Field>
        <FieldLabel>{t("memorization.grade")}</FieldLabel>
        {readonly ? (
          <p className="text-sm text-muted-foreground">
            {grade ? t(`memorization.grades.${grade}`) : "—"}
          </p>
        ) : (
          <Select
            value={grade ?? ""}
            onValueChange={(value) =>
              setGrade((value as RecitationGrade) || undefined)
            }
          >
            <SelectTrigger>
              <SelectValue placeholder={t("onboarding.selectPlaceholder")} />
            </SelectTrigger>
            <SelectContent>
              {GRADES.map((g) => (
                <SelectItem key={g} value={g}>
                  {t(`memorization.grades.${g}`)}
                </SelectItem>
              ))}
            </SelectContent>
          </Select>
        )}
      </Field>
      <Field>
        <FieldLabel>{t("memorization.teacherNotes")}</FieldLabel>
        <Textarea
          rows={3}
          value={notes}
          readOnly={readonly}
          disabled={readonly}
          onChange={
            readonly
              ? undefined
              : (event) => setNotes(event.target.value)
          }
        />
      </Field>
    </div>
  );

  return (
    <>
      {!readonly ? (
        <AssessmentToolbar
          activeType={activeType}
          onTypeChange={setActiveType}
          selectionGrain={selectionGrain}
          onSelectionGrainChange={handleSelectionGrainChange}
          onUndo={undoLast}
          onSave={() => void handleSave()}
          tajweedCount={tajweedCount}
          hifzCount={hifzCount}
          isSaving={createAttempt.isPending}
          canUndo={stamps.length > 0}
          nearCap={nearCap}
          previewLabel={previewLabel}
        />
      ) : (
        <ReadonlyStampSummary
          stampCount={stamps.length}
          tajweedCount={tajweedCount}
          hifzCount={hifzCount}
        />
      )}

      <div className="hidden gap-4 lg:grid lg:grid-cols-[3fr_2fr]">
        {mushafPanel}
        {ayahPanel}
      </div>

      <Tabs defaultValue="mushaf" className="lg:hidden">
        <TabsList className="w-full">
          <TabsTrigger value="mushaf" className="flex-1">
            {t("memorization.tabMushaf")}
          </TabsTrigger>
          <TabsTrigger value="ayahs" className="flex-1">
            {t("memorization.tabAyahs")}
          </TabsTrigger>
        </TabsList>
        <TabsContent value="mushaf">{mushafPanel}</TabsContent>
        <TabsContent value="ayahs">{ayahPanel}</TabsContent>
      </Tabs>

      {!readonly && stamps.length > 0 ? (
        <p className={cn("text-sm text-muted-foreground")}>
          {t("memorization.savePreview", {
            tajweed: tajweedCount,
            hifz: hifzCount,
          })}
        </p>
      ) : null}

      <Button variant="outline" asChild className="lg:hidden">
        <Link
          to={`/${localePrefix}/memorization/student/${studentId}/juz/${juz}?circleId=${circleId}`}
        >
          {t("memorization.back")}
        </Link>
      </Button>
    </>
  );
}

export function HalfPageViewer({
  studentId,
  localePrefix,
  circleId,
  page,
  half,
  readonly,
  studentName,
}: HalfPageViewerProps) {
  const { t } = useTranslation("app");
  const otherHalf: PageHalf = half === "A" ? "B" : "A";

  // Chrome owner: RQ dedupes with HalfPageSession — do not lift session state.
  const { data: lesson } = useLessonAssignment(studentId, circleId);

  // Full-page UI needs stamps from both halves; URL `half` still owns grade/notes preference.
  const { data: urlAttempt, isLoading: urlLoading } = useMemorizationAttempt(
    studentId,
    page,
    half,
    circleId,
  );
  const { data: otherAttempt, isLoading: otherLoading } = useMemorizationAttempt(
    studentId,
    page,
    otherHalf,
    circleId,
  );

  const isLoading = urlLoading || otherLoading;

  const existingAttempt = useMemo((): MemorizationAttemptResponse | null => {
    if (urlAttempt == null && otherAttempt == null) return null;
    const base = urlAttempt ?? otherAttempt!;
    return {
      ...base,
      grade: urlAttempt != null ? urlAttempt.grade : otherAttempt!.grade,
      notes: urlAttempt != null ? urlAttempt.notes : otherAttempt!.notes,
      stamps: mergeAttemptStamps(urlAttempt?.stamps, otherAttempt?.stamps),
    };
  }, [urlAttempt, otherAttempt]);

  const juz = useMemo(() => getHalfPage(page, half).juz, [page, half]);

  const sessionKey = isLoading
    ? "loading"
    : `${half}-${urlAttempt?.id ?? "new"}-${otherAttempt?.id ?? "new"}`;

  const homeworkScope = getHomeworkChromeScope(lesson ?? null);

  let homeworkLine: string | null = null;
  if (homeworkScope?.kind === "half") {
    const shown = halvesForHomeworkLine(homeworkScope.halves, page);
    if (shown.length === 1) {
      const label =
        shown[0].half === "A"
          ? t("memorization.halfA")
          : t("memorization.halfB");
      homeworkLine = t("memorization.homeworkHalf", { halves: label });
    } else {
      homeworkLine = t("memorization.homeworkHalf", {
        halves: t("memorization.halfPagesCount", { count: shown.length }),
      });
    }
  } else if (homeworkScope?.kind === "ayah") {
    homeworkLine = t("memorization.homeworkAyahRange", {
      from: `${homeworkScope.surahFrom}:${homeworkScope.ayahFrom}`,
      to: `${homeworkScope.surahTo}:${homeworkScope.ayahTo}`,
    });
  }

  return (
    <div className="flex flex-col gap-4">
      <PageHeader
        title={t("memorization.pageLabel", { page })}
        description={
          studentName
            ? t("memorization.recordingFor", { name: studentName })
            : t("memorization.halfPageDescription")
        }
        secondary={homeworkLine ?? undefined}
        actions={
          <Button variant="outline" asChild>
            <Link
              to={`/${localePrefix}/memorization/student/${studentId}/juz/${juz}?circleId=${circleId}`}
            >
              {t("memorization.back")}
            </Link>
          </Button>
        }
      />

      {!isLoading ? (
        <HalfPageSession
          key={sessionKey}
          studentId={studentId}
          localePrefix={localePrefix}
          circleId={circleId}
          page={page}
          half={half}
          readonly={readonly}
          existingAttempt={existingAttempt}
          juz={juz}
        />
      ) : null}
    </div>
  );
}
