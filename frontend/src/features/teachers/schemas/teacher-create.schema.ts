import { z } from "zod";

export const teacherCreateSchema = z.object({
  userId: z.uuid("staff:validation.selection"),
  mosqueId: z.uuid("staff:validation.selection"),
  specialization: z
    .string()
    .trim()
    .max(200, "staff:validation.maxLength|max=200")
    .optional(),
  bio: z.string().trim().optional(),
  yearsExperience: z
    .number()
    .int("staff:validation.wholeNumber")
    .min(0, "staff:validation.notNegative")
    .optional(),
  ijazahChain: z
    .string()
    .trim()
    .max(255, "staff:validation.maxLength|max=255")
    .optional(),
});

export type TeacherCreateFormValues = z.infer<typeof teacherCreateSchema>;

export type TeacherCreateRequestBody = {
  userId: string;
  mosqueId: string;
  specialization?: string;
  bio?: string;
  yearsExperience?: number;
  ijazahChain?: string;
};

export function toTeacherCreateRequestBody(
  values: TeacherCreateFormValues,
): TeacherCreateRequestBody {
  const body: TeacherCreateRequestBody = {
    userId: values.userId,
    mosqueId: values.mosqueId,
  };
  if (values.specialization) {
    body.specialization = values.specialization;
  }
  if (values.bio) {
    body.bio = values.bio;
  }
  if (values.yearsExperience !== undefined) {
    body.yearsExperience = values.yearsExperience;
  }
  if (values.ijazahChain) {
    body.ijazahChain = values.ijazahChain;
  }
  return body;
}
