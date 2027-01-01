import { z } from "zod";

import i18n from "@/i18n/index.ts";

import type { GoalUpdateRequest } from "../types/index.ts";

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

export const goalUpdateSchema = z.object({
  title: z.string(msg("title")).trim().min(1, msg("title")).max(200, msg("title")).optional(),
  targetSurah: z.number(msg("surah")).int(msg("surah")).min(1, msg("surah")).max(114, msg("surah")).optional(),
  targetJuz: z.number(msg("juz")).int(msg("juz")).min(1, msg("juz")).max(30, msg("juz")).optional(),
  status: z.enum(goalStatuses).optional(),
  dueDate: localDate.optional(),
  completedDate: localDate.optional(),
});

export type GoalUpdateFormValues = z.infer<typeof goalUpdateSchema>;

export function toGoalUpdateRequest(
  values: GoalUpdateFormValues,
): GoalUpdateRequest {
  const body: GoalUpdateRequest = {};

  if (values.title !== undefined) {
    body.title = values.title;
  }
  if (values.targetSurah !== undefined) {
    body.targetSurah = values.targetSurah;
  }
  if (values.targetJuz !== undefined) {
    body.targetJuz = values.targetJuz;
  }
  if (values.status !== undefined) {
    body.status = values.status;
  }
  if (values.dueDate !== undefined) {
    body.dueDate = values.dueDate;
  }
  if (values.completedDate !== undefined) {
    body.completedDate = values.completedDate;
  }

  return body;
}
