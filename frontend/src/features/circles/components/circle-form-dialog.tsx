import { zodResolver } from "@hookform/resolvers/zod";
import { useEffect } from "react";
import { Controller, useForm, type UseFormReturn } from "react-hook-form";
import { useTranslation } from "react-i18next";
import { toast } from "sonner";

import { EntityFormDialog } from "@/components/shared/entity-form-dialog.tsx";
import {
  Field,
  FieldDescription,
  FieldGroup,
  FieldLabel,
} from "@/components/ui/field";
import { Input } from "@/components/ui/input";
import {
  Select,
  SelectContent,
  SelectGroup,
  SelectItem,
  SelectTrigger,
  SelectValue,
} from "@/components/ui/select";
import {
  useCreateCircle,
  useUpdateCircle,
} from "@/features/circles/hooks/use-circles.ts";
import {
  circleCreateSchema,
  circleUpdateSchema,
  type CircleCreateFormValues,
  type CircleUpdateFormValues,
} from "@/features/circles/schemas/circle.schema.ts";
import type { CircleResponse } from "@/features/circles/types/index.ts";
import {
  useAllMosques,
} from "@/features/mosques/hooks/use-mosques.ts";
import {
  useAllTeachers,
} from "@/features/teachers/hooks/use-teachers.ts";
import { useWorkspace } from "@/features/workspace/context/workspace-provider.tsx";
import {
  applyFieldErrors,
  toMutationError,
} from "@/lib/errors/map-api-error.ts";
import { formatShortId } from "@/lib/format/ids.ts";
import type { CircleLevel, CircleStatus, CircleType } from "@/lib/types/api.ts";
import { DayPicker } from "./day-picker.tsx";
import { optionalNumber, optionalText, translateError } from "@/lib/validation.ts";

const LEVELS: CircleLevel[] = [
  "BEGINNER",
  "INTERMEDIATE",
  "ADVANCED",
  "MEMORIZATION",
  "IJAZAH",
];
const TYPES: CircleType[] = ["IN_PERSON", "ONLINE", "HYBRID"];
const STATUSES: CircleStatus[] = ["PLANNING", "ACTIVE", "PAUSED", "ENDED"];

type CircleFormDialogProps = {
  open: boolean;
  onOpenChange: (open: boolean) => void;
  circle?: CircleResponse | null;
};

export function CircleFormDialog({ open, onOpenChange, circle }: CircleFormDialogProps) {
  const { t } = useTranslation("app");
  const { mosqueId } = useWorkspace();
  const isEdit = Boolean(circle);
  const createMutation = useCreateCircle();
  const updateMutation = useUpdateCircle();
  const isPending = createMutation.isPending || updateMutation.isPending;
  const { data: mosquesPage } = useAllMosques();
  const { data: teachersPage } = useAllTeachers();

  const createForm = useForm<CircleCreateFormValues>({
    resolver: zodResolver(circleCreateSchema),
    defaultValues: {
      mosqueId: mosqueId ?? "",
      teacherId: "",
      name: "",
      level: "BEGINNER",
      type: "IN_PERSON",
      status: "PLANNING",
      capacity: undefined,
      startTime: undefined,
      endTime: undefined,
      daysOfWeek: "",
      roomOrLink: "",
    },
  });

  const updateForm = useForm<CircleUpdateFormValues>({
    resolver: zodResolver(circleUpdateSchema),
    defaultValues: {
      name: "",
      level: "BEGINNER",
      type: "IN_PERSON",
      status: "PLANNING",
    },
  });

  useEffect(() => {
    if (!open) return;
    if (circle) {
      updateForm.reset({
        name: circle.name,
        level: circle.level,
        type: circle.type,
        status: circle.status,
        capacity: circle.capacity ?? undefined,
        startTime: circle.startTime ?? undefined,
        endTime: circle.endTime ?? undefined,
        daysOfWeek: circle.daysOfWeek ?? "",
        roomOrLink: circle.roomOrLink ?? "",
        lateThresholdMinutes: circle.lateThresholdMinutes ?? undefined,
        monthlyFee: circle.monthlyFee ?? undefined,
      });
    } else {
      createForm.reset({
        mosqueId: mosqueId ?? "",
        teacherId: "",
        name: "",
        level: "BEGINNER",
        type: "IN_PERSON",
        status: "PLANNING",
        capacity: undefined,
        startTime: undefined,
        endTime: undefined,
        daysOfWeek: "",
        roomOrLink: "",
      });
    }
  }, [open, circle, mosqueId, createForm, updateForm]);

  async function handleSubmit() {
    if (isEdit && circle) {
      const valid = await updateForm.trigger();
      if (!valid) return;
      const values = updateForm.getValues();
      try {
        await updateMutation.mutateAsync({ id: circle.id, body: values });
        toast.success(t("circles.updateSuccess"));
        onOpenChange(false);
      } catch (error) {
        const result = toMutationError(error, t);
        if (result.fieldErrors) {
          applyFieldErrors(result.fieldErrors, updateForm.setError, t);
        }
        toast.error(result.message);
      }
      return;
    }

    const valid = await createForm.trigger();
    if (!valid) return;
    try {
      await createMutation.mutateAsync(createForm.getValues());
      toast.success(t("circles.createSuccess"));
      onOpenChange(false);
    } catch (error) {
      const result = toMutationError(error, t);
      if (result.fieldErrors) {
        applyFieldErrors(result.fieldErrors, createForm.setError, t);
      }
      toast.error(result.message);
    }
  }

  const form = (isEdit ? updateForm : createForm) as UseFormReturn<CircleCreateFormValues>;

  return (
    <EntityFormDialog
      open={open}
      onOpenChange={onOpenChange}
      title={isEdit ? t("circles.edit") : t("circles.create")}
      submitLabel={t("actions.save")}
      onSubmit={() => void handleSubmit()}
      isPending={isPending}
    >
      <FieldGroup>
        {!isEdit ? (
          <>
            <Field data-invalid={!!createForm.formState.errors.mosqueId}>
              <FieldLabel htmlFor="circle-mosque">{t("circles.mosqueId")}</FieldLabel>
              <Controller
                name="mosqueId"
                control={createForm.control}
                render={({ field }) => (
                  <Select value={field.value} onValueChange={field.onChange}>
                    <SelectTrigger id="circle-mosque" aria-invalid={!!createForm.formState.errors.mosqueId}>
                      <SelectValue placeholder={t("circles.selectMosque")} />
                    </SelectTrigger>
                    <SelectContent>
                      {(mosquesPage?.content ?? []).map((mosque) => (
                        <SelectItem key={mosque.id} value={mosque.id}>
                          {mosque.name}
                        </SelectItem>
                      ))}
                    </SelectContent>
                  </Select>
                )}
              />
              {createForm.formState.errors.mosqueId ? (
                <FieldDescription className="text-destructive">
                  {translateError(createForm.formState.errors.mosqueId.message)}
                </FieldDescription>
              ) : null}
            </Field>
            <Field data-invalid={!!createForm.formState.errors.teacherId}>
              <FieldLabel htmlFor="circle-teacher">{t("circles.teacherId")}</FieldLabel>
              <Controller
                name="teacherId"
                control={createForm.control}
                render={({ field }) => (
                  <Select value={field.value} onValueChange={field.onChange}>
                    <SelectTrigger id="circle-teacher" aria-invalid={!!createForm.formState.errors.teacherId}>
                      <SelectValue placeholder={t("circles.selectTeacher")} />
                    </SelectTrigger>
                    <SelectContent>
                      {(teachersPage?.content ?? []).map((teacher) => (
                        <SelectItem key={teacher.id} value={teacher.id}>
                          {teacher.userName ?? formatShortId(teacher.userId)}
                        </SelectItem>
                      ))}
                    </SelectContent>
                  </Select>
                )}
              />
              {createForm.formState.errors.teacherId ? (
                <FieldDescription className="text-destructive">
                  {translateError(createForm.formState.errors.teacherId.message)}
                </FieldDescription>
              ) : null}
            </Field>
          </>
        ) : null}
        <Field>
          <FieldLabel htmlFor="name">{t("circles.name")}</FieldLabel>
          <Input id="name" aria-invalid={!!form.formState.errors.name} {...form.register("name")} />
          {form.formState.errors.name ? (
            <FieldDescription className="text-destructive">
              {translateError(form.formState.errors.name.message)}
            </FieldDescription>
          ) : null}
        </Field>
        <Field>
          <FieldLabel htmlFor="circle-level">{t("circles.level")}</FieldLabel>
          <Controller
            name="level"
            control={form.control}
            render={({ field }) => (
              <Select value={field.value} onValueChange={field.onChange}>
                <SelectTrigger id="circle-level">
                  <SelectValue />
                </SelectTrigger>
                <SelectContent>
                  <SelectGroup>
                    {LEVELS.map((level) => (
                      <SelectItem key={level} value={level}>
                        {t(`enums.circleLevel.${level}`)}
                      </SelectItem>
                    ))}
                  </SelectGroup>
                </SelectContent>
              </Select>
            )}
          />
        </Field>
        <Field>
          <FieldLabel htmlFor="circle-type">{t("circles.type")}</FieldLabel>
          <Controller
            name="type"
            control={form.control}
            render={({ field }) => (
              <Select value={field.value} onValueChange={field.onChange}>
                <SelectTrigger id="circle-type">
                  <SelectValue />
                </SelectTrigger>
                <SelectContent>
                  <SelectGroup>
                    {TYPES.map((type) => (
                      <SelectItem key={type} value={type}>
                        {t(`enums.circleType.${type}`)}
                      </SelectItem>
                    ))}
                  </SelectGroup>
                </SelectContent>
              </Select>
            )}
          />
        </Field>
        <Field>
          <FieldLabel htmlFor="circle-status">{t("circles.status")}</FieldLabel>
          <Controller
            name="status"
            control={form.control}
            render={({ field }) => (
              <Select value={field.value} onValueChange={field.onChange}>
                <SelectTrigger id="circle-status">
                  <SelectValue />
                </SelectTrigger>
                <SelectContent>
                  <SelectGroup>
                    {STATUSES.map((status) => (
                      <SelectItem key={status} value={status}>
                        {t(`enums.circleStatus.${status}`)}
                      </SelectItem>
                    ))}
                  </SelectGroup>
                </SelectContent>
              </Select>
            )}
          />
        </Field>
        <Field>
          <FieldLabel htmlFor="capacity">{t("circles.capacity")}</FieldLabel>
          <Input
            id="capacity"
            type="number"
            min={1}
            aria-invalid={!!form.formState.errors.capacity}
            {...form.register("capacity", optionalNumber)}
          />
          {form.formState.errors.capacity ? (
            <FieldDescription className="text-destructive">
              {translateError(form.formState.errors.capacity.message)}
            </FieldDescription>
          ) : null}
        </Field>
        <Field>
          <FieldLabel id="days-label">{t("circles.daysOfWeek")}</FieldLabel>
          <Controller
            name="daysOfWeek"
            control={form.control}
            render={({ field }) => <DayPicker value={field.value} onChange={field.onChange} />}
          />
        </Field>
        <div className="grid gap-4 sm:grid-cols-2">
          <Field>
            <FieldLabel htmlFor="startTime">{t("circles.startTime")}</FieldLabel>
            <Input id="startTime" type="time" aria-invalid={!!form.formState.errors.startTime} {...form.register("startTime", optionalText)} />
            {form.formState.errors.startTime ? (
              <FieldDescription className="text-destructive">
                {translateError(form.formState.errors.startTime.message)}
              </FieldDescription>
            ) : null}
          </Field>
          <Field>
            <FieldLabel htmlFor="endTime">{t("circles.endTime")}</FieldLabel>
            <Input id="endTime" type="time" aria-invalid={!!form.formState.errors.endTime} {...form.register("endTime", optionalText)} />
            {form.formState.errors.endTime ? (
              <FieldDescription className="text-destructive">
                {translateError(form.formState.errors.endTime.message)}
              </FieldDescription>
            ) : null}
          </Field>
        </div>
        <Field>
          <FieldLabel htmlFor="roomOrLink">{t("circles.roomOrLink")}</FieldLabel>
          <Input id="roomOrLink" aria-invalid={!!form.formState.errors.roomOrLink} {...form.register("roomOrLink")} />
          {form.formState.errors.roomOrLink ? (
            <FieldDescription className="text-destructive">
              {translateError(form.formState.errors.roomOrLink.message)}
            </FieldDescription>
          ) : null}
        </Field>
      </FieldGroup>
    </EntityFormDialog>
  );
}
