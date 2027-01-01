import { z } from "zod";

import type {
  CircleLevel,
  CircleStatus,
  CircleType,
} from "@/lib/types/api.ts";

const uuidSchema = z.uuid("staff:validation.selection");

const circleLevels = [
  "BEGINNER",
  "INTERMEDIATE",
  "ADVANCED",
  "MEMORIZATION",
  "IJAZAH",
] as const satisfies readonly CircleLevel[];

const circleTypes = ["IN_PERSON", "ONLINE", "HYBRID"] as const satisfies readonly CircleType[];

const circleStatuses = [
  "PLANNING",
  "ACTIVE",
  "PAUSED",
  "ENDED",
] as const satisfies readonly CircleStatus[];

const localTimeSchema = z
  .string()
  .regex(/^\d{2}:\d{2}(:\d{2})?$/, "staff:validation.time");

export const circleCreateSchema = z.object({
  mosqueId: uuidSchema,
  teacherId: uuidSchema,
  name: z.string().trim().min(1, "staff:validation.required").max(200, "staff:validation.maxLength|max=200"),
  level: z.enum(circleLevels),
  type: z.enum(circleTypes),
  status: z.enum(circleStatuses).optional(),
  capacity: z.number().int().positive("staff:validation.positive").optional(),
  startTime: localTimeSchema.optional(),
  endTime: localTimeSchema.optional(),
  daysOfWeek: z.string().max(100, "staff:validation.maxLength|max=100").optional(),
  roomOrLink: z.string().optional(),
  lateThresholdMinutes: z.number().int().min(0, "staff:validation.notNegative").optional(),
  monthlyFee: z
    .string()
    .regex(/^\d+(\.\d{1,2})?$/, "staff:validation.amount")
    .optional(),
});

export const circleUpdateSchema = z.object({
  name: z.string().trim().min(1, "staff:validation.required").max(200, "staff:validation.maxLength|max=200").optional(),
  level: z.enum(circleLevels).optional(),
  type: z.enum(circleTypes).optional(),
  status: z.enum(circleStatuses).optional(),
  capacity: z.number().int().positive("staff:validation.positive").optional(),
  startTime: localTimeSchema.optional(),
  endTime: localTimeSchema.optional(),
  daysOfWeek: z.string().max(100, "staff:validation.maxLength|max=100").optional(),
  roomOrLink: z.string().optional(),
  lateThresholdMinutes: z.number().int().min(0, "staff:validation.notNegative").optional(),
  monthlyFee: z
    .string()
    .regex(/^\d+(\.\d{1,2})?$/, "staff:validation.amount")
    .optional(),
});

export type CircleCreateFormValues = z.infer<typeof circleCreateSchema>;
export type CircleUpdateFormValues = z.infer<typeof circleUpdateSchema>;
