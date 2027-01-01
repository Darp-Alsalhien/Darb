import { zodResolver } from "@hookform/resolvers/zod";
import { useEffect } from "react";
import { Controller, useForm } from "react-hook-form";
import { useTranslation } from "react-i18next";
import { toast } from "sonner";

import { AuditReasonField } from "@/components/shared/audit-reason-field.tsx";
import { useAuditReason } from "@/lib/hooks/use-audit-reason.ts";
import { EntityFormDialog } from "@/components/shared/entity-form-dialog.tsx";
import {
  Field,
  FieldDescription,
  FieldGroup,
  FieldLabel,
} from "@/components/ui/field.tsx";
import {
  Select,
  SelectContent,
  SelectItem,
  SelectTrigger,
  SelectValue,
} from "@/components/ui/select.tsx";
import { Switch } from "@/components/ui/switch.tsx";
import { useAuth } from "@/features/auth/hooks/use-auth.ts";
import {
  useAllMosques,
} from "@/features/mosques/hooks/use-mosques.ts";
import {
  useAllUsers,
} from "@/features/users/hooks/use-users.ts";
import {
  applyFieldErrors,
  toMutationError,
} from "@/lib/errors/map-api-error.ts";
import { formatShortId } from "@/lib/format/ids.ts";
import type { AdminPermission } from "@/lib/types/api.ts";

import {
  mosqueAdminCreateSchema,
  toMosqueAdminCreateRequestBody,
  type MosqueAdminCreateFormValues,
} from "../schemas/mosque-admin-create.schema.ts";
import {
  mosqueAdminUpdateSchema,
  toMosqueAdminUpdateRequestBody,
  type MosqueAdminUpdateFormValues,
} from "../schemas/mosque-admin-update.schema.ts";
import { useCreateMosqueAdmin, useUpdateMosqueAdmin } from "../hooks/use-mosque-admins.ts";
import type { MosqueAdminResponse } from "../types/index.ts";
import { translateError } from "@/lib/validation.ts";

const PERMISSIONS: AdminPermission[] = [
  "FULL_ACCESS",
  "MANAGE_TEACHERS",
  "MANAGE_STUDENTS",
  "MANAGE_CIRCLES",
  "MANAGE_PAYMENTS",
  "VIEW_REPORTS",
];

type MosqueAdminFormDialogProps = {
  open: boolean;
  onOpenChange: (open: boolean) => void;
  mosqueAdmin?: MosqueAdminResponse | null;
};

export function MosqueAdminFormDialog({
  open,
  onOpenChange,
  mosqueAdmin,
}: MosqueAdminFormDialogProps) {
  const { t } = useTranslation("app");
  const isEdit = Boolean(mosqueAdmin);
  const audit = useAuditReason();
  const { reset: resetAudit } = audit;
  const createAdmin = useCreateMosqueAdmin();
  const updateAdmin = useUpdateMosqueAdmin();
  const isPending = createAdmin.isPending || updateAdmin.isPending;
  const { user } = useAuth();
  const { data: mosquesPage } = useAllMosques();
  const { data: usersPage } = useAllUsers();

  const createForm = useForm<MosqueAdminCreateFormValues>({
    resolver: zodResolver(mosqueAdminCreateSchema),
    defaultValues: {
      userId: "",
      mosqueId: "",
      permission: "FULL_ACCESS",
      isPrimaryAdmin: false,
    },
  });

  const editForm = useForm<MosqueAdminUpdateFormValues>({
    resolver: zodResolver(mosqueAdminUpdateSchema),
    defaultValues: {
      permission: "FULL_ACCESS",
      isPrimaryAdmin: false,
    },
  });

  useEffect(() => {
    if (!open) {
      resetAudit();
      createForm.reset();
      editForm.reset();
      return;
    }
    if (mosqueAdmin) {
      editForm.reset({
        permission: mosqueAdmin.permission,
        isPrimaryAdmin: mosqueAdmin.isPrimaryAdmin,
      });
    } else {
      createForm.reset();
    }
  }, [open, mosqueAdmin, createForm, editForm, resetAudit]);

  async function handleCreateSubmit(values: MosqueAdminCreateFormValues, auditReason?: string) {
    try {
      await createAdmin.mutateAsync({
        ...toMosqueAdminCreateRequestBody(values, user?.userId ?? ""),
        auditReason,
      });
      toast.success(t("mosqueAdmins.createSuccess"));
      onOpenChange(false);
    } catch (error) {
      const { message, fieldErrors } = toMutationError(error, t);
      if (fieldErrors) {
        applyFieldErrors(fieldErrors, createForm.setError, t);
      }
      toast.error(message);
    }
  }

  async function handleEditSubmit(values: MosqueAdminUpdateFormValues, auditReason?: string) {
    if (!mosqueAdmin) return;
    try {
      await updateAdmin.mutateAsync({
        id: mosqueAdmin.id,
        body: { ...toMosqueAdminUpdateRequestBody(values), auditReason },
      });
      toast.success(t("mosqueAdmins.updateSuccess"));
      onOpenChange(false);
    } catch (error) {
      const { message, fieldErrors } = toMutationError(error, t);
      if (fieldErrors) {
        applyFieldErrors(fieldErrors, editForm.setError, t);
      }
      toast.error(message);
    }
  }

  const createErrors = createForm.formState.errors;
  const editErrors = editForm.formState.errors;

  return (
    <EntityFormDialog
      open={open}
      onOpenChange={onOpenChange}
      title={isEdit ? t("mosqueAdmins.edit") : t("mosqueAdmins.create")}
      submitLabel={isEdit ? t("actions.save") : t("actions.create")}
      isPending={isPending}
      onSubmit={() => {
        const { ok, reason } = audit.check();
        if (isEdit) {
          void editForm.handleSubmit((values) => (ok ? handleEditSubmit(values, reason) : undefined))();
        } else {
          void createForm.handleSubmit((values) => (ok ? handleCreateSubmit(values, reason) : undefined))();
        }
      }}
    >
      {isEdit ? (
        <FieldGroup>
          <Field data-invalid={!!editErrors.permission}>
            <FieldLabel htmlFor="mosque-admin-permission">{t("mosqueAdmins.permission")}</FieldLabel>
            <Controller
              name="permission"
              control={editForm.control}
              render={({ field }) => (
                <Select value={field.value} onValueChange={field.onChange}>
                  <SelectTrigger id="mosque-admin-permission" aria-invalid={!!editErrors.permission}>
                    <SelectValue placeholder={t("mosqueAdmins.selectPermission")} />
                  </SelectTrigger>
                  <SelectContent>
                    {PERMISSIONS.map((permission) => (
                      <SelectItem key={permission} value={permission}>
                        {t(`mosqueAdmins.permissions.${permission}`)}
                      </SelectItem>
                    ))}
                  </SelectContent>
                </Select>
              )}
            />
            {editErrors.permission ? (
              <FieldDescription className="text-destructive">
                {translateError(editErrors.permission.message)}
              </FieldDescription>
            ) : null}
          </Field>

          <Field className="flex-row items-center justify-between gap-4">
            <FieldLabel htmlFor="mosque-admin-primary">
              {t("mosqueAdmins.isPrimaryAdmin")}
            </FieldLabel>
            <Controller
              name="isPrimaryAdmin"
              control={editForm.control}
              render={({ field }) => (
                <Switch
                  id="mosque-admin-primary"
                  checked={field.value ?? false}
                  onCheckedChange={field.onChange}
                />
              )}
            />
          </Field>
        </FieldGroup>
      ) : (
        <FieldGroup>
          <Field data-invalid={!!createErrors.userId}>
            <FieldLabel htmlFor="mosque-admin-user">{t("mosqueAdmins.userId")}</FieldLabel>
            <Controller
              name="userId"
              control={createForm.control}
              render={({ field }) => (
                <Select value={field.value} onValueChange={field.onChange}>
                  <SelectTrigger id="mosque-admin-user" aria-invalid={!!createErrors.userId}>
                    <SelectValue placeholder={t("users.selectUser")} />
                  </SelectTrigger>
                  <SelectContent>
                    {(usersPage?.content ?? []).map((userOption) => (
                      <SelectItem key={userOption.id} value={userOption.id}>
                        {userOption.fullName ?? formatShortId(userOption.id)}
                      </SelectItem>
                    ))}
                  </SelectContent>
                </Select>
              )}
            />
            {createErrors.userId ? (
              <FieldDescription className="text-destructive">
                {translateError(createErrors.userId.message)}
              </FieldDescription>
            ) : null}
          </Field>

          <Field data-invalid={!!createErrors.mosqueId}>
            <FieldLabel htmlFor="mosque-admin-mosque">{t("mosqueAdmins.mosqueId")}</FieldLabel>
            <Controller
              name="mosqueId"
              control={createForm.control}
              render={({ field }) => (
                <Select value={field.value} onValueChange={field.onChange}>
                  <SelectTrigger id="mosque-admin-mosque" aria-invalid={!!createErrors.mosqueId}>
                    <SelectValue placeholder={t("mosqueAdmins.selectMosque")} />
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
            {createErrors.mosqueId ? (
              <FieldDescription className="text-destructive">
                {translateError(createErrors.mosqueId.message)}
              </FieldDescription>
            ) : null}
          </Field>

          <Field data-invalid={!!createErrors.permission}>
            <FieldLabel htmlFor="mosque-admin-permission-create">{t("mosqueAdmins.permission")}</FieldLabel>
            <Controller
              name="permission"
              control={createForm.control}
              render={({ field }) => (
                <Select value={field.value} onValueChange={field.onChange}>
                  <SelectTrigger id="mosque-admin-permission-create" aria-invalid={!!createErrors.permission}>
                    <SelectValue placeholder={t("mosqueAdmins.selectPermission")} />
                  </SelectTrigger>
                  <SelectContent>
                    {PERMISSIONS.map((permission) => (
                      <SelectItem key={permission} value={permission}>
                        {t(`mosqueAdmins.permissions.${permission}`)}
                      </SelectItem>
                    ))}
                  </SelectContent>
                </Select>
              )}
            />
            {createErrors.permission ? (
              <FieldDescription className="text-destructive">
                {translateError(createErrors.permission.message)}
              </FieldDescription>
            ) : null}
          </Field>

          <Field className="flex-row items-center justify-between gap-4">
            <FieldLabel htmlFor="mosque-admin-primary-create">
              {t("mosqueAdmins.isPrimaryAdmin")}
            </FieldLabel>
            <Controller
              name="isPrimaryAdmin"
              control={createForm.control}
              render={({ field }) => (
                <Switch
                  id="mosque-admin-primary-create"
                  checked={field.value ?? false}
                  onCheckedChange={field.onChange}
                />
              )}
            />
          </Field>
        </FieldGroup>
      )}
      <AuditReasonField audit={audit} />
    </EntityFormDialog>
  );
}
