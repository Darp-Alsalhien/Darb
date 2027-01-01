import { z } from "zod";

const registerRoles = [
  "student",
  "teacher",
  "parent",
  "mosque_admin",
] as const;

const genders = ["MALE", "FEMALE"] as const;

export const registerSchema = z
  .object({
    fullName: z
      .string()
      .trim()
      .min(1, "auth:validation.fullNameRequired")
      .max(150, "staff:validation.maxLength|max=150"),
    email: z
      .email("auth:validation.emailInvalid")
      .max(255, "staff:validation.maxLength|max=255"),
    phone: z
      .string()
      .trim()
      .max(30, "staff:validation.maxLength|max=30")
      .optional()
      .or(z.literal("")),
    password: z
      .string()
      .min(8, "auth:validation.passwordMin|min=8")
      .max(128, "auth:validation.passwordMax|max=128"),
    confirmPassword: z.string().min(1, "auth:validation.confirmPasswordRequired"),
    role: z.enum(registerRoles).optional().default("student"),
    gender: z.enum(genders).optional(),
    dateOfBirth: z
      .string()
      .regex(/^\d{4}-\d{2}-\d{2}$/, "auth:validation.dateOfBirthInvalid")
      .optional()
      .or(z.literal("")),
  })
  .refine((data) => data.password === data.confirmPassword, {
    message: "auth:validation.confirmPasswordMismatch",
    path: ["confirmPassword"],
  });

export type RegisterFormValues = z.infer<typeof registerSchema>;

export type RegisterRequestBody = {
  fullName: string;
  email: string;
  password: string;
  phone?: string;
  role?: (typeof registerRoles)[number];
  gender?: (typeof genders)[number];
  dateOfBirth?: string;
};

export function toRegisterRequestBody(
  values: RegisterFormValues,
): RegisterRequestBody {
  const body: RegisterRequestBody = {
    fullName: values.fullName,
    email: values.email,
    password: values.password,
  };
  if (values.phone) {
    body.phone = values.phone;
  }
  if (values.role) {
    body.role = values.role;
  }
  if (values.gender) {
    body.gender = values.gender;
  }
  if (values.dateOfBirth) {
    body.dateOfBirth = values.dateOfBirth;
  }
  return body;
}
