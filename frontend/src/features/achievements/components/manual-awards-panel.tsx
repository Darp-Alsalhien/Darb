import { useState } from "react";
import { zodResolver } from "@hookform/resolvers/zod";
import { AwardIcon } from "lucide-react";
import { Controller, useForm } from "react-hook-form";
import { useTranslation } from "react-i18next";
import { toast } from "sonner";

import { EmptyState } from "@/components/shared/empty-state.tsx";
import { EntityFormDialog } from "@/components/shared/entity-form-dialog.tsx";
import { Badge } from "@/components/ui/badge.tsx";
import { Button } from "@/components/ui/button.tsx";
import { Card, CardContent, CardHeader, CardTitle } from "@/components/ui/card.tsx";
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
  useAchievementsByStudent,
  useCreateAchievement,
} from "@/features/achievements/hooks/use-achievements.ts";
import {
  achievementCreateSchema,
  toAchievementCreateRequest,
  type AchievementCreateFormValues,
} from "@/features/achievements/schemas/achievement-create.schema.ts";
import { useAuth } from "@/features/auth/hooks/use-auth.ts";
import {
  applyFieldErrors,
  toMutationError,
} from "@/lib/errors/map-api-error.ts";
import { usePagination } from "@/lib/hooks/use-pagination.ts";
import { canManageAchievements } from "@/lib/navigation/role-permissions.ts";

const ACHIEVEMENT_TYPES = [
  "MEMORIZATION",
  "ATTENDANCE",
  "RECITATION",
  "COMPETITION",
  "MILESTONE",
] as const;

function todayLocalDate(): string {
  return new Date().toISOString().slice(0, 10);
}

type ManualAwardsPanelProps = {
  studentId: string;
  mosqueId: string;
};

export function ManualAwardsPanel({
  studentId,
  mosqueId,
}: ManualAwardsPanelProps) {
  const { t } = useTranslation("app");
  const { user } = useAuth();
  const { params } = usePagination(24);
  const [dialogOpen, setDialogOpen] = useState(false);

  const canManage = canManageAchievements(user?.role);
  const { data, isLoading } = useAchievementsByStudent(studentId, params);
  const createAchievement = useCreateAchievement();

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
      studentId,
      mosqueId,
      type: "MILESTONE",
      title: "",
      description: "",
      badgeUrl: "",
      awardedDate: todayLocalDate(),
    },
  });

  async function onSubmit(values: AchievementCreateFormValues) {
    try {
      await createAchievement.mutateAsync(
        toAchievementCreateRequest({
          ...values,
          studentId,
          mosqueId,
        }),
      );
      toast.success(t("achievements.saved"));
      setDialogOpen(false);
      reset({
        studentId,
        mosqueId,
        type: "MILESTONE",
        title: "",
        description: "",
        badgeUrl: "",
        awardedDate: todayLocalDate(),
      });
    } catch (error) {
      const { message, fieldErrors } = toMutationError(error, t);
      if (fieldErrors) {
        applyFieldErrors(fieldErrors, setError, t);
      }
      toast.error(message || t("achievements.saveError"));
    }
  }

  const awards = data?.content ?? [];

  return (
    <section className="flex flex-col gap-4">
      <div className="flex flex-wrap items-center justify-between gap-2">
        <h3 className="font-serif text-lg font-semibold">
          {t("achievements.manualAwards")}
        </h3>
        {canManage ? (
          <Button size="sm" onClick={() => setDialogOpen(true)}>
            {t("achievements.create")}
          </Button>
        ) : null}
      </div>

      {isLoading ? (
        <div className="grid gap-4 sm:grid-cols-2">
          {Array.from({ length: 4 }).map((_, index) => (
            <Skeleton key={index} className="h-36 w-full" />
          ))}
        </div>
      ) : awards.length === 0 ? (
        <EmptyState
          title={t("empty.title")}
          description={t("empty.description")}
          icon={<AwardIcon />}
          actionLabel={canManage ? t("achievements.create") : undefined}
          onAction={canManage ? () => setDialogOpen(true) : undefined}
        />
      ) : (
        <div className="grid gap-4 sm:grid-cols-2">
          {awards.map((achievement) => (
            <Card key={achievement.id} className="overflow-hidden">
              <CardHeader className="flex flex-row items-start justify-between gap-2 pb-2">
                <CardTitle className="text-base font-semibold leading-snug">
                  {achievement.title}
                </CardTitle>
                <Badge variant="secondary">
                  {t(`achievements.types.${achievement.type}`)}
                </Badge>
              </CardHeader>
              <CardContent className="flex flex-col gap-3">
                {achievement.badgeUrl ? (
                  <img
                    src={achievement.badgeUrl}
                    alt={achievement.title}
                    className="h-20 w-20 rounded-lg object-cover"
                  />
                ) : (
                  <div className="flex h-20 w-20 items-center justify-center rounded-lg bg-muted">
                    <AwardIcon className="size-8 text-muted-foreground" />
                  </div>
                )}
                {achievement.description ? (
                  <p className="line-clamp-3 text-sm text-muted-foreground">
                    {achievement.description}
                  </p>
                ) : null}
                {achievement.awardedDate ? (
                  <p className="text-xs text-muted-foreground">
                    {t("achievements.awardedDate")}: {achievement.awardedDate}
                  </p>
                ) : null}
              </CardContent>
            </Card>
          ))}
        </div>
      )}

      {canManage ? (
        <EntityFormDialog
          open={dialogOpen}
          onOpenChange={setDialogOpen}
          title={t("achievements.create")}
          submitLabel={t("actions.save")}
          isPending={createAchievement.isPending}
          onSubmit={() => void handleSubmit(onSubmit)()}
        >
          <form
            className="flex flex-col gap-4"
            onSubmit={(event) => event.preventDefault()}
          >
            <FieldGroup>
              <Field data-invalid={!!errors.type}>
                <FieldLabel>{t("achievements.type")}</FieldLabel>
                <Controller
                  control={control}
                  name="type"
                  render={({ field }) => (
                    <Select value={field.value} onValueChange={field.onChange}>
                      <SelectTrigger>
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
                <FieldLabel htmlFor="manual-award-title">
                  {t("goals.goalTitle")}
                </FieldLabel>
                <Input id="manual-award-title" {...register("title")} />
              </Field>
              <Field>
                <FieldLabel htmlFor="manual-award-description">
                  {t("messages.content")}
                </FieldLabel>
                <Textarea
                  id="manual-award-description"
                  rows={3}
                  {...register("description")}
                />
              </Field>
              <Field>
                <FieldLabel htmlFor="manual-award-date">
                  {t("achievements.awardedDate")}
                </FieldLabel>
                <Input
                  id="manual-award-date"
                  type="date"
                  {...register("awardedDate")}
                />
              </Field>
            </FieldGroup>
          </form>
        </EntityFormDialog>
      ) : null}
    </section>
  );
}
