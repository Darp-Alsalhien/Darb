import { lazy, Suspense, type ReactNode } from "react";
import { Navigate, useLocation, useParams } from "react-router-dom";

import { Skeleton } from "@/components/ui/skeleton";
import { ProfileLoadError } from "@/features/workspace/components/profile-load-error.tsx";
import { useWorkspace } from "@/features/workspace/context/workspace-provider.tsx";
import { DEFAULT_LOCALE } from "@/i18n/index.ts";

const ONBOARDING_PATH = "/onboarding";

// Signed-in chrome (sidebar, menus, tooltips) stays out of the sign-in download.
const AppShell = lazy(() =>
  import("@/components/app-shell/app-shell.tsx").then((m) => ({ default: m.AppShell })),
);

type AppLayoutProps = {
  children: ReactNode;
};

export function AppLayout({ children }: AppLayoutProps) {
  const { isLoading, needsOnboarding, profile, profileError, refreshProfile } = useWorkspace();
  const { locale } = useParams<{ locale: string }>();
  const location = useLocation();
  const localePrefix = locale ?? DEFAULT_LOCALE;
  const onboardingFullPath = `/${localePrefix}${ONBOARDING_PATH}`;

  const shellFallback = (
    <div className="flex min-h-svh flex-col gap-4 bg-background p-8">
      <Skeleton className="h-10 w-48" />
      <Skeleton className="h-6 w-72" />
      <Skeleton className="h-40 w-full" />
    </div>
  );

  // Also covers the retry: while it runs, the loading skeleton is shown.
  if (isLoading) return shellFallback;

  if (!profile && profileError) {
    return <ProfileLoadError onRetry={() => void refreshProfile()} />;
  }

  if (needsOnboarding && location.pathname !== onboardingFullPath) {
    return <Navigate to={onboardingFullPath} replace />;
  }

  if (location.pathname === onboardingFullPath) {
    return children;
  }

  return (
    <Suspense fallback={shellFallback}>
      <AppShell>{children}</AppShell>
    </Suspense>
  );
}
