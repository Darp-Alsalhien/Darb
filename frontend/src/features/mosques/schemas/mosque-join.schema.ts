import { z } from "zod";

export const mosqueJoinSchema = z.object({
  inviteCode: z
    .string()
    .trim()
    .min(8, "staff:validation.minLength|min=8")
    .max(32, "staff:validation.maxLength|max=32"),
});

export type MosqueJoinFormValues = z.infer<typeof mosqueJoinSchema>;

export type MosqueJoinRequestBody = {
  inviteCode: string;
};

export function toMosqueJoinRequestBody(
  values: MosqueJoinFormValues,
): MosqueJoinRequestBody {
  return { inviteCode: values.inviteCode.trim() };
}
