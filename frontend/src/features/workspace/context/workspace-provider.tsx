import {
  createContext,
  useCallback,
  useContext,
  useEffect,
  useMemo,
  useState,
  type ReactNode,
} from "react";

import { useAuth } from "@/features/auth/hooks/use-auth.ts";
import {
  deriveProfileStatus,
  type ProfileStatus,
} from "@/lib/navigation/post-auth.ts";
import type { UserRole } from "@/lib/types/api.ts";

import { workspaceApi } from "../api/workspace-api.ts";

export type MembershipStatus = "ASSIGNED" | "PENDING" | "NONE";

export interface WorkspaceProfile {
  profileId: string;
  mosqueId: string | null;
  teacherId?: string;
  studentId?: string;
  parentStudentIds?: string[];
  membershipStatus?: MembershipStatus;
  mosqueName?: string | null;
  pendingMosqueName?: string | null;
}

export interface WorkspaceContextValue {
  profile: WorkspaceProfile | null;
  mosqueId: string | null;
  profileStatus: ProfileStatus;
  isLoading: boolean;
  needsOnboarding: boolean;
  refreshProfile: () => Promise<void>;
}

const WorkspaceContext = createContext<WorkspaceContextValue | null>(null);

const ROLES_NEEDING_PROFILE: UserRole[] = [
  "MOSQUE_ADMIN",
  "TEACHER",
  "STUDENT",
  "PARENT",
];

export function WorkspaceProvider({ children }: { children: ReactNode }) {
  const { user, isAuthenticated } = useAuth();
  const [profile, setProfile] = useState<WorkspaceProfile | null>(null);
  // Derived loading: auth user present but profile fetch not finished for that userId
  const [loadedForUserId, setLoadedForUserId] = useState<string | null>(null);

  const activeUserId = isAuthenticated && user ? user.userId : null;
  const isLoading = activeUserId !== null && loadedForUserId !== activeUserId;
  // Hide stale profile until fetch completes for the current user
  const visibleProfile =
    activeUserId && loadedForUserId === activeUserId ? profile : null;

  const refreshProfile = useCallback(async () => {
    if (!user) {
      setProfile(null);
      setLoadedForUserId(null);
      return;
    }

    const userId = user.userId;
    setLoadedForUserId(null);
    try {
      const resolved = await workspaceApi.getProfile();
      setProfile(resolved);
    } catch {
      setProfile(null);
    } finally {
      setLoadedForUserId(userId);
    }
  }, [user]);

  useEffect(() => {
    if (!activeUserId) return;

    let cancelled = false;
    void (async () => {
      try {
        const resolved = await workspaceApi.getProfile();
        if (!cancelled) {
          setProfile(resolved);
          setLoadedForUserId(activeUserId);
        }
      } catch {
        if (!cancelled) {
          setProfile(null);
          setLoadedForUserId(activeUserId);
        }
      }
    })();

    return () => {
      cancelled = true;
    };
  }, [activeUserId]);

  const profileStatus = useMemo(
    () => deriveProfileStatus(visibleProfile, isLoading),
    [visibleProfile, isLoading],
  );

  const needsOnboarding = useMemo(() => {
    if (!user || !isAuthenticated) return false;
    const role = user.role.toUpperCase().replace(/-/g, "_") as UserRole;
    if (!ROLES_NEEDING_PROFILE.includes(role)) return false;
    return profileStatus === "unassigned" || profileStatus === "pending";
  }, [user, isAuthenticated, profileStatus]);

  const value = useMemo<WorkspaceContextValue>(
    () => ({
      profile: visibleProfile,
      mosqueId: visibleProfile?.mosqueId ?? null,
      profileStatus,
      isLoading,
      needsOnboarding,
      refreshProfile,
    }),
    [visibleProfile, profileStatus, isLoading, needsOnboarding, refreshProfile],
  );

  return (
    <WorkspaceContext.Provider value={value}>{children}</WorkspaceContext.Provider>
  );
}

// useWorkspace is a hook, not a component; co-located with the provider contract
// eslint-disable-next-line react-refresh/only-export-components
export function useWorkspace(): WorkspaceContextValue {
  const context = useContext(WorkspaceContext);
  if (!context) {
    throw new Error("useWorkspace must be used within WorkspaceProvider");
  }
  return context;
}
