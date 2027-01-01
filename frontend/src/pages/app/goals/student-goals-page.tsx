import { TargetIcon } from "lucide-react";
import { useMemo, useState } from "react";
import { zodResolver } from "@hookform/resolvers/zod";
import { Controller, useForm } from "react-hook-form";
import { useTranslation } from "react-i18next";
import { Navigate, useParams } from "react-router-dom";
import { toast } from "sonner";

import { DataTable } from "@/components/shared/data-table.tsx";
import { EmptyState } from "@/components/shared/empty-state.tsx";
import { SurahSelect } from "@/components/shared/surah-select.tsx";
import { EntityFormDialog } from "@/components/shared/entity-form-dialog.tsx";
import { ErrorState } from "@/components/shared/error-state.tsx";
import { PageHeader } from "@/components/shared/page-header.tsx";
import { Button } from "@/components/ui/button.tsx";
import { Field, FieldGroup, FieldLabel } from "@/components/ui/field.tsx";
import { Input } from "@/components/ui/input.tsx";
import { Skeleton } from "@/components/ui/skeleton.tsx";
import {
  Select,
  SelectContent,
  SelectItem,
  SelectTrigger,
  SelectValue,
} from "@/components/ui/select.tsx";
import { useAuth } from "@/features/auth/hooks/use-auth.ts";
import {
  useAllStudentEnrollments,
} from "@/features/enrollments/hooks/use-enrollments.ts";
import {
  useCreateGoal,
  useGoalsByStudent,
  useUpdateGoal,
} from "@/features/goals/hooks/use-goals.ts";
import { GoalCards } from "@/features/goals/components/goal-cards.tsx";
import {
  goalCreateSchema,
  toGoalCreateRequest,
  type GoalCreateFormValues,
} from "@/features/goals/schemas/goal-create.schema.ts";
import type { GoalResponse } from "@/features/goals/types/index.ts";
import { FieldMessage } from "@/features/journey/index.ts";
import { useWorkspace } from "@/features/workspace/context/workspace-provider.tsx";
import { DEFAULT_LOCALE } from "@/i18n/index.ts";
import {
  applyFieldErrors,
  toMutationError,
} from "@/lib/errors/map-api-error.ts";
import { formatDate, todayLocalIso } from "@/lib/format/dates.ts";
import { formatShortId } from "@/lib/format/ids.ts";
import { usePagination } from "@/lib/hooks/use-pagination.ts";
import { surahName } from "@/lib/quran/surahs.ts";
import { normalizeApiRole } from "@/lib/navigation/app-nav.ts";
import { canManageGoals } from "@/lib/navigation/role-permissions.ts";
import type { GoalStatus } from "@/lib/types/api.ts";

const GOAL_STATUSES: GoalStatus[] = [
  "IN_PROGRESS",
  "COMPLETED",
  "OVERDUE",
  "CANCELLED",
];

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

/** An empty number input must stay unset, not become NaN. */
const optionalNumber = (value: unknown) =>
  value === "" || value == null ? undefined : Number(value);

export function StudentGoalsPage() {
  const { t, i18n } = useTranslation(["app", "journey"]);
  const { studentId } = useParams<{ studentId: string }>();
  const { user } = useAuth();
  const { profile } = useWorkspace();
  const { params, setPage } = usePagination();
  const [dialogOpen, setDialogOpen] = useState(false);

  const role = user ? normalizeApiRole(user.role) : null;
  const canManage = canManageGoals(user?.role);

  const { data, isLoading, isError, refetch } = useGoalsByStudent(studentId, params);
  const { data: enrollmentsPage } = useAllStudentEnrollments(studentId, canManage);
  const createGoal = useCreateGoal();
  const updateGoal = useUpdateGoal();

  const enrolledCircles = useMemo(
    () =>
      (enrollmentsPage?.content ?? [])
        .filter((enrollment) => enrollment.status === "ACTIVE")
        .map((enrollment) => ({
          circleId: enrollment.circleId,
          circleName: enrollment.circleName,
        })),
    [enrollmentsPage?.content],
  );

  const {
    register,
    control,
    handleSubmit,
    reset,
    setError,
    formState: { errors },
  } = useForm<GoalCreateFormValues>({
    resolver: zodResolver(goalCreateSchema),
    defaultValues: {
      studentId: studentId ?? "",
      circleId: enrolledCircles[0]?.circleId ?? "",
      title: "",
      targetSurah: undefined,
      targetJuz: undefined,
      status: "IN_PROGRESS",
      dueDate: undefined,
    },
  });

  if (!studentId || !role || !canAccessStudent(role, studentId, profile)) {
    return <Navigate to={`/${DEFAULT_LOCALE}/forbidden`} replace />;
  }

  async function handleStatusChange(goalId: string, status: GoalStatus) {
    try {
      await updateGoal.mutateAsync({
        id: goalId,
        body: {
          status,
          ...(status === "COMPLETED"
            ? { completedDate: todayLocalIso() }
            : {}),
        },
      });
      toast.success(t("goals.updated"));
    } catch (error) {
      const { message } = toMutationError(error, t);
      toast.error(message || t("goals.saveError"));
    }
  }

  const columns = [
    {
      id: "title",
      header: t("goals.goalTitle"),
      cell: (row: GoalResponse) => (
        <span className="font-medium">{row.title}</span>
      ),
    },
    {
      id: "targets",
      header: t("goals.targetSurah"),
      cell: (row: GoalResponse) => {
        const parts: string[] = [];
        if (row.targetSurah)
          parts.push(
            t("journey:goals.surah", { surah: surahName(row.targetSurah, i18n.language) }),
          );
        if (row.targetJuz) parts.push(t("journey:goals.juz", { number: row.targetJuz }));
        return parts.length > 0 ? parts.join(" · ") : "—";
      },
    },
    {
      id: "dueDate",
      header: t("goals.dueDate"),
      cell: (row: GoalResponse) =>
        row.dueDate ? formatDate(row.dueDate, i18n.language) : "—",
    },
    {
      id: "status",
      header: t("goals.status"),
      cell: (row: GoalResponse) => (
          <Select
            value={row.status ?? "IN_PROGRESS"}
            onValueChange={(value) =>
              void handleStatusChange(row.id, value as GoalStatus)
            }
          >
            <SelectTrigger
              className="w-40"
              aria-label={t("journey:goals.statusOf", { title: row.title })}
            >
              <SelectValue />
            </SelectTrigger>
            <SelectContent>
              {GOAL_STATUSES.map((status) => (
                <SelectItem key={status} value={status}>
                  {t(`goals.statuses.${status}`)}
                </SelectItem>
              ))}
            </SelectContent>
          </Select>
      ),
    },
  ];

  function openDialog() {
    reset({
      studentId,
      circleId: enrolledCircles[0]?.circleId ?? "",
      title: "",
      status: "IN_PROGRESS",
    });
    setDialogOpen(true);
  }

  async function onSubmit(values: GoalCreateFormValues) {
    try {
      await createGoal.mutateAsync(
        toGoalCreateRequest({ ...values, studentId: studentId! }),
      );
      toast.success(t("goals.saved"));
      setDialogOpen(false);
      reset();
    } catch (error) {
      const { message, fieldErrors } = toMutationError(error, t);
      if (fieldErrors) {
        applyFieldErrors(fieldErrors, setError, t);
      }
      toast.error(message || t("goals.saveError"));
    }
  }

  return (
    <div className="flex flex-col gap-6">
      <PageHeader
        title={t("goals.title")}
        description={t(
          role === "STUDENT" ? "journey:goals.ownDescription" : "goals.description",
        )}
        actions={
          canManage ? (
            <Button onClick={openDialog}>{t("goals.create")}</Button>
          ) : null
        }
      />

      {isError ? (
        <ErrorState onRetry={() => void refetch()} />
      ) : isLoading ? (
        <div className="flex flex-col gap-3">
          <Skeleton className="h-24 w-full" />
          <Skeleton className="h-24 w-full" />
        </div>
      ) : (data?.content ?? []).length === 0 ? (
        <EmptyState
          icon={<TargetIcon />}
          title={t("journey:goals.emptyTitle")}
          description={t(
            role === "STUDENT"
              ? "journey:goals.emptyStudent"
              : "journey:goals.emptyOther",
          )}
          actionLabel={canManage ? t("goals.create") : undefined}
          onAction={canManage ? openDialog : undefined}
        />
      ) : canManage ? (
        <DataTable columns={columns} data={data} onPageChange={setPage} />
      ) : (
        <GoalCards goals={data?.content ?? []} />
      )}

      <EntityFormDialog
        open={dialogOpen}
        onOpenChange={setDialogOpen}
        title={t("goals.create")}
        submitLabel={t("actions.save")}
        isPending={createGoal.isPending}
        onSubmit={() => void handleSubmit(onSubmit)()}
      >
        <form className="flex flex-col gap-4" onSubmit={(event) => event.preventDefault()}>
          <FieldGroup>
            <Field data-invalid={!!errors.title}>
              <FieldLabel htmlFor="goal-title">{t("goals.goalTitle")}</FieldLabel>
              <Input id="goal-title" aria-invalid={!!errors.title} {...register("title")} />
              <FieldMessage message={errors.title?.message} />
            </Field>
            <Field data-invalid={!!errors.circleId}>
              <FieldLabel htmlFor="goal-circle">{t("goals.circle")}</FieldLabel>
              <Controller
                control={control}
                name="circleId"
                render={({ field }) => (
                  <Select value={field.value} onValueChange={field.onChange}>
                    <SelectTrigger id="goal-circle">
                      <SelectValue placeholder={t("onboarding.selectPlaceholder")} />
                    </SelectTrigger>
                    <SelectContent>
                      {enrolledCircles.map((circle) => (
                        <SelectItem key={circle.circleId} value={circle.circleId}>
                          {circle.circleName ?? formatShortId(circle.circleId)}
                        </SelectItem>
                      ))}
                    </SelectContent>
                  </Select>
                )}
              />
              <FieldMessage message={errors.circleId?.message} />
            </Field>
            <div className="grid gap-4 sm:grid-cols-2">
              <Field data-invalid={!!errors.targetSurah}>
                <FieldLabel htmlFor="target-surah">{t("goals.targetSurah")}</FieldLabel>
                <Controller
                  control={control}
                  name="targetSurah"
                  render={({ field }) => (
                    <SurahSelect
                      id="target-surah"
                      value={field.value}
                      onChange={field.onChange}
                      emptyLabel={t("journey:goals.noSurah")}
                    />
                  )}
                />
                <FieldMessage message={errors.targetSurah?.message} />
              </Field>
              <Field data-invalid={!!errors.targetJuz}>
                <FieldLabel htmlFor="target-juz">{t("goals.targetJuz")}</FieldLabel>
                <Input
                  id="target-juz"
                  type="number"
                  min={1}
                  max={30}
                  {...register("targetJuz", { setValueAs: optionalNumber })}
                />
                <FieldMessage message={errors.targetJuz?.message} />
              </Field>
            </div>
            <Field>
              <FieldLabel htmlFor="due-date">{t("goals.dueDate")}</FieldLabel>
              <Input
                id="due-date"
                type="date"
                {...register("dueDate", { setValueAs: (v) => v || undefined })}
              />
              <FieldMessage message={errors.dueDate?.message} />
            </Field>
          </FieldGroup>
        </form>
      </EntityFormDialog>
    </div>
  );
}
