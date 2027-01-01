import {
  getDefaultLandingPath,
  getNavItemsForRole,
} from "@/lib/navigation/app-nav.ts";

import type { WorkspaceProfile } from "@/features/workspace/context/workspace-provider.tsx";

/**
 * "error": the profile could not be loaded (server, network, timeout). It is not "unassigned":
 * routing keeps the user where they are and the error page offers a retry.
 */
export type ProfileStatus = "unknown" | "assigned" | "unassigned" | "pending" | "error";

export function deriveProfileStatus(
  profile: WorkspaceProfile | null,
  isLoading: boolean,
  loadFailed = false,
): ProfileStatus {
  if (isLoading) return "unknown";
  if (!profile) return loadFailed ? "error" : "unassigned";
  if (profile.membershipStatus === "PENDING") return "pending";
  if (profile.mosqueId || (profile.parentStudentIds?.length ?? 0) > 0) {
    return "assigned";
  }
  if (profile.membershipStatus === "ASSIGNED" && profile.profileId) {
    return "assigned";
  }
  return "unassigned";
}

function stripLocalePrefix(path: string): string {
  return path.replace(/^\/[a-z]{2}(?=\/)/, "") || path;
}

export function isPathAllowedForRole(role: string, path: string): boolean {
  const normalized = stripLocalePrefix(path);
  const allowed = getNavItemsForRole(role).map((item) => item.href);
  // Reachable without a nav entry of their own.
  if (role === "PARENT" && normalized.startsWith("/family/")) return true;
  return allowed.some(
    (href) => normalized === href || normalized.startsWith(`${href}/`),
  );
}

// ponytail: single post-auth destination resolver
export function resolvePostAuthPath(options: {
  locale: string;
  role: string;
  profileStatus: ProfileStatus;
  returnTo?: string | null;
  inviteCode?: string | null;
  roleHint?: string | null;
}): string | null {
  const { locale, role, profileStatus, returnTo, inviteCode, roleHint } =
    options;

  if (profileStatus === "unknown") return null;

  const onboardingParams = new URLSearchParams();
  if (inviteCode) onboardingParams.set("code", inviteCode);
  if (roleHint) onboardingParams.set("role", roleHint);
  const onboardingQuery = onboardingParams.toString();
  const onboardingUrl = `/${locale}/onboarding${onboardingQuery ? `?${onboardingQuery}` : ""}`;

  // A failed load with a join intent goes to onboarding, where the intent is used and the error
  // page (with retry) is shown as well, so the invite code survives the retry.
  if (profileStatus === "error" && (inviteCode || roleHint)) return onboardingUrl;

  // Any other failed load goes to the usual landing page, where the error page offers a retry.
  if (profileStatus === "assigned" || profileStatus === "error") {
    if (returnTo && isPathAllowedForRole(role, returnTo)) {
      return returnTo.startsWith("/") ? returnTo : `/${locale}${returnTo}`;
    }
    return `/${locale}${getDefaultLandingPath(role)}`;
  }

  if (profileStatus === "pending") {
    return `/${locale}/onboarding?state=pending`;
  }

  return onboardingUrl;
}

export const JOIN_INTENT_KEY = "darb.joinIntent";

export function saveJoinIntent(code: string, role: string): void {
  sessionStorage.setItem(JOIN_INTENT_KEY, JSON.stringify({ code, role }));
}

export function consumeJoinIntent(): { code: string; role: string } | null {
  const raw = sessionStorage.getItem(JOIN_INTENT_KEY);
  if (!raw) return null;
  sessionStorage.removeItem(JOIN_INTENT_KEY);
  try {
    const parsed = JSON.parse(raw) as { code?: string; role?: string };
    if (parsed.code && parsed.role) {
      return { code: parsed.code, role: parsed.role };
    }
  } catch {
    return null;
  }
  return null;
}
