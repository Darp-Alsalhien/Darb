import { z } from "zod";

export const changePasswordSchema = z.object({
  currentPassword: z.string().min(1, "auth:validation.currentPasswordRequired"),
  newPassword: z
    .string()
    .min(8, "auth:validation.passwordMin|min=8")
    .max(128, "auth:validation.passwordMax|max=128"),
});

export type ChangePasswordFormValues = z.infer<typeof changePasswordSchema>;

export type ChangePasswordRequestBody = {
  currentPassword: string;
  newPassword: string;
};
