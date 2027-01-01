import { z } from "zod";

export const mosqueCreateSchema = z.object({
  name: z
    .string()
    .trim()
    .min(1, "staff:validation.required")
    .max(200, "staff:validation.maxLength|max=200"),
  city: z.string().trim().min(1, "staff:validation.required").max(100, "staff:validation.maxLength|max=100"),
  phone: z.string().trim().max(30, "staff:validation.maxLength|max=30").optional(),
  email: z
    .email("staff:validation.email")
    .max(255, "staff:validation.maxLength|max=255")
    .optional()
    .or(z.literal("")),
  logoUrl: z.string().trim().optional(),
  timezone: z
    .string()
    .trim()
    .max(50, "staff:validation.maxLength|max=50")
    .optional(),
  addressCountry: z
    .string()
    .regex(/^[A-Z]{2}$/, "staff:validation.selection")
    .optional()
    .or(z.literal("")),
  addressPostalCode: z.string().trim().max(20, "staff:validation.maxLength|max=20").optional(),
  addressStreet: z.string().trim().max(200, "staff:validation.maxLength|max=200").optional(),
  addressHouseNumber: z.string().trim().max(20, "staff:validation.maxLength|max=20").optional(),
  addressState: z.string().trim().min(1, "staff:validation.required").max(100, "staff:validation.maxLength|max=100"),
});

export type MosqueCreateFormValues = z.infer<typeof mosqueCreateSchema>;

export type MosqueCreateRequestBody = {
  name: string;
  city?: string;
  phone?: string;
  email?: string;
  logoUrl?: string;
  timezone?: string;
  addressCountry?: string;
  addressPostalCode?: string;
  addressStreet?: string;
  addressHouseNumber?: string;
  addressState?: string;
};

export function toMosqueCreateRequestBody(
  values: MosqueCreateFormValues,
): MosqueCreateRequestBody {
  const body: MosqueCreateRequestBody = { name: values.name };
  if (values.city) {
    body.city = values.city;
  }
  if (values.phone) {
    body.phone = values.phone;
  }
  if (values.email) {
    body.email = values.email;
  }
  if (values.logoUrl) {
    body.logoUrl = values.logoUrl;
  }
  if (values.timezone) {
    body.timezone = values.timezone;
  }
  if (values.addressCountry) {
    body.addressCountry = values.addressCountry;
  }
  if (values.addressPostalCode) {
    body.addressPostalCode = values.addressPostalCode;
  }
  if (values.addressStreet) {
    body.addressStreet = values.addressStreet;
  }
  if (values.addressHouseNumber) {
    body.addressHouseNumber = values.addressHouseNumber;
  }
  if (values.addressState) {
    body.addressState = values.addressState;
  }
  return body;
}
