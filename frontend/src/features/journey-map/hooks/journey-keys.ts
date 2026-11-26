export const journeyKeys = {
  all: ["journey"] as const,
  peers: (viewerStudentId: string) =>
    [...journeyKeys.all, "peers", viewerStudentId] as const,
  profile: (studentId: string, viewerStudentId: string) =>
    [...journeyKeys.all, "profile", studentId, viewerStudentId] as const,
};
