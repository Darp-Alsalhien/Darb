import { z } from "zod";

import i18n from "@/i18n/index.ts";

import type { AchievementCreateRequest } from "../types/index.ts";

const msg = (key: string) => ({
  error: () => i18n.t(`validation.${key}`, { ns: "journey" }),
});

const achievementTypes = [
  "MEMORIZATION",
  "ATTENDANCE",
  "RECITATION",
  "COMPETITION",
  "MILESTONE",
] as const;

const localDate = z
  .string(msg("date"))
  .regex(/^\d{4}-\d{2}-\d{2}$/, msg("date"));

export const achievementCreateSchema = z.object({
  studentId: z.uuid(msg("student")),
  mosqueId: z.uuid(msg("mosque")),
  type: z.enum(achievementTypes),
  title: z.string(msg("title")).trim().min(1, msg("title")).max(200, msg("title")),
  description: z.string().max(2000, msg("tooLong")).optional(),
  badgeUrl: z.string().url(msg("url")).optional().or(z.literal("")),
  awardedBy: z.uuid().optional(),
  awardedDate: localDate.optional(),
});

export type AchievementCreateFormValues = z.infer<
  typeof achievementCreateSchema
>;

export function toAchievementCreateRequest(
  values: AchievementCreateFormValues,
): AchievementCreateRequest {
  const body: AchievementCreateRequest = {
    studentId: values.studentId,
    mosqueId: values.mosqueId,
    type: values.type,
    title: values.title,
  };

  if (values.description) {
    body.description = values.description;
  }
  if (values.badgeUrl) {
    body.badgeUrl = values.badgeUrl;
  }
  if (values.awardedBy) {
    body.awardedBy = values.awardedBy;
  }
  if (values.awardedDate) {
    body.awardedDate = values.awardedDate;
  }

  return body;
}
