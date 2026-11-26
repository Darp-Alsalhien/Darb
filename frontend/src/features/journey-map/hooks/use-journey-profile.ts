import { useQuery } from "@tanstack/react-query";

import { journeyPeersApi } from "../api/journey-peers-api.ts";
import { journeyKeys } from "./journey-keys.ts";

export function useJourneyProfile(studentId: string | null, viewerStudentId: string) {
  return useQuery({
    queryKey: journeyKeys.profile(studentId ?? "", viewerStudentId),
    queryFn: () => journeyPeersApi.fetchProfile(studentId!, viewerStudentId),
    enabled: Boolean(studentId && viewerStudentId),
  });
}
