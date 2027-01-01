import { z } from "zod";

import i18n from "@/i18n/index.ts";

import type { MemorizationProgressUpdateRequest } from "../types/index.ts";

const msg = (key: string) => ({
  error: () => i18n.t(`validation.${key}`, { ns: "journey" }),
});

const recitationGrades = [
  "EXCELLENT",
  "VERY_GOOD",
  "GOOD",
  "ACCEPTABLE",
  "POOR",
] as const;

export const memorizationUpdateSchema = z.object({
  grade: z.enum(recitationGrades).optional(),
  tajweedScore: z.number(msg("score")).int(msg("score")).min(0, msg("score")).max(100, msg("score")).optional(),
  teacherNotes: z.string().max(2000, msg("tooLong")).optional(),
  audioUrl: z.string().url(msg("url")).optional().or(z.literal("")),
});

export type MemorizationUpdateFormValues = z.infer<
  typeof memorizationUpdateSchema
>;

export function toMemorizationUpdateRequest(
  values: MemorizationUpdateFormValues,
): MemorizationProgressUpdateRequest {
  const body: MemorizationProgressUpdateRequest = {};

  if (values.grade !== undefined) {
    body.grade = values.grade;
  }
  if (values.tajweedScore !== undefined) {
    body.tajweedScore = values.tajweedScore;
  }
  if (values.teacherNotes !== undefined) {
    body.teacherNotes = values.teacherNotes;
  }
  if (values.audioUrl) {
    body.audioUrl = values.audioUrl;
  }

  return body;
}
