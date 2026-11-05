import { useQuery } from "@tanstack/react-query";

import { journeyPeersApi } from "../api/journey-peers-api.ts";
import { journeyKeys } from "./journey-keys.ts";

export function useJourneyPeers(viewerStudentId: string | undefined) {
  return useQuery({
    queryKey: journeyKeys.peers(viewerStudentId ?? ""),
    queryFn: () => journeyPeersApi.fetchPeers(viewerStudentId!),
    enabled: Boolean(viewerStudentId),
  });
}
