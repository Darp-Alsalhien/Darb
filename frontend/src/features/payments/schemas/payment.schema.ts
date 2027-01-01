import { z } from "zod";

const paymentStatuses = [
  "PENDING",
  "PARTIAL",
  "PAID",
  "OVERDUE",
  "WAIVED",
  "REFUNDED",
] as const;

const paymentMethods = [
  "CASH",
  "BANK_TRANSFER",
  "CARD",
  "ONLINE",
  "OTHER",
] as const;

const paymentCycles = [
  "MONTHLY",
  "QUARTERLY",
  "SEMESTER",
  "ANNUAL",
  "ONE_TIME",
] as const;

const localDateSchema = z
  .string()
  .regex(/^\d{4}-\d{2}-\d{2}$/, "staff:validation.date");

const decimalSchema = z
  .string()
  .regex(/^\d+(\.\d+)?$/, "staff:validation.amount");

export const paymentCreateSchema = z.object({
  studentId: z.uuid("staff:validation.selection"),
  circleId: z.uuid("staff:validation.selection"),
  mosqueId: z.uuid("staff:validation.selection"),
  amount: decimalSchema,
  discount: decimalSchema.optional(),
  amountPaid: decimalSchema.optional(),
  status: z.enum(paymentStatuses).optional(),
  method: z.enum(paymentMethods).optional(),
  cycle: z.enum(paymentCycles).optional(),
  dueDate: localDateSchema,
  paidDate: localDateSchema.optional(),
  receiptUrl: z.string().optional(),
  recordedBy: z.uuid("staff:validation.selection").optional(),
  notes: z.string().optional(),
});

export const paymentUpdateSchema = z.object({
  discount: decimalSchema.optional(),
  amountPaid: decimalSchema.optional(),
  status: z.enum(paymentStatuses).optional(),
  method: z.enum(paymentMethods).optional(),
  dueDate: localDateSchema.optional(),
  paidDate: localDateSchema.optional(),
  receiptUrl: z.string().optional(),
  notes: z.string().optional(),
});

export type PaymentCreateBody = z.infer<typeof paymentCreateSchema>;
export type PaymentUpdateBody = z.infer<typeof paymentUpdateSchema>;
