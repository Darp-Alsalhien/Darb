import { z } from "zod";

import i18n from "@/i18n/index.ts";
import { findSurah, surahName } from "@/lib/quran/surahs.ts";

import type { MemorizationProgressCreateRequest } from "../types/index.ts";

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

const localDate = z
  .string(msg("date"))
  .regex(/^\d{4}-\d{2}-\d{2}$/, msg("date"));

const recitationBaseSchema = z.object({
  studentId: z.uuid(msg("student")),
  circleId: z.uuid(msg("circle")),
  teacherId: z.uuid(msg("teacher")),
  surahNumber: z.number(msg("surah")).int(msg("surah")).min(1, msg("surah")).max(114, msg("surah")),
  ayahFrom: z.number(msg("ayah")).int(msg("ayah")).min(1, msg("ayah")),
  ayahTo: z.number(msg("ayah")).int(msg("ayah")).min(1, msg("ayah")),
  grade: z.enum(recitationGrades).optional(),
  tajweedScore: z.number(msg("score")).int(msg("score")).min(0, msg("score")).max(100, msg("score")).optional(),
  teacherNotes: z.string().max(2000, msg("tooLong")).optional(),
  audioUrl: z.string().url(msg("url")).optional().or(z.literal("")),
  sessionDate: localDate,
});

/**
 * The ayah count of a known surah is a hard limit for ayahTo. Only entry is
 * checked here; a stored record that breaks it still displays.
 */
function checkAyahLimit(
  values: { surahNumber?: unknown; ayahTo?: unknown },
  ctx: z.RefinementCtx,
) {
  const surah = findSurah(values.surahNumber);
  if (surah && typeof values.ayahTo === "number" && values.ayahTo > surah.ayahCount) {
    ctx.addIssue({
      code: "custom",
      path: ["ayahTo"],
      message: i18n.t("validation.ayahAboveSurah", {
        ns: "journey",
        surah: surahName(surah.number, i18n.language),
        max: surah.ayahCount,
      }),
    });
  }
}

export const memorizationCreateSchema = recitationBaseSchema.superRefine(checkAyahLimit);

export type MemorizationCreateFormValues = z.infer<
  typeof memorizationCreateSchema
>;

export function toMemorizationCreateRequest(
  values: MemorizationCreateFormValues,
): MemorizationProgressCreateRequest {
  const body: MemorizationProgressCreateRequest = {
    studentId: values.studentId,
    circleId: values.circleId,
    teacherId: values.teacherId,
    surahNumber: values.surahNumber,
    ayahFrom: values.ayahFrom,
    ayahTo: values.ayahTo,
    sessionDate: values.sessionDate,
  };

  if (values.grade) {
    body.grade = values.grade;
  }
  if (values.tajweedScore !== undefined) {
    body.tajweedScore = values.tajweedScore;
  }
  if (values.teacherNotes) {
    body.teacherNotes = values.teacherNotes;
  }
  if (values.audioUrl) {
    body.audioUrl = values.audioUrl;
  }

  return body;
}

/** What the dialog validates; student and teacher are filled in on submit. */
export const recitationStaffFormSchema = recitationBaseSchema
  .omit({ studentId: true, teacherId: true })
  .extend({ grade: z.enum(recitationGrades, msg("grade")) })
  .superRefine(checkAyahLimit);

/** A student's own log: the grade is the teacher's to give. */
export const recitationSelfFormSchema = recitationBaseSchema
  .pick({
    circleId: true,
    surahNumber: true,
    ayahFrom: true,
    ayahTo: true,
    sessionDate: true,
  })
  .superRefine(checkAyahLimit);

export type RecitationFormValues = Omit<
  MemorizationCreateFormValues,
  "studentId" | "teacherId"
>;
