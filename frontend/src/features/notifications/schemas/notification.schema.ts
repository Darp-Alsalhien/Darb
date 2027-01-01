import { z } from "zod";

const notificationChannels = [
  "IN_APP",
  "SMS",
  "EMAIL",
  "PUSH",
] as const;

const notificationStatuses = [
  "PENDING",
  "SENT",
  "DELIVERED",
  "FAILED",
  "READ",
] as const;

export const notificationCreateSchema = z.object({
  mosqueId: z.uuid("staff:validation.selection"),
  recipientUserId: z.uuid("staff:validation.selection"),
  senderUserId: z.uuid("staff:validation.selection").optional(),
  title: z
    .string()
    .trim()
    .min(1, "staff:validation.required")
    .max(255, "staff:validation.maxLength|max=255"),
  body: z.string().trim().min(1, "staff:validation.required"),
  channel: z.enum(notificationChannels),
  status: z.enum(notificationStatuses).optional(),
  metadata: z.string().optional(),
});

export type NotificationCreateBody = z.infer<typeof notificationCreateSchema>;
