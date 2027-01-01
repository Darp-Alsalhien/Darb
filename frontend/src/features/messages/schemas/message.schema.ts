import { z } from "zod";

export const messageCreateSchema = z.object({
  senderId: z.uuid("staff:validation.selection").optional(),
  receiverId: z.uuid("staff:validation.selection"),
  circleId: z.uuid("staff:validation.selection"),
  content: z.string().trim().min(1, "staff:validation.required"),
});

export type MessageCreateBody = z.infer<typeof messageCreateSchema>;
