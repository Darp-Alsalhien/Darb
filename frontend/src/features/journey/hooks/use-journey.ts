import type { PathWorld } from "@/components/living-path/index.ts";
import { useMutation, useQuery, useQueryClient } from "@tanstack/react-query";

import type { Journey } from "../types/index.ts";

import { journeyApi } from "../api/journey-api.ts";
import { journeyKeys } from "./journey-keys.ts";

export function useJourney(studentId: string | undefined) {
  return useQuery({
    queryKey: journeyKeys.student(studentId ?? ""),
    queryFn: () => journeyApi.getJourney(studentId!),
    enabled: !!studentId,
  });
}

/** Parents must pass their child's studentId; students may omit it. */
export function useLeaderboard(
  circleId: string | undefined,
  studentId?: string,
) {
  return useQuery({
    queryKey: journeyKeys.leaderboard(circleId ?? "", studentId ?? ""),
    queryFn: () => journeyApi.getLeaderboard(circleId!, studentId),
    enabled: !!circleId,
  });
}

export function useEncouragements(studentId: string | undefined) {
  return useQuery({
    queryKey: journeyKeys.encouragements(studentId ?? ""),
    queryFn: () => journeyApi.getEncouragements(studentId!),
    enabled: !!studentId,
  });
}

/** Shows the chosen world at once and puts the old one back if saving fails. */
export function useSetPathWorld(studentId: string, onError: () => void) {
  const queryClient = useQueryClient();
  const queryKey = journeyKeys.student(studentId);
  const setWorld = (pathWorld: PathWorld | undefined) =>
    queryClient.setQueryData<Journey>(queryKey, (old) =>
      old ? { ...old, pathWorld } : old,
    );

  return useMutation({
    mutationFn: journeyApi.setWorld,
    onMutate: async (world) => {
      await queryClient.cancelQueries({ queryKey });
      const previous = queryClient.getQueryData<Journey>(queryKey)?.pathWorld;
      setWorld(world);
      return { previous };
    },
    onError: (_error, _world, context) => {
      setWorld(context?.previous);
      onError();
    },
    onSettled: () => queryClient.invalidateQueries({ queryKey }),
  });
}
