import { z } from "zod";

export const loginSchema = z.object({
  email: z.email("auth:validation.emailInvalid"),
  password: z.string().min(1, "auth:validation.passwordRequired"),
});

export type LoginFormValues = z.infer<typeof loginSchema>;

export type LoginRequestBody = {
  email: string;
  password: string;
};
