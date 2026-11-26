import { useMemo, useState } from "react";
import { useTranslation } from "react-i18next";
import { toast } from "sonner";

import { EntityFormDialog } from "@/components/shared/entity-form-dialog.tsx";
import { Button } from "@/components/ui/button.tsx";
import { Field, FieldGroup, FieldLabel } from "@/components/ui/field.tsx";
import {
  Select,
  SelectContent,
  SelectItem,
  SelectTrigger,
  SelectValue,
} from "@/components/ui/select.tsx";
import { Textarea } from "@/components/ui/textarea.tsx";
import {
  expandAyahRange,
  getFormalJuzLabel,
  getHalfPage,
  getPagesInJuz,
  halfPageId,
  toAppLocale,
} from "@/features/mushaf/index.ts";
import { useUpsertLessonAssignment } from "@/features/memorization/hooks/use-mushaf-memorization.ts";
import { toMutationError } from "@/lib/errors/map-api-error.ts";
import { formatShortId } from "@/lib/format/ids.ts";
import { cn } from "@/lib/utils";

type AssignMode = "half" | "ayah";

interface EnrolledCircle {
  circleId: string;
  circleName?: string;
}

interface AssignLessonDialogProps {
  studentId: string;
  circles: EnrolledCircle[];
  defaultCircleId?: string;
}

interface PageAyah {
  surah: number;
  ayah: number;
}

function ayahKey(ayah: PageAyah): string {
  return `${ayah.surah}:${ayah.ayah}`;
}

function ayahPosition(surah: number, ayah: number): number {
  return surah * 1000 + ayah;
}

function getPageAyahs(page: number): PageAyah[] {
  return [
    ...expandAyahRange(getHalfPage(page, "A")),
    ...expandAyahRange(getHalfPage(page, "B")),
  ];
}

function parseAyahKey(key: string): PageAyah | null {
  const [surahRaw, ayahRaw] = key.split(":");
  const surah = Number(surahRaw);
  const ayah = Number(ayahRaw);
  if (!Number.isFinite(surah) || !Number.isFinite(ayah)) return null;
  return { surah, ayah };
}

export function AssignLessonDialog({
  studentId,
  circles,
  defaultCircleId,
}: AssignLessonDialogProps) {
  const { t, i18n } = useTranslation("app");
  const locale = toAppLocale(i18n.language);
  const [open, setOpen] = useState(false);
  const [circleId, setCircleId] = useState(defaultCircleId ?? circles[0]?.circleId ?? "");
  const [mode, setMode] = useState<AssignMode>("half");
  const [juz, setJuz] = useState(1);
  const [page, setPage] = useState(1);
  const [selectedHalves, setSelectedHalves] = useState<string[]>([]);
  const [ayahFromKey, setAyahFromKey] = useState("");
  const [ayahToKey, setAyahToKey] = useState("");
  const [note, setNote] = useState("");

  const upsertLesson = useUpsertLessonAssignment(studentId);

  const pagesInJuz = useMemo(() => getPagesInJuz(juz), [juz]);
  const pageAyahs = useMemo(() => getPageAyahs(page), [page]);

  function resetAyahRangeForPage(nextPage: number) {
    const ayahs = getPageAyahs(nextPage);
    const first = ayahs[0];
    const last = ayahs[ayahs.length - 1];
    setAyahFromKey(first ? ayahKey(first) : "");
    setAyahToKey(last ? ayahKey(last) : "");
  }

  function toggleHalf(halfId: string) {
    setSelectedHalves((prev) =>
      prev.includes(halfId) ? prev.filter((id) => id !== halfId) : [...prev, halfId],
    );
  }

  function selectPage(nextPage: number) {
    setPage(nextPage);
    setSelectedHalves([]);
    if (mode === "ayah") {
      resetAyahRangeForPage(nextPage);
    }
  }

  function selectMode(nextMode: AssignMode) {
    setMode(nextMode);
    setSelectedHalves([]);
    if (nextMode === "ayah") {
      resetAyahRangeForPage(page);
    } else {
      setAyahFromKey("");
      setAyahToKey("");
    }
  }

  async function onSubmit() {
    if (!circleId) {
      toast.error(t("memorization.lessonAssignError"));
      return;
    }

    if (mode === "half") {
      if (selectedHalves.length === 0) {
        toast.error(t("memorization.selectHalfRequired"));
        return;
      }
      try {
        await upsertLesson.mutateAsync({
          circleId,
          halfPageIds: selectedHalves,
          surahFrom: null,
          ayahFrom: null,
          surahTo: null,
          ayahTo: null,
          note: note.trim() || undefined,
        });
        toast.success(t("memorization.lessonAssigned"));
        setOpen(false);
        setSelectedHalves([]);
        setNote("");
      } catch (error) {
        const { message } = toMutationError(error, t);
        toast.error(message || t("memorization.lessonAssignError"));
      }
      return;
    }

    const from = parseAyahKey(ayahFromKey);
    const to = parseAyahKey(ayahToKey);
    if (!from || !to) {
      toast.error(t("memorization.selectAyahRangeRequired"));
      return;
    }
    if (ayahPosition(from.surah, from.ayah) > ayahPosition(to.surah, to.ayah)) {
      toast.error(t("memorization.ayahRangeInvalid"));
      return;
    }
    const onPage = new Set(pageAyahs.map(ayahKey));
    if (!onPage.has(ayahKey(from)) || !onPage.has(ayahKey(to))) {
      toast.error(t("memorization.ayahRangeInvalid"));
      return;
    }

    try {
      await upsertLesson.mutateAsync({
        circleId,
        halfPageIds: [],
        surahFrom: from.surah,
        ayahFrom: from.ayah,
        surahTo: to.surah,
        ayahTo: to.ayah,
        note: note.trim() || undefined,
      });
      toast.success(t("memorization.lessonAssigned"));
      setOpen(false);
      setSelectedHalves([]);
      setNote("");
      resetAyahRangeForPage(page);
    } catch (error) {
      const { message } = toMutationError(error, t);
      toast.error(message || t("memorization.lessonAssignError"));
    }
  }

  return (
    <>
      <Button onClick={() => setOpen(true)}>{t("memorization.assignLesson")}</Button>
      <EntityFormDialog
        open={open}
        onOpenChange={setOpen}
        title={t("memorization.assignLesson")}
        submitLabel={t("actions.save")}
        isPending={upsertLesson.isPending}
        onSubmit={() => void onSubmit()}
      >
        <FieldGroup>
          <Field>
            <FieldLabel>{t("memorization.circle")}</FieldLabel>
            <Select value={circleId} onValueChange={setCircleId}>
              <SelectTrigger>
                <SelectValue placeholder={t("onboarding.selectPlaceholder")} />
              </SelectTrigger>
              <SelectContent>
                {circles.map((circle) => (
                  <SelectItem key={circle.circleId} value={circle.circleId}>
                    {circle.circleName ?? formatShortId(circle.circleId)}
                  </SelectItem>
                ))}
              </SelectContent>
            </Select>
          </Field>
          <Field>
            <FieldLabel>{t("memorization.assignMode")}</FieldLabel>
            <div className="flex gap-2">
              <Button
                type="button"
                variant={mode === "half" ? "default" : "outline"}
                onClick={() => selectMode("half")}
              >
                {t("memorization.assignModeHalf")}
              </Button>
              <Button
                type="button"
                variant={mode === "ayah" ? "default" : "outline"}
                onClick={() => selectMode("ayah")}
              >
                {t("memorization.assignModeAyah")}
              </Button>
            </div>
          </Field>
          <Field>
            <FieldLabel>{t("memorization.juz")}</FieldLabel>
            <Select
              value={String(juz)}
              onValueChange={(value) => {
                const nextJuz = Number(value);
                setJuz(nextJuz);
                const firstPage = getPagesInJuz(nextJuz)[0] ?? 1;
                selectPage(firstPage);
              }}
            >
              <SelectTrigger>
                <SelectValue />
              </SelectTrigger>
              <SelectContent>
                {Array.from({ length: 30 }, (_, i) => i + 1).map((n) => (
                  <SelectItem key={n} value={String(n)}>
                    {getFormalJuzLabel(n, locale)}
                  </SelectItem>
                ))}
              </SelectContent>
            </Select>
          </Field>
          <Field>
            <FieldLabel>{t("memorization.pageLabel", { page: "" }).replace(/\s*$/, "")}</FieldLabel>
            <div className="grid max-h-40 grid-cols-6 gap-1 overflow-y-auto rounded-md border p-2">
              {pagesInJuz.map((p) => (
                <button
                  key={p}
                  type="button"
                  onClick={() => selectPage(p)}
                  className={cn(
                    "rounded px-1 py-0.5 text-sm tabular-nums transition-colors",
                    page === p
                      ? "bg-primary text-primary-foreground"
                      : "hover:bg-muted",
                  )}
                >
                  {p}
                </button>
              ))}
            </div>
          </Field>
          {mode === "half" ? (
            <Field>
              <FieldLabel>{t("memorization.selectHalves")}</FieldLabel>
              <div className="mx-auto flex w-full max-w-[220px] flex-col overflow-hidden rounded-lg border">
                {(["A", "B"] as const).map((half) => {
                  const id = halfPageId(page, half);
                  const selected = selectedHalves.includes(id);
                  return (
                    <button
                      key={half}
                      type="button"
                      onClick={() => toggleHalf(id)}
                      className={cn(
                        "flex min-h-16 flex-1 flex-col items-center justify-center gap-1 px-3 py-4 text-sm transition-colors",
                        half === "A" ? "border-b" : null,
                        selected
                          ? "bg-primary text-primary-foreground"
                          : "bg-muted/40 hover:bg-muted",
                      )}
                    >
                      <span className="font-medium">
                        {half === "A" ? t("memorization.halfA") : t("memorization.halfB")}
                      </span>
                      <span className="text-xs opacity-70">
                        {t("memorization.pageLabel", { page })}
                      </span>
                    </button>
                  );
                })}
              </div>
            </Field>
          ) : (
            <>
              <Field>
                <FieldLabel>{t("memorization.ayahFrom")}</FieldLabel>
                <Select value={ayahFromKey} onValueChange={setAyahFromKey}>
                  <SelectTrigger>
                    <SelectValue placeholder={t("onboarding.selectPlaceholder")} />
                  </SelectTrigger>
                  <SelectContent>
                    {pageAyahs.map((ayah) => {
                      const key = ayahKey(ayah);
                      return (
                        <SelectItem key={key} value={key}>
                          {key}
                        </SelectItem>
                      );
                    })}
                  </SelectContent>
                </Select>
              </Field>
              <Field>
                <FieldLabel>{t("memorization.ayahTo")}</FieldLabel>
                <Select value={ayahToKey} onValueChange={setAyahToKey}>
                  <SelectTrigger>
                    <SelectValue placeholder={t("onboarding.selectPlaceholder")} />
                  </SelectTrigger>
                  <SelectContent>
                    {pageAyahs.map((ayah) => {
                      const key = ayahKey(ayah);
                      return (
                        <SelectItem key={key} value={key}>
                          {key}
                        </SelectItem>
                      );
                    })}
                  </SelectContent>
                </Select>
              </Field>
            </>
          )}
          <Field>
            <FieldLabel>{t("memorization.teacherNotes")}</FieldLabel>
            <Textarea
              rows={3}
              value={note}
              onChange={(event) => setNote(event.target.value)}
            />
          </Field>
        </FieldGroup>
      </EntityFormDialog>
    </>
  );
}
