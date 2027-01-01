import { zodResolver } from "@hookform/resolvers/zod";
import { PlusIcon } from "lucide-react";
import { useMemo, useState } from "react";
import { Controller, useForm } from "react-hook-form";
import { useTranslation } from "react-i18next";
import { toast } from "sonner";

import { DataTable } from "@/components/shared/data-table.tsx";
import { EntityFormDialog } from "@/components/shared/entity-form-dialog.tsx";
import { PageHeader } from "@/components/shared/page-header.tsx";
import { Badge } from "@/components/ui/badge";
import { Button } from "@/components/ui/button";
import { Field, FieldGroup, FieldLabel } from "@/components/ui/field";
import { Input } from "@/components/ui/input";
import {
  Select,
  SelectContent,
  SelectItem,
  SelectTrigger,
  SelectValue,
} from "@/components/ui/select";
import { Textarea } from "@/components/ui/textarea";
import { useAuth } from "@/features/auth/hooks/use-auth.ts";
import {
  useAllCircles,
} from "@/features/circles/hooks/use-circles.ts";
import {
  useAllMosques,
} from "@/features/mosques/hooks/use-mosques.ts";
import {
  useCreatePayment,
  useMosquePayments,
  usePayments,
  useUpdatePayment,
} from "@/features/payments/hooks/use-payments.ts";
import {
  paymentCreateSchema,
  paymentUpdateSchema,
  type PaymentCreateBody,
  type PaymentUpdateBody,
} from "@/features/payments/schemas/payment.schema.ts";
import type { PaymentResponse } from "@/features/payments/types/index.ts";
import {
  useAllStudents,
} from "@/features/students/hooks/use-students.ts";
import { useWorkspace } from "@/features/workspace/context/workspace-provider.tsx";
import {
  applyFieldErrors,
  toMutationError,
} from "@/lib/errors/map-api-error.ts";
import { formatDate } from "@/lib/format/dates.ts";
import { optionalText, translateError } from "@/lib/validation.ts";
import { formatShortId } from "@/lib/format/ids.ts";
import { usePagination } from "@/lib/hooks/use-pagination.ts";
import { normalizeApiRole } from "@/lib/navigation/app-nav.ts";
import type {
  PaymentCycle,
  PaymentMethod,
  PaymentStatus,
} from "@/lib/types/api.ts";

const PAYMENT_STATUSES: PaymentStatus[] = [
  "PENDING",
  "PARTIAL",
  "PAID",
  "OVERDUE",
  "WAIVED",
  "REFUNDED",
];

const PAYMENT_METHODS: PaymentMethod[] = [
  "CASH",
  "BANK_TRANSFER",
  "CARD",
  "ONLINE",
  "OTHER",
];

const PAYMENT_CYCLES: PaymentCycle[] = [
  "MONTHLY",
  "QUARTERLY",
  "SEMESTER",
  "ANNUAL",
  "ONE_TIME",
];

export function PaymentsPage() {
  const { t, i18n } = useTranslation("app");
  const { user } = useAuth();
  const { mosqueId: workspaceMosqueId } = useWorkspace();
  const isSuperAdmin = user ? normalizeApiRole(user.role) === "SUPER_ADMIN" : false;
  const [selectedMosqueId, setSelectedMosqueId] = useState<string>("");
  const [createOpen, setCreateOpen] = useState(false);
  const [editing, setEditing] = useState<PaymentResponse | null>(null);
  const { params, setPage } = usePagination();

  const activeMosqueId = isSuperAdmin
    ? selectedMosqueId || undefined
    : workspaceMosqueId ?? undefined;

  const listAll = isSuperAdmin && !activeMosqueId;
  const listMosqueId = listAll
    ? undefined
    : activeMosqueId ?? workspaceMosqueId ?? undefined;

  const { data: mosquesPage } = useAllMosques();
  const all = usePayments(params);
  const byMosque = useMosquePayments(listMosqueId, params);

  const list = listAll ? all : byMosque;
  const { data, isLoading, isError } = list;

  const columns = useMemo(
    () => [
      {
        id: "student",
        header: t("payments.student"),
        cell: (row: PaymentResponse) =>
          row.studentName ?? formatShortId(row.studentId),
      },
      {
        id: "amount",
        header: t("payments.amount"),
        cell: (row: PaymentResponse) => <bdi className="tabular-nums">{row.amount}</bdi>,
      },
      {
        id: "dueDate",
        header: t("payments.dueDate"),
        cell: (row: PaymentResponse) => (row.dueDate ? formatDate(row.dueDate, i18n.language) : "—"),
      },
      {
        id: "status",
        header: t("payments.status"),
        cell: (row: PaymentResponse) => (
          <Badge variant={row.status === "PAID" ? "secondary" : row.status === "OVERDUE" ? "destructive" : "default"}>
            {t(`enums.paymentStatus.${row.status}`, { ns: "staff" })}
          </Badge>
        ),
      },
      {
        id: "actions",
        header: "",
        className: "w-24 text-end",
        cell: (row: PaymentResponse) => (
          <Button variant="ghost" size="sm" onClick={() => setEditing(row)}>
            {t("actions.edit")}
          </Button>
        ),
      },
    ],
    [i18n.language, t],
  );

  return (
    <div className="flex flex-col gap-6">
      <PageHeader
        title={t("payments.title")}
        description={t("payments.description")}
        actions={
          <Button onClick={() => setCreateOpen(true)}>
            <PlusIcon data-icon="inline-start" />
            {t("payments.create")}
          </Button>
        }
      />

      {isSuperAdmin ? (
        <Field className="max-w-sm">
          <FieldLabel>{t("payments.mosque")}</FieldLabel>
          <Select
            value={selectedMosqueId || "__all__"}
            onValueChange={(value) => {
              setSelectedMosqueId(value === "__all__" ? "" : value);
              setPage(0);
            }}
          >
            <SelectTrigger aria-label={t("payments.mosque")}>
              <SelectValue placeholder={t("payments.mosquePlaceholder")} />
            </SelectTrigger>
            <SelectContent>
              <SelectItem value="__all__">{t("payments.allMosques")}</SelectItem>
              {mosquesPage?.content.map((mosque) => (
                <SelectItem key={mosque.id} value={mosque.id}>
                  {mosque.name}
                </SelectItem>
              ))}
            </SelectContent>
          </Select>
        </Field>
      ) : null}

      <DataTable
        columns={columns}
        data={data}
        isLoading={isLoading}
        isError={isError}
        onRetry={() => void list.refetch()}
        emptyMessage={t("payments.empty")}
        onPageChange={setPage}
      />

      <PaymentCreateDialog
        open={createOpen}
        onOpenChange={setCreateOpen}
        defaultMosqueId={activeMosqueId ?? workspaceMosqueId ?? ""}
      />

      {editing ? (
        <PaymentEditDialog
          payment={editing}
          open={!!editing}
          onOpenChange={(open) => {
            if (!open) setEditing(null);
          }}
        />
      ) : null}
    </div>
  );
}

function PaymentCreateDialog({
  open,
  onOpenChange,
  defaultMosqueId,
}: {
  open: boolean;
  onOpenChange: (open: boolean) => void;
  defaultMosqueId: string;
}) {
  const { t } = useTranslation("app");
  const createPayment = useCreatePayment();
  const { data: studentsPage } = useAllStudents();
  const { data: circlesPage } = useAllCircles();
  const { data: mosquesPage } = useAllMosques();

  const {
    register,
    control,
    handleSubmit,
    setError,
    reset,
    watch,
    formState: { errors },
  } = useForm<PaymentCreateBody>({
    resolver: zodResolver(paymentCreateSchema),
    defaultValues: {
      studentId: "",
      circleId: "",
      mosqueId: defaultMosqueId,
      amount: "",
      dueDate: "",
      status: "PENDING",
      method: "CASH",
      cycle: "MONTHLY",
    },
  });

  const mosqueId = watch("mosqueId");

  const filteredStudents =
    studentsPage?.content.filter((s) => !mosqueId || s.mosqueId === mosqueId) ??
    [];
  const filteredCircles =
    circlesPage?.content.filter((c) => !mosqueId || c.mosqueId === mosqueId) ??
    [];

  async function onSubmit(values: PaymentCreateBody) {
    try {
      await createPayment.mutateAsync(values);
      toast.success(t("payments.createSuccess"));
      reset({ mosqueId: defaultMosqueId });
      onOpenChange(false);
    } catch (error) {
      const mapped = toMutationError(error, t);
      if (mapped.fieldErrors) applyFieldErrors(mapped.fieldErrors, setError, t);
      toast.error(mapped.message);
    }
  }

  return (
    <EntityFormDialog
      open={open}
      onOpenChange={onOpenChange}
      title={t("payments.create")}
      submitLabel={t("actions.save")}
      isPending={createPayment.isPending}
      onSubmit={() => void handleSubmit(onSubmit)()}
    >
      <FieldGroup>
        <Field data-invalid={!!errors.mosqueId}>
          <FieldLabel htmlFor="payment-mosque">{t("payments.mosque")}</FieldLabel>
          <Controller
            control={control}
            name="mosqueId"
            render={({ field }) => (
              <Select value={field.value} onValueChange={field.onChange}>
                <SelectTrigger id="payment-mosque" aria-invalid={!!errors.mosqueId}>
                  <SelectValue placeholder={t("payments.mosquePlaceholder")} />
                </SelectTrigger>
                <SelectContent>
                  {mosquesPage?.content.map((mosque) => (
                    <SelectItem key={mosque.id} value={mosque.id}>
                      {mosque.name}
                    </SelectItem>
                  ))}
                </SelectContent>
              </Select>
            )}
          />
          <FieldError message={errors.mosqueId?.message} />
        </Field>
        <Field data-invalid={!!errors.studentId}>
          <FieldLabel htmlFor="payment-student">{t("payments.student")}</FieldLabel>
          <Controller
            control={control}
            name="studentId"
            render={({ field }) => (
              <Select value={field.value} onValueChange={field.onChange}>
                <SelectTrigger id="payment-student" aria-invalid={!!errors.studentId}>
                  <SelectValue placeholder={t("payments.studentPlaceholder")} />
                </SelectTrigger>
                <SelectContent>
                  {filteredStudents.map((student) => (
                    <SelectItem key={student.id} value={student.id}>
                      {student.fullName ?? formatShortId(student.id)}
                    </SelectItem>
                  ))}
                </SelectContent>
              </Select>
            )}
          />
          <FieldError message={errors.studentId?.message} />
        </Field>
        <Field data-invalid={!!errors.circleId}>
          <FieldLabel htmlFor="payment-circle">{t("payments.circle")}</FieldLabel>
          <Controller
            control={control}
            name="circleId"
            render={({ field }) => (
              <Select value={field.value} onValueChange={field.onChange}>
                <SelectTrigger id="payment-circle" aria-invalid={!!errors.circleId}>
                  <SelectValue placeholder={t("payments.circlePlaceholder")} />
                </SelectTrigger>
                <SelectContent>
                  {filteredCircles.map((circle) => (
                    <SelectItem key={circle.id} value={circle.id}>
                      {circle.name}
                    </SelectItem>
                  ))}
                </SelectContent>
              </Select>
            )}
          />
          <FieldError message={errors.circleId?.message} />
        </Field>
        <Field data-invalid={!!errors.amount}>
          <FieldLabel htmlFor="payment-amount">{t("payments.amount")}</FieldLabel>
          <Input id="payment-amount" aria-invalid={!!errors.amount} {...register("amount")} />
          <FieldError message={errors.amount?.message} />
        </Field>
        <Field data-invalid={!!errors.dueDate}>
          <FieldLabel htmlFor="payment-dueDate">{t("payments.dueDate")}</FieldLabel>
          <Input id="payment-dueDate" aria-invalid={!!errors.dueDate} type="date" {...register("dueDate")} />
          <FieldError message={errors.dueDate?.message} />
        </Field>
        <Field>
          <FieldLabel htmlFor="payment-status">{t("payments.status")}</FieldLabel>
          <Controller
            control={control}
            name="status"
            render={({ field }) => (
              <Select value={field.value} onValueChange={field.onChange}>
                <SelectTrigger id="payment-status">
                  <SelectValue />
                </SelectTrigger>
                <SelectContent>
                  {PAYMENT_STATUSES.map((status) => (
                    <SelectItem key={status} value={status}>
                      {t(`enums.paymentStatus.${status}`, { ns: "staff" })}
                    </SelectItem>
                  ))}
                </SelectContent>
              </Select>
            )}
          />
        </Field>
        <Field>
          <FieldLabel htmlFor="payment-method">{t("payments.method")}</FieldLabel>
          <Controller
            control={control}
            name="method"
            render={({ field }) => (
              <Select value={field.value} onValueChange={field.onChange}>
                <SelectTrigger id="payment-method">
                  <SelectValue />
                </SelectTrigger>
                <SelectContent>
                  {PAYMENT_METHODS.map((method) => (
                    <SelectItem key={method} value={method}>
                      {t(`enums.paymentMethod.${method}`, { ns: "staff" })}
                    </SelectItem>
                  ))}
                </SelectContent>
              </Select>
            )}
          />
        </Field>
        <Field>
          <FieldLabel htmlFor="payment-cycle">{t("payments.cycle")}</FieldLabel>
          <Controller
            control={control}
            name="cycle"
            render={({ field }) => (
              <Select value={field.value} onValueChange={field.onChange}>
                <SelectTrigger id="payment-cycle">
                  <SelectValue />
                </SelectTrigger>
                <SelectContent>
                  {PAYMENT_CYCLES.map((cycle) => (
                    <SelectItem key={cycle} value={cycle}>
                      {t(`enums.paymentCycle.${cycle}`, { ns: "staff" })}
                    </SelectItem>
                  ))}
                </SelectContent>
              </Select>
            )}
          />
        </Field>
        <Field>
          <FieldLabel htmlFor="payment-notes">{t("payments.notes")}</FieldLabel>
          <Textarea id="payment-notes" rows={2} {...register("notes")} />
        </Field>
      </FieldGroup>
    </EntityFormDialog>
  );
}

function PaymentEditDialog({
  payment,
  open,
  onOpenChange,
}: {
  payment: PaymentResponse;
  open: boolean;
  onOpenChange: (open: boolean) => void;
}) {
  const { t } = useTranslation("app");
  const updatePayment = useUpdatePayment();

  const {
    register,
    control,
    handleSubmit,
    setError,
    formState: { errors },
  } = useForm<PaymentUpdateBody>({
    resolver: zodResolver(paymentUpdateSchema),
    defaultValues: {
      amountPaid: payment.amountPaid ?? undefined,
      discount: payment.discount ?? undefined,
      status: payment.status,
      method: payment.method ?? "CASH",
      dueDate: payment.dueDate,
      paidDate: payment.paidDate ?? undefined,
      notes: payment.notes ?? "",
    },
  });

  async function onSubmit(values: PaymentUpdateBody) {
    try {
      await updatePayment.mutateAsync({ id: payment.id, body: values });
      toast.success(t("payments.updateSuccess"));
      onOpenChange(false);
    } catch (error) {
      const mapped = toMutationError(error, t);
      if (mapped.fieldErrors) applyFieldErrors(mapped.fieldErrors, setError, t);
      toast.error(mapped.message);
    }
  }

  return (
    <EntityFormDialog
      open={open}
      onOpenChange={onOpenChange}
      title={t("payments.edit")}
      submitLabel={t("actions.save")}
      isPending={updatePayment.isPending}
      onSubmit={() => void handleSubmit(onSubmit)()}
    >
      <FieldGroup>
        <Field data-invalid={!!errors.amountPaid}>
          <FieldLabel htmlFor="payment-edit-amountPaid">{t("payments.amountPaid")}</FieldLabel>
          <Input id="payment-edit-amountPaid" aria-invalid={!!errors.amountPaid} {...register("amountPaid", optionalText)} />
          <FieldError message={errors.amountPaid?.message} />
        </Field>
        <Field data-invalid={!!errors.discount}>
          <FieldLabel htmlFor="payment-edit-discount">{t("payments.discount")}</FieldLabel>
          <Input id="payment-edit-discount" aria-invalid={!!errors.discount} {...register("discount", optionalText)} />
          <FieldError message={errors.discount?.message} />
        </Field>
        <Field>
          <FieldLabel htmlFor="payment-edit-status">{t("payments.status")}</FieldLabel>
          <Controller
            control={control}
            name="status"
            render={({ field }) => (
              <Select value={field.value} onValueChange={field.onChange}>
                <SelectTrigger id="payment-edit-status">
                  <SelectValue />
                </SelectTrigger>
                <SelectContent>
                  {PAYMENT_STATUSES.map((status) => (
                    <SelectItem key={status} value={status}>
                      {t(`enums.paymentStatus.${status}`, { ns: "staff" })}
                    </SelectItem>
                  ))}
                </SelectContent>
              </Select>
            )}
          />
        </Field>
        <Field>
          <FieldLabel htmlFor="payment-edit-method">{t("payments.method")}</FieldLabel>
          <Controller
            control={control}
            name="method"
            render={({ field }) => (
              <Select value={field.value ?? ""} onValueChange={field.onChange}>
                <SelectTrigger id="payment-edit-method">
                  <SelectValue />
                </SelectTrigger>
                <SelectContent>
                  {PAYMENT_METHODS.map((method) => (
                    <SelectItem key={method} value={method}>
                      {t(`enums.paymentMethod.${method}`, { ns: "staff" })}
                    </SelectItem>
                  ))}
                </SelectContent>
              </Select>
            )}
          />
        </Field>
        <Field data-invalid={!!errors.dueDate}>
          <FieldLabel htmlFor="payment-edit-dueDate">{t("payments.dueDate")}</FieldLabel>
          <Input id="payment-edit-dueDate" aria-invalid={!!errors.dueDate} type="date" {...register("dueDate", optionalText)} />
          <FieldError message={errors.dueDate?.message} />
        </Field>
        <Field>
          <FieldLabel htmlFor="payment-edit-paidDate">{t("payments.paidDate")}</FieldLabel>
          <Input id="payment-edit-paidDate" type="date" {...register("paidDate", optionalText)} />
        </Field>
        <Field>
          <FieldLabel htmlFor="payment-edit-notes">{t("payments.notes")}</FieldLabel>
          <Textarea id="payment-edit-notes" rows={2} {...register("notes")} />
        </Field>
      </FieldGroup>
    </EntityFormDialog>
  );
}

function FieldError({ message }: { message: string | undefined }) {
  return message ? <p className="text-sm text-destructive">{translateError(message)}</p> : null;
}
