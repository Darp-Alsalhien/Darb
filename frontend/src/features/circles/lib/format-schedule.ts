import type { CircleResponse } from "@/features/circles/types/index.ts";

export function formatSchedule(circle: CircleResponse): string {
  const days = circle.daysOfWeek ?? "—";
  const start = circle.startTime?.slice(0, 5) ?? "—";
  const end = circle.endTime?.slice(0, 5) ?? "—";
  return `${days} · ${start}–${end}`;
}
