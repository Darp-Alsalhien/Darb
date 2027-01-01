import { z } from "zod";

import i18n from "@/i18n/index.ts";

import type { GoalCreateRequest } from "../types/index.ts";

const msg = (key: string) => ({
  error: () => i18n.t(`validation.${key}`, { ns: "journey" }),
});

const goalStatuses = [
  "IN_PROGRESS",
  "COMPLETED",
  "OVERDUE",
  "CANCELLED",
] as const;

const localDate = z
  .string(msg("date"))
  .regex(/^\d{4}-\d{2}-\d{2}$/, msg("date"));

export const goalCreateSchema = z.object({
  studentId: z.uuid(msg("student")),
  circleId: z.uuid(msg("circle")),
  title: z.string(msg("title")).trim().min(1, msg("title")).max(200, msg("title")),
  targetSurah: z.number(msg("surah")).int(msg("surah")).min(1, msg("surah")).max(114, msg("surah")).optional(),
  targetJuz: z.number(msg("juz")).int(msg("juz")).min(1, msg("juz")).max(30, msg("juz")).optional(),
  status: z.enum(goalStatuses).optional(),
  dueDate: localDate.optional(),
  setBy: z.uuid().optional(),
});

export type GoalCreateFormValues = z.infer<typeof goalCreateSchema>;

export function toGoalCreateRequest(
  values: GoalCreateFormValues,
): GoalCreateRequest {
  const body: GoalCreateRequest = {
    studentId: values.studentId,
    circleId: values.circleId,
    title: values.title,
  };

  if (values.targetSurah !== undefined) {
    body.targetSurah = values.targetSurah;
  }
  if (values.targetJuz !== undefined) {
    body.targetJuz = values.targetJuz;
  }
  if (values.status) {
    body.status = values.status;
  }
  if (values.dueDate) {
    body.dueDate = values.dueDate;
  }
  if (values.setBy) {
    body.setBy = values.setBy;
  }

  return body;
}
