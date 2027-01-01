import { z } from "zod";

const uuidSchema = z.uuid("staff:validation.selection");

export const studentCreateSchema = z.object({
  userId: uuidSchema,
  mosqueId: uuidSchema,
  nationalId: z.string().max(50, "staff:validation.maxLength|max=50").optional(),
  medicalNotes: z.string().optional(),
  memorizedJuz: z.number().int().min(0, "staff:validation.notNegative").max(30, "staff:validation.maxValue|max=30").optional(),
});

export const studentUpdateSchema = z.object({
  nationalId: z.string().max(50, "staff:validation.maxLength|max=50").optional(),
  medicalNotes: z.string().optional(),
  memorizedJuz: z.number().int().min(0, "staff:validation.notNegative").max(30, "staff:validation.maxValue|max=30").optional(),
  totalAbsences: z.number().int().min(0, "staff:validation.notNegative").optional(),
  totalLateArrivals: z.number().int().min(0, "staff:validation.notNegative").optional(),
});

export type StudentCreateFormValues = z.infer<typeof studentCreateSchema>;
export type StudentUpdateFormValues = z.infer<typeof studentUpdateSchema>;
