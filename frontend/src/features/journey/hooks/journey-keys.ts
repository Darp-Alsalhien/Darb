export const journeyKeys = {
  all: ["journey"] as const,
  student: (studentId: string) =>
    [...journeyKeys.all, "student", studentId] as const,
  leaderboard: (circleId: string, studentId: string) =>
    [...journeyKeys.all, "leaderboard", circleId, studentId] as const,
  encouragements: (studentId: string) =>
    [...journeyKeys.all, "encouragements", studentId] as const,
};
