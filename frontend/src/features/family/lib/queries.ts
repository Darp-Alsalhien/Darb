import { useAttendanceByStudent } from "@/features/attendance/hooks/use-attendance.ts";
import {
  useAllGoalsByStudent,
} from "@/features/goals/hooks/use-goals.ts";
import type { GoalResponse } from "@/features/goals/types/index.ts";
import { todayLocalIso } from "@/lib/format/dates.ts";

export function useChildAttendance(studentId: string) {
  return useAttendanceByStudent(studentId, { page: 0, size: 200, sort: "sessionDate,desc" });
}

export function useChildGoals(studentId: string) {
  return useAllGoalsByStudent(studentId);
}

export function isOverdue(goal: GoalResponse): boolean {
  if (goal.status === "OVERDUE") return true;
  return goal.status === "IN_PROGRESS" && !!goal.dueDate && goal.dueDate < todayLocalIso();
}
