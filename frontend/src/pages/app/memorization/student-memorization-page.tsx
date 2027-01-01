import { BookOpenIcon } from "lucide-react";
import { useState } from "react";
import { zodResolver } from "@hookform/resolvers/zod";
import { Controller, useForm, useWatch, type Resolver } from "react-hook-form";
import { useTranslation } from "react-i18next";
import { Navigate, useParams, useSearchParams } from "react-router-dom";
import { toast } from "sonner";

import { DataTable } from "@/components/shared/data-table.tsx";
import { EmptyState } from "@/components/shared/empty-state.tsx";
import { EntityFormDialog } from "@/components/shared/entity-form-dialog.tsx";
import { SurahSelect } from "@/components/shared/surah-select.tsx";
import { ErrorState } from "@/components/shared/error-state.tsx";
import { PageHeader } from "@/components/shared/page-header.tsx";
import { Badge } from "@/components/ui/badge.tsx";
import { Button } from "@/components/ui/button.tsx";
import { Field, FieldGroup, FieldLabel } from "@/components/ui/field.tsx";
import { Input } from "@/components/ui/input.tsx";
import {
  Select,
  SelectContent,
  SelectItem,
  SelectTrigger,
  SelectValue,
} from "@/components/ui/select.tsx";
import { Textarea } from "@/components/ui/textarea.tsx";
import { useAuth } from "@/features/auth/hooks/use-auth.ts";
import { useCircle } from "@/features/circles/hooks/use-circles.ts";
import {
  useAllStudentEnrollments,
} from "@/features/enrollments/hooks/use-enrollments.ts";
import { FieldMessage } from "@/features/journey/index.ts";
import {
  isWaiting,
  RecitationCards,
} from "@/features/memorization/components/recitation-cards.tsx";
import {
  useCreateMemorization,
  useCreateMyMemorization,
  useMemorizationByStudent,
  useUpdateMemorization,
} from "@/features/memorization/hooks/use-memorization.ts";
import {
  recitationSelfFormSchema,
  recitationStaffFormSchema,
  toMemorizationCreateRequest,
  type RecitationFormValues,
} from "@/features/memorization/schemas/memorization-create.schema.ts";
import type { MemorizationProgressResponse } from "@/features/memorization/types/index.ts";
import { useWorkspace } from "@/features/workspace/context/workspace-provider.tsx";
import { DEFAULT_LOCALE } from "@/i18n/index.ts";
import {
  applyFieldErrors,
  toMutationError,
} from "@/lib/errors/map-api-error.ts";
import { formatDate, todayLocalIso } from "@/lib/format/dates.ts";
import { formatShortId } from "@/lib/format/ids.ts";
import { usePagination } from "@/lib/hooks/use-pagination.ts";
import { normalizeApiRole } from "@/lib/navigation/app-nav.ts";
import { canManageMemorization } from "@/lib/navigation/role-permissions.ts";
import { surahName } from "@/lib/quran/surahs.ts";
import type { RecitationGrade } from "@/lib/types/api.ts";

const GRADES = [
  "EXCELLENT",
  "VERY_GOOD",
  "GOOD",
  "ACCEPTABLE",
  "POOR",
] as const;

/** An empty number input must stay unset, not become NaN. */
const optionalNumber = (value: unknown) =>
  value === "" || value == null ? undefined : Number(value);

function canAccessStudent(
  role: ReturnType<typeof normalizeApiRole>,
  studentId: string,
  profile: ReturnType<typeof useWorkspace>["profile"],
): boolean {
  if (role === "STUDENT") {
    return profile?.studentId === studentId;
  }
  if (role === "PARENT") {
    return profile?.parentStudentIds?.includes(studentId) ?? false;
  }
  return ["SUPER_ADMIN", "MOSQUE_ADMIN", "TEACHER"].includes(role);
}

function GradeSelect({
  id,
  value,
  onChange,
}: {
  id: string;
  value: RecitationGrade | undefined;
  onChange: (grade: RecitationGrade | undefined) => void;
}) {
  const { t } = useTranslation("app");

  return (
    <Select
      value={value ?? ""}
      onValueChange={(next) => onChange((next || undefined) as RecitationGrade | undefined)}
    >
      <SelectTrigger id={id}>
        <SelectValue placeholder={t("onboarding.selectPlaceholder")} />
      </SelectTrigger>
      <SelectContent>
        {GRADES.map((grade) => (
          <SelectItem key={grade} value={grade}>
            {t(`memorization.grades.${grade}`)}
          </SelectItem>
        ))}
      </SelectContent>
    </Select>
  );
}

export function StudentMemorizationPage() {
  const { t, i18n } = useTranslation(["app", "journey"]);
  const { studentId } = useParams<{ studentId: string }>();
  const [searchParams, setSearchParams] = useSearchParams();
  const { user } = useAuth();
  const { profile } = useWorkspace();
  const { params, setPage } = usePagination();

  const role = user ? normalizeApiRole(user.role) : null;
  const canManage = canManageMemorization(user?.role);
  const isSelf = role === "STUDENT";
  const canLog = canManage || isSelf;

  const [dialogOpen, setDialogOpen] = useState(() => searchParams.get("log") === "1");
  const [grading, setGrading] = useState<MemorizationProgressResponse | null>(null);
  const [grade, setGrade] = useState<RecitationGrade | undefined>();

  const { data, isLoading, isError, refetch } = useMemorizationByStudent(studentId, {
    ...params,
    sort: "sessionDate,desc",
  });
  const enrollments = useAllStudentEnrollments(studentId, canLog);
  const createMemorization = useCreateMemorization();
  const createMine = useCreateMyMemorization();
  const updateMemorization = useUpdateMemorization();

  const enrolledCircles = (enrollments.data?.content ?? []).filter(
    (enrollment) => enrollment.status === "ACTIVE",
  );

  const {
    register,
    control,
    handleSubmit,
    reset,
    setError,
    setValue,
    formState: { errors },
  } = useForm<RecitationFormValues>({
    resolver: zodResolver(
      isSelf ? recitationSelfFormSchema : recitationStaffFormSchema,
    ) as unknown as Resolver<RecitationFormValues>,
    defaultValues: {
      circleId: "",
      surahNumber: 1,
      ayahFrom: 1,
      ayahTo: 1,
      sessionDate: todayLocalIso(),
      teacherNotes: "",
      audioUrl: "",
    },
  });

  const pickedCircle = useWatch({ control, name: "circleId" });
  // With a single circle there is nothing to choose.
  const circleId =
    pickedCircle || (enrolledCircles.length === 1 ? enrolledCircles[0].circleId : "");
  const circle = useCircle(circleId, { enabled: canLog && !!circleId });

  if (!studentId || !role || !canAccessStudent(role, studentId, profile)) {
    return <Navigate to={`/${DEFAULT_LOCALE}/forbidden`} replace />;
  }

  function setOpen(open: boolean) {
    setDialogOpen(open);
    if (!open && searchParams.has("log")) {
      setSearchParams({}, { replace: true });
    }
    if (!open) reset();
  }

  const columns = [
    {
      id: "sessionDate",
      header: t("memorization.sessionDate"),
      cell: (row: MemorizationProgressResponse) =>
        formatDate(row.sessionDate, i18n.language),
    },
    {
      id: "surah",
      header: t("journey:recitation.surahHeader"),
      cell: (row: MemorizationProgressResponse) =>
        t("journey:recitation.surah", { surah: surahName(row.surahNumber, i18n.language) }),
    },
    {
      id: "ayah",
      header: t("journey:recitation.ayahHeader"),
      cell: (row: MemorizationProgressResponse) => (
        <bdi>{`${row.ayahFrom}–${row.ayahTo}`}</bdi>
      ),
    },
    {
      id: "grade",
      header: t("memorization.grade"),
      cell: (row: MemorizationProgressResponse) =>
        isWaiting(row) ? (
          <Badge variant="outline">
            {t(isSelf ? "journey:recitation.waiting" : "journey:recitation.waitingOther")}
          </Badge>
        ) : row.grade ? (
          <Badge variant="secondary">
            {t(`memorization.grades.${row.grade}`)}
          </Badge>
        ) : (
          "—"
        ),
    },
    {
      id: "tajweed",
      header: t("memorization.tajweedScore"),
      cell: (row: MemorizationProgressResponse) =>
        isWaiting(row) ? "—" : (row.tajweedScore ?? "—"),
    },
    ...(canManage && data?.content.some(isWaiting)
      ? [
          {
            id: "actions",
            header: "",
            cell: (row: MemorizationProgressResponse) =>
              isWaiting(row) ? (
                <Button
                  variant="outline"
                  size="sm"
                  onClick={() => {
                    setGrade(undefined);
                    setGrading(row);
                  }}
                >
                  {t("journey:recitation.grade")}
                </Button>
              ) : null,
          },
        ]
      : []),
  ];

  async function onSubmit(values: RecitationFormValues) {
    const teacherId = (!isSelf && profile?.teacherId) || circle.data?.teacherId;
    if (!teacherId) {
      toast.error(t("journey:validation.teacher"));
      return;
    }
    const body = toMemorizationCreateRequest({
      ...values,
      studentId: studentId!,
      teacherId,
    });
    try {
      await (isSelf ? createMine : createMemorization).mutateAsync(body);
      toast.success(t(isSelf ? "journey:recitation.saved" : "memorization.saved"));
      setOpen(false);
    } catch (error) {
      const { message, fieldErrors } = toMutationError(error, t);
      if (fieldErrors) {
        applyFieldErrors(fieldErrors, setError, t);
      }
      toast.error(message || t("memorization.saveError"));
    }
  }

  function submit() {
    // The only circle is preselected without the user touching the field.
    if (!pickedCircle && circleId) {
      setValue("circleId", circleId);
    }
    void handleSubmit(onSubmit)();
  }

  async function saveGrade() {
    if (!grading || !grade) {
      toast.error(t("journey:validation.grade"));
      return;
    }
    try {
      await updateMemorization.mutateAsync({ id: grading.id, body: { grade } });
      toast.success(t("journey:recitation.graded"));
      setGrading(null);
    } catch (error) {
      toast.error(toMutationError(error, t).message || t("memorization.saveError"));
    }
  }

  const logLabel = isSelf ? t("journey:recitation.log") : t("memorization.create");
  const noCircle = isSelf && enrollments.isSuccess && enrolledCircles.length === 0;

  return (
    <div className="flex flex-col gap-6">
      <PageHeader
        title={t("memorization.title")}
        description={t(
          isSelf ? "journey:recitation.ownDescription" : "memorization.description",
        )}
        actions={
          canLog && !noCircle ? (
            <Button onClick={() => setOpen(true)}>{logLabel}</Button>
          ) : null
        }
      />

      {noCircle ? (
        <p className="rounded-xl border border-border bg-muted px-4 py-3 text-sm">
          {t("journey:recitation.noCircle")}
        </p>
      ) : null}

      {isError ? (
        <ErrorState onRetry={() => void refetch()} />
      ) : !isLoading && (data?.content ?? []).length === 0 ? (
        <EmptyState
          icon={<BookOpenIcon />}
          title={t("journey:recitation.emptyTitle")}
          description={t(
            isSelf
              ? "journey:recitation.emptyStudent"
              : "journey:recitation.emptyOther",
          )}
          actionLabel={canLog && !noCircle ? logLabel : undefined}
          onAction={canLog && !noCircle ? () => setOpen(true) : undefined}
        />
      ) : canManage || isLoading ? (
        <DataTable
          columns={columns}
          data={data}
          isLoading={isLoading}
          onPageChange={setPage}
        />
      ) : (
        data && <RecitationCards data={data} isSelf={isSelf} onPageChange={setPage} />
      )}

      <EntityFormDialog
        open={dialogOpen && canLog && !noCircle}
        onOpenChange={setOpen}
        title={isSelf ? t("journey:recitation.logTitle") : t("memorization.create")}
        description={isSelf ? t("journey:recitation.logHint") : undefined}
        submitLabel={t("actions.save")}
        isPending={createMemorization.isPending || createMine.isPending}
        onSubmit={submit}
      >
        <form className="flex flex-col gap-4" onSubmit={(event) => event.preventDefault()}>
          <FieldGroup>
            <Field data-invalid={!!errors.circleId}>
              <FieldLabel htmlFor="recitation-circle">{t("memorization.circle")}</FieldLabel>
              <Controller
                control={control}
                name="circleId"
                render={({ field }) => (
                  <Select value={circleId} onValueChange={field.onChange}>
                    <SelectTrigger id="recitation-circle">
                      <SelectValue placeholder={t("onboarding.selectPlaceholder")} />
                    </SelectTrigger>
                    <SelectContent>
                      {enrolledCircles.map((enrollment) => (
                        <SelectItem key={enrollment.circleId} value={enrollment.circleId}>
                          {enrollment.circleName ?? formatShortId(enrollment.circleId)}
                        </SelectItem>
                      ))}
                    </SelectContent>
                  </Select>
                )}
              />
              <FieldMessage message={errors.circleId?.message} />
            </Field>
            <Field data-invalid={!!errors.sessionDate}>
              <FieldLabel htmlFor="session-date">{t("memorization.sessionDate")}</FieldLabel>
              <Input id="session-date" type="date" {...register("sessionDate")} />
              <FieldMessage message={errors.sessionDate?.message} />
            </Field>
            <div className="grid gap-4 sm:grid-cols-3">
              <Field data-invalid={!!errors.surahNumber}>
                <FieldLabel htmlFor="surah">{t("memorization.surah")}</FieldLabel>
                <Controller
                  control={control}
                  name="surahNumber"
                  render={({ field }) => (
                    <SurahSelect id="surah" value={field.value} onChange={field.onChange} />
                  )}
                />
                <FieldMessage message={errors.surahNumber?.message} />
              </Field>
              <Field data-invalid={!!errors.ayahFrom}>
                <FieldLabel htmlFor="ayah-from">{t("memorization.ayahFrom")}</FieldLabel>
                <Input
                  id="ayah-from"
                  type="number"
                  min={1}
                  {...register("ayahFrom", { valueAsNumber: true })}
                />
                <FieldMessage message={errors.ayahFrom?.message} />
              </Field>
              <Field data-invalid={!!errors.ayahTo}>
                <FieldLabel htmlFor="ayah-to">{t("memorization.ayahTo")}</FieldLabel>
                <Input
                  id="ayah-to"
                  type="number"
                  min={1}
                  aria-invalid={!!errors.ayahTo}
                  {...register("ayahTo", { valueAsNumber: true })}
                />
                <FieldMessage message={errors.ayahTo?.message} />
              </Field>
            </div>
            {isSelf ? null : (
              <>
                <Field data-invalid={!!errors.grade}>
                  <FieldLabel htmlFor="grade">{t("memorization.grade")}</FieldLabel>
                  <Controller
                    control={control}
                    name="grade"
                    render={({ field }) => (
                      <GradeSelect id="grade" value={field.value} onChange={field.onChange} />
                    )}
                  />
                  <FieldMessage message={errors.grade?.message} />
                </Field>
                <Field data-invalid={!!errors.tajweedScore}>
                  <FieldLabel htmlFor="tajweed">{t("memorization.tajweedScore")}</FieldLabel>
                  <Input
                    id="tajweed"
                    type="number"
                    min={0}
                    max={100}
                    {...register("tajweedScore", { setValueAs: optionalNumber })}
                  />
                  <FieldMessage message={errors.tajweedScore?.message} />
                </Field>
                <Field data-invalid={!!errors.teacherNotes}>
                  <FieldLabel htmlFor="notes">{t("memorization.teacherNotes")}</FieldLabel>
                  <Textarea id="notes" rows={3} {...register("teacherNotes")} />
                  <FieldMessage message={errors.teacherNotes?.message} />
                </Field>
              </>
            )}
          </FieldGroup>
        </form>
      </EntityFormDialog>

      <EntityFormDialog
        open={!!grading}
        onOpenChange={(open) => !open && setGrading(null)}
        title={t("journey:recitation.gradeTitle")}
        description={
          grading
            ? `${t("journey:recitation.surah", {
                surah: surahName(grading.surahNumber, i18n.language),
              })} · ${t(
                "journey:recitation.ayahs",
                { from: grading.ayahFrom, to: grading.ayahTo },
              )}`
            : undefined
        }
        submitLabel={t("actions.save")}
        isPending={updateMemorization.isPending}
        onSubmit={() => void saveGrade()}
      >
        <Field>
          <FieldLabel htmlFor="review-grade">{t("memorization.grade")}</FieldLabel>
          <GradeSelect id="review-grade" value={grade} onChange={setGrade} />
        </Field>
      </EntityFormDialog>
    </div>
  );
}
