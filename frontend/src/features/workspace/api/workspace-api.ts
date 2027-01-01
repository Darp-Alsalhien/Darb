import { ApiError, apiFetch } from "@/lib/api-client.ts";
import {
  deriveProfileStatus,
  type ProfileStatus,
} from "@/lib/navigation/post-auth.ts";
import type { ApiResponse } from "@/lib/types/api.ts";

import type { WorkspaceProfile } from "../context/workspace-provider.tsx";

const BASE_PATH = "/api/v1/me";

export const workspaceApi = {
  getProfile: async (): Promise<WorkspaceProfile | null> => {
    try {
      const response = await apiFetch<ApiResponse<WorkspaceProfile>>(
        `${BASE_PATH}/profile`,
        { auth: true },
      );
      return response.data ?? null;
    } catch (error) {
      if (error instanceof ApiError && error.status === 404) {
        return null;
      }
      throw error;
    }
  },
};

/**
 * Profile status for the login and join flows, which call the API outside the provider.
 * 404 is "unassigned" (no profile). Any other failure is "error", so the error page with retry
 * is shown instead. A 401 also ends here: the session is already cleared, so the protected
 * route sends the user to the login page.
 */
export async function loadProfileStatus(): Promise<ProfileStatus> {
  try {
    return deriveProfileStatus(await workspaceApi.getProfile(), false);
  } catch {
    return deriveProfileStatus(null, false, true);
  }
}
