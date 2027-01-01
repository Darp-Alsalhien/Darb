import { z } from "zod";

const reportTypes = [
  "ATTENDANCE_SUMMARY",
  "FINANCIAL",
  "STUDENT_PROGRESS",
  "TEACHER_PERFORMANCE",
  "ENROLLMENT",
] as const;

export const reportCreateSchema = z.object({
  mosqueId: z.uuid("staff:validation.selection"),
  generatedBy: z.uuid("staff:validation.selection").optional(),
  type: z.enum(reportTypes),
  title: z
    .string()
    .trim()
    .min(1, "staff:validation.required")
    .max(255, "staff:validation.maxLength|max=255"),
  filters: z.string().optional(),
  fileUrl: z.string().optional(),
});

export type ReportCreateBody = z.infer<typeof reportCreateSchema>;
