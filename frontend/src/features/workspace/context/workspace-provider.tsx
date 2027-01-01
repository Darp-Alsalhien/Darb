import {
  createContext,
  useCallback,
  useContext,
  useEffect,
  useMemo,
  useRef,
  useState,
  type ReactNode,
} from "react";

import { useAuth } from "@/features/auth/hooks/use-auth.ts";
import { ApiError } from "@/lib/api-client.ts";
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
  /** The last profile request failed (not a 404 "no profile"). A profile loaded earlier is kept. */
  profileError: boolean;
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

/** A profile answer, kept with the account and role it was loaded for. */
interface LoadedProfile {
  key: string;
  profile: WorkspaceProfile | null;
  error: boolean;
}

export function WorkspaceProvider({ children }: { children: ReactNode }) {
  const { user, isAuthenticated } = useAuth();
  // Only the account and the role select the profile. A token refresh builds a new user object
  // with the same account, so it changes nothing here and the pages stay as they are.
  const profileKey = isAuthenticated && user ? `${user.userId}|${user.role}` : null;

  const [loaded, setLoaded] = useState<LoadedProfile | null>(null);
  const [loadingKey, setLoadingKey] = useState<string | null>(null);
  const [trackedKey, setTrackedKey] = useState(profileKey);
  const currentKeyRef = useRef(profileKey);
  const requestSeqRef = useRef(0);

  if (trackedKey !== profileKey) {
    // The account or the role changed: nothing loaded for the previous one is used for the next.
    setTrackedKey(profileKey);
    setLoaded(null);
    setLoadingKey(null);
  }

  const loadProfile = useCallback(async (key: string) => {
    const seq = ++requestSeqRef.current;
    try {
      const resolved = await workspaceApi.getProfile();
      // An answer for an account that is no longer current, or a superseded request, is dropped.
      if (seq !== requestSeqRef.current || currentKeyRef.current !== key) return;
      setLoaded({ key, profile: resolved, error: false });
    } catch (error) {
      if (seq !== requestSeqRef.current || currentKeyRef.current !== key) return;
      if (error instanceof ApiError && error.status === 401) {
        // The session layer owns 401s: the user is signed out, so there is no profile to show.
        setLoaded({ key, profile: null, error: false });
      } else {
        // Server, network or timeout: this is not "no profile". A profile already loaded for this
        // account is kept.
        setLoaded((previous) => ({
          key,
          profile: previous?.key === key ? previous.profile : null,
          error: true,
        }));
      }
    } finally {
      if (seq === requestSeqRef.current) {
        setLoadingKey(null);
      }
    }
  }, []);

  useEffect(() => {
    currentKeyRef.current = profileKey;
    if (profileKey !== null) {
      void (async () => {
        await loadProfile(profileKey);
      })();
    }
  }, [profileKey, loadProfile]);

  /**
   * Reloads the profile on request (onboarding, retry). A profile already shown stays on screen
   * while this runs; the skeleton only replaces a view with nothing loaded yet.
   */
  const refreshProfile = useCallback(async () => {
    if (profileKey === null) return;
    setLoadingKey(profileKey);
    await loadProfile(profileKey);
  }, [loadProfile, profileKey]);

  // The profile shown is the one loaded for the current account and role, or nothing.
  const ownLoaded = loaded !== null && loaded.key === profileKey ? loaded : null;
  const profile = ownLoaded?.profile ?? null;
  const profileError = ownLoaded?.error ?? false;
  // The skeleton waits for the first answer, or for a retry while no profile is shown.
  const isLoading =
    profileKey !== null &&
    (ownLoaded === null || (profile === null && loadingKey === profileKey));

  const profileStatus = useMemo(
    () => deriveProfileStatus(profile, isLoading, profileError),
    [profile, isLoading, profileError],
  );

  const needsOnboarding = useMemo(() => {
    if (!user || !isAuthenticated) return false;
    const role = user.role.toUpperCase().replace(/-/g, "_") as UserRole;
    if (!ROLES_NEEDING_PROFILE.includes(role)) return false;
    return profileStatus === "unassigned" || profileStatus === "pending";
  }, [user, isAuthenticated, profileStatus]);

  const value = useMemo<WorkspaceContextValue>(
    () => ({
      profile,
      mosqueId: profile?.mosqueId ?? null,
      profileStatus,
      isLoading,
      profileError,
      needsOnboarding,
      refreshProfile,
    }),
    [profile, profileStatus, isLoading, profileError, needsOnboarding, refreshProfile],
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
