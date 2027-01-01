import { useId, useMemo, useState } from "react";
import { zodResolver } from "@hookform/resolvers/zod";
import { AwardIcon } from "lucide-react";
import { Controller, useForm } from "react-hook-form";
import { useTranslation } from "react-i18next";
import { toast } from "sonner";
import { useQueries } from "@tanstack/react-query";

import type { PageResponse } from "@/lib/types/api.ts";
import { EmptyState } from "@/components/shared/empty-state.tsx";
import { ErrorState } from "@/components/shared/error-state.tsx";
import { SectionCard } from "@/components/shared/section-card.tsx";
import { EntityFormDialog } from "@/components/shared/entity-form-dialog.tsx";
import { PageHeader } from "@/components/shared/page-header.tsx";
import { Badge } from "@/components/ui/badge.tsx";
import { Button } from "@/components/ui/button.tsx";
import { Card } from "@/components/ui/card.tsx";
import { Field, FieldGroup, FieldLabel } from "@/components/ui/field.tsx";
import { Input } from "@/components/ui/input.tsx";
import {
  Select,
  SelectContent,
  SelectItem,
  SelectTrigger,
  SelectValue,
} from "@/components/ui/select.tsx";
import { Skeleton } from "@/components/ui/skeleton.tsx";
import { Textarea } from "@/components/ui/textarea.tsx";
import {
  useAchievementsByMosque,
  useAchievementsByStudent,
  useCreateAchievement,
} from "@/features/achievements/hooks/use-achievements.ts";
import { achievementKeys } from "@/features/achievements/hooks/achievement-keys";
import { achievementsApi } from "@/features/achievements/api/achievements-api";
import type { AchievementResponse } from "@/features/achievements/types/index.ts";
import {
  achievementCreateSchema,
  toAchievementCreateRequest,
  type AchievementCreateFormValues,
} from "@/features/achievements/schemas/achievement-create.schema.ts";
import { useAuth } from "@/features/auth/hooks/use-auth.ts";
import {
  useAllMosques,
} from "@/features/mosques/hooks/use-mosques.ts";
import { useAllStudents } from "@/features/students/hooks/use-students.ts";
import { BadgeArt, BadgeGrid, FieldMessage, useJourney } from "@/features/journey/index.ts";
import { useWorkspace } from "@/features/workspace/context/workspace-provider.tsx";
import {
  applyFieldErrors,
  toMutationError,
} from "@/lib/errors/map-api-error.ts";
import { usePagination } from "@/lib/hooks/use-pagination.ts";
import { normalizeApiRole } from "@/lib/navigation/app-nav.ts";
import { canManageAchievements } from "@/lib/navigation/role-permissions.ts";
import { formatShortId } from "@/lib/format/ids.ts";
import { formatDate, todayLocalIso } from "@/lib/format/dates.ts";

const ACHIEVEMENT_TYPES = [
  "MEMORIZATION",
  "ATTENDANCE",
  "RECITATION",
  "COMPETITION",
  "MILESTONE",
] as const;

export function AchievementsPage() {
  const mosquePickerId = useId();
  const { t, i18n } = useTranslation(["app", "journey"]);
  const { user } = useAuth();
  const { mosqueId, profile } = useWorkspace();
  const { params } = usePagination(24);
  const [dialogOpen, setDialogOpen] = useState(false);
  const [selectedMosqueId, setSelectedMosqueId] = useState<string>("");

  const role = user ? normalizeApiRole(user.role) : null;
  const isStudent = role === "STUDENT";
  const isParent = role === "PARENT";
  const canManage = canManageAchievements(user?.role);

  const effectiveMosqueId =
    role === "SUPER_ADMIN" ? selectedMosqueId || mosqueId : mosqueId;

  const { data: mosquesPage } = useAllMosques();
  const { data: studentsPage } = useAllStudents(canManage);

  const parentStudentIds = isParent ? (profile?.parentStudentIds ?? []) : [];

  const journey = useJourney(
    isStudent ? (profile?.studentId ?? undefined) : undefined,
  );

  const childQueries = useQueries({
    queries: parentStudentIds.map((studentId) => ({
      queryKey: achievementKeys.student(studentId, params),
      queryFn: () => achievementsApi.listByStudent(studentId, params),
      enabled: !!studentId,
    })),
  });

  const parentData = useMemo((): PageResponse<AchievementResponse> | undefined => {
    if (!isParent || !parentStudentIds.length) return undefined;
    const seen = new Set<string>();
    const items = childQueries
      .flatMap((q) => q.data?.content ?? [])
      .filter((a) => {
        if (seen.has(a.id)) return false;
        seen.add(a.id);
        return true;
      });
    return items.length > 0
      ? {
          content: items,
          totalElements: items.length,
          totalPages: 1,
          pageNumber: 0,
          pageSize: items.length,
          last: true,
        }
      : undefined;
  }, [childQueries, isParent, parentStudentIds]);

  const showMosqueAchievements = !isStudent && !isParent;

  const studentQuery = useAchievementsByStudent(
    isStudent ? (profile?.studentId ?? undefined) : undefined,
    params,
  );
  const mosqueQuery = useAchievementsByMosque(
    showMosqueAchievements ? (effectiveMosqueId ?? undefined) : undefined,
    params,
  );

  const createAchievement = useCreateAchievement();

  const activeQuery = isStudent ? studentQuery : mosqueQuery;
  const achievements = isParent ? parentData : activeQuery.data;
  const isLoading = isParent
    ? childQueries.some((q) => q.isLoading)
    : activeQuery.isLoading;
  const isError = isParent
    ? childQueries.some((q) => q.isError)
    : activeQuery.isError;

  function retry() {
    if (isParent) {
      childQueries.filter((q) => q.isError).forEach((q) => void q.refetch());
    } else {
      void activeQuery.refetch();
    }
  }

  const mosqueStudents = useMemo(
    () =>
      (studentsPage?.content ?? []).filter(
        (student) =>
          !effectiveMosqueId || student.mosqueId === effectiveMosqueId,
      ),
    [effectiveMosqueId, studentsPage?.content],
  );

  const {
    register,
    control,
    handleSubmit,
    reset,
    setError,
    formState: { errors },
  } = useForm<AchievementCreateFormValues>({
    resolver: zodResolver(achievementCreateSchema),
    defaultValues: {
      studentId: "",
      mosqueId: effectiveMosqueId ?? "",
      type: "MILESTONE",
      title: "",
      description: "",
      badgeUrl: "",
      awardedDate: todayLocalIso(),
    },
  });

  function openDialog() {
    reset({
      studentId: "",
      mosqueId: effectiveMosqueId ?? "",
      type: "MILESTONE",
      title: "",
      description: "",
      badgeUrl: "",
      awardedDate: todayLocalIso(),
    });
    setDialogOpen(true);
  }

  async function onSubmit(values: AchievementCreateFormValues) {
    if (!effectiveMosqueId) {
      toast.error(t("achievements.selectMosque"));
      return;
    }

    try {
      await createAchievement.mutateAsync(
        toAchievementCreateRequest({
          ...values,
          mosqueId: effectiveMosqueId,
        }),
      );
      toast.success(t("achievements.saved"));
      setDialogOpen(false);
      reset();
    } catch (error) {
      const { message, fieldErrors } = toMutationError(error, t);
      if (fieldErrors) {
        applyFieldErrors(fieldErrors, setError, t);
      }
      toast.error(message || t("achievements.saveError"));
    }
  }

  const showMosquePicker = role === "SUPER_ADMIN" && !mosqueId;

  return (
    <div className="flex flex-col gap-6">
      <PageHeader
        title={t("achievements.title")}
        description={t(
          isStudent ? "journey:awards.ownDescription" : "achievements.description",
        )}
        actions={
          canManage && effectiveMosqueId ? (
            <Button onClick={openDialog}>
              {t("achievements.create")}
            </Button>
          ) : null
        }
      />

      {showMosquePicker ? (
        <FieldGroup className="max-w-sm">
          <Field>
            <FieldLabel htmlFor={mosquePickerId}>{t("onboarding.mosque")}</FieldLabel>
            <Select value={selectedMosqueId} onValueChange={setSelectedMosqueId}>
              <SelectTrigger id={mosquePickerId}>
                <SelectValue placeholder={t("onboarding.selectPlaceholder")} />
              </SelectTrigger>
              <SelectContent>
                {(mosquesPage?.content ?? []).map((mosque) => (
                  <SelectItem key={mosque.id} value={mosque.id}>
                    {mosque.name}
                  </SelectItem>
                ))}
              </SelectContent>
            </Select>
          </Field>
        </FieldGroup>
      ) : null}

      {isStudent ? (
        <SectionCard title={t("journey:badges.title")}>
          {journey.isError ? (
            <ErrorState onRetry={() => void journey.refetch()} />
          ) : journey.data ? (
            <BadgeGrid badges={journey.data.badges} />
          ) : (
            <Skeleton className="h-64 w-full" />
          )}
        </SectionCard>
      ) : null}

      <section className="flex flex-col gap-3">
        <h2 className="text-xl">
          {t(isStudent ? "journey:awards.title" : "journey:awards.listTitle")}
        </h2>
        {!isStudent && !isParent && !effectiveMosqueId ? (
          <EmptyState
            title={t("achievements.title")}
            description={t("achievements.selectMosque")}
            icon={<AwardIcon />}
          />
        ) : isError ? (
          <ErrorState onRetry={retry} />
        ) : isLoading ? (
          <div className="grid gap-4 sm:grid-cols-2 lg:grid-cols-3">
            {Array.from({ length: 3 }).map((_, index) => (
              <Skeleton key={index} className="h-32 w-full" />
            ))}
          </div>
        ) : (achievements?.content ?? []).length === 0 ? (
          <EmptyState
            title={t("journey:awards.emptyTitle")}
            description={t(
              isStudent ? "journey:awards.emptyStudent" : "journey:awards.emptyOther",
            )}
            icon={<AwardIcon />}
            actionLabel={canManage ? t("achievements.create") : undefined}
            onAction={canManage ? openDialog : undefined}
          />
        ) : (
          <ul className="grid gap-4 sm:grid-cols-2 lg:grid-cols-3">
            {(achievements?.content ?? []).map((achievement) => (
              <li key={achievement.id} className="min-w-0">
                <Card className="h-full flex-row items-start gap-3 p-4">
                  {achievement.badgeUrl ? (
                    <img
                      src={achievement.badgeUrl}
                      alt=""
                      className="size-14 shrink-0 rounded-full object-cover"
                    />
                  ) : (
                    <BadgeArt
                      code={`AWARD_${achievement.type}`}
                      earned
                      progress={1}
                      size={56}
                    />
                  )}
                  <div className="flex min-w-0 flex-1 flex-col items-start gap-1">
                    <h3 className="text-lg leading-snug wrap-break-word">
                      <bdi>{achievement.title}</bdi>
                    </h3>
                    {!isStudent && achievement.studentName ? (
                      <p className="text-sm font-medium wrap-break-word">
                        <bdi>{achievement.studentName}</bdi>
                      </p>
                    ) : null}
                    {achievement.description ? (
                      <p className="line-clamp-3 text-sm">
                        <bdi>{achievement.description}</bdi>
                      </p>
                    ) : null}
                    {achievement.awardedDate ? (
                      <p className="text-sm text-muted-foreground">
                        {t("journey:awards.awarded", {
                          date: formatDate(achievement.awardedDate, i18n.language),
                        })}
                      </p>
                    ) : null}
                    <Badge variant="secondary">
                      {t(`achievements.types.${achievement.type}`)}
                    </Badge>
                  </div>
                </Card>
              </li>
            ))}
          </ul>
        )}
      </section>

      <EntityFormDialog
        open={dialogOpen}
        onOpenChange={setDialogOpen}
        title={t("achievements.create")}
        submitLabel={t("actions.save")}
        isPending={createAchievement.isPending}
        onSubmit={() => void handleSubmit(onSubmit)()}
      >
        <form className="flex flex-col gap-4" onSubmit={(event) => event.preventDefault()}>
          <FieldGroup>
            <Field data-invalid={!!errors.studentId}>
              <FieldLabel htmlFor="achievement-student">{t("achievements.student")}</FieldLabel>
              <Controller
                control={control}
                name="studentId"
                render={({ field }) => (
                  <Select value={field.value} onValueChange={field.onChange}>
                    <SelectTrigger id="achievement-student">
                      <SelectValue placeholder={t("onboarding.selectPlaceholder")} />
                    </SelectTrigger>
                    <SelectContent>
                      {mosqueStudents.map((student) => (
                        <SelectItem key={student.id} value={student.id}>
                          {student.fullName ?? formatShortId(student.id)}
                        </SelectItem>
                      ))}
                    </SelectContent>
                  </Select>
                )}
              />
              <FieldMessage message={errors.studentId?.message} />
            </Field>
            <Field data-invalid={!!errors.type}>
              <FieldLabel htmlFor="achievement-type">{t("achievements.type")}</FieldLabel>
              <Controller
                control={control}
                name="type"
                render={({ field }) => (
                  <Select value={field.value} onValueChange={field.onChange}>
                    <SelectTrigger id="achievement-type">
                      <SelectValue />
                    </SelectTrigger>
                    <SelectContent>
                      {ACHIEVEMENT_TYPES.map((type) => (
                        <SelectItem key={type} value={type}>
                          {t(`achievements.types.${type}`)}
                        </SelectItem>
                      ))}
                    </SelectContent>
                  </Select>
                )}
              />
            </Field>
            <Field data-invalid={!!errors.title}>
              <FieldLabel htmlFor="achievement-title">{t("journey:awards.titleLabel")}</FieldLabel>
              <Input id="achievement-title" {...register("title")} />
              <FieldMessage message={errors.title?.message} />
            </Field>
            <Field>
              <FieldLabel htmlFor="achievement-description">
                {t("journey:awards.descriptionLabel")}
              </FieldLabel>
              <Textarea id="achievement-description" rows={3} {...register("description")} />
              <FieldMessage message={errors.description?.message} />
            </Field>
            <Field>
              <FieldLabel htmlFor="awarded-date">{t("achievements.awardedDate")}</FieldLabel>
              <Input
                id="awarded-date"
                type="date"
                {...register("awardedDate", { setValueAs: (v) => v || undefined })}
              />
              <FieldMessage message={errors.awardedDate?.message} />
            </Field>
          </FieldGroup>
        </form>
      </EntityFormDialog>
    </div>
  );
}

