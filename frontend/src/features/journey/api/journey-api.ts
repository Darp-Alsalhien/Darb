import type { PathWorld } from "@/components/living-path/index.ts";
import { fetchData, mutateData } from "@/lib/api/pagination.ts";

import type {
  Encouragement,
  Journey,
  Leaderboard,
} from "../types/index.ts";

export const journeyApi = {
  getJourney(studentId: string) {
    return fetchData<Journey>(`/api/v1/journey/student/${studentId}`);
  },

  setWorld(world: PathWorld) {
    return mutateData<Journey>("/api/v1/journey/me/world", {
      method: "PUT",
      body: JSON.stringify({ world }),
    });
  },

  getLeaderboard(circleId: string, studentId?: string) {
    const query = studentId ? `?studentId=${encodeURIComponent(studentId)}` : "";
    return fetchData<Leaderboard>(
      `/api/v1/journey/circle/${circleId}/leaderboard${query}`,
    );
  },

  getEncouragements(studentId: string) {
    return fetchData<Encouragement[]>(
      `/api/v1/encouragements/student/${studentId}`,
    );
  },
};
