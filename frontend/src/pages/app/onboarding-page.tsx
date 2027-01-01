import { Navigate, useNavigate, useParams, useSearchParams } from "react-router-dom";
import { useTranslation } from "react-i18next";

import { PageHeader } from "@/components/shared/page-header.tsx";
import type { ReactNode } from "react";

import { LocaleSwitcher } from "@/components/locale-switcher.tsx";
import { Button } from "@/components/ui/button.tsx";
import { Skeleton } from "@/components/ui/skeleton.tsx";
import { useAuth } from "@/features/auth/hooks/use-auth.ts";
import { MemberOnboarding } from "@/features/mosques/components/member-onboarding.tsx";
import { MosqueAdminOnboarding } from "@/features/mosques/components/mosque-admin-onboarding.tsx";
import { ParentOnboarding } from "@/features/mosques/components/parent-onboarding.tsx";
import { ProfileLoadError } from "@/features/workspace/components/profile-load-error.tsx";
import { useWorkspace } from "@/features/workspace/context/workspace-provider.tsx";
import { DEFAULT_LOCALE } from "@/i18n/index.ts";
import { getDefaultLandingPath } from "@/lib/navigation/app-nav.ts";

function OnboardingFrame({ onSignOut, children }: { onSignOut: () => void; children: ReactNode }) {
  const { t } = useTranslation("auth");

  return (
    <div className="mx-auto flex min-h-svh max-w-xl flex-col gap-6 px-4 py-4 sm:px-8">
      <header className="flex items-center justify-between gap-3">
        <LocaleSwitcher />
        <Button variant="ghost" className="min-h-11" onClick={onSignOut}>
          {t("logout")}
        </Button>
      </header>
      <main className="auth-stagger flex flex-1 flex-col justify-center gap-6 pb-8">{children}</main>
    </div>
  );
}

export function OnboardingPage() {
  const { t } = useTranslation(["app", "auth"]);
  const { user, logout } = useAuth();
  const { profile, profileStatus, isLoading, refreshProfile } = useWorkspace();
  const navigate = useNavigate();
  const { locale } = useParams<{ locale: string }>();
  const [searchParams] = useSearchParams();
  const localePrefix = locale ?? DEFAULT_LOCALE;
  const role = user?.role.toUpperCase().replace(/-/g, "_") ?? "";

  function handleLogout() {
    logout();
    navigate(`/${locale}/login`);
  }

  if (!user) return null;

  if (isLoading || profileStatus === "unknown") {
    return (
      <OnboardingFrame onSignOut={handleLogout}>
        <Skeleton className="h-10 w-64" />
        <Skeleton className="h-48 w-full" />
      </OnboardingFrame>
    );
  }

  // A failed profile load is not "no mosque": show the error with retry, never the cards below.
  if (profileStatus === "error") {
    return <ProfileLoadError onRetry={() => void refreshProfile()} />;
  }

  if (profileStatus === "assigned") {
    return (
      <Navigate
        to={`/${localePrefix}${getDefaultLandingPath(user.role)}`}
        replace
      />
    );
  }

  async function finishOnboarding() {
    await refreshProfile();
    navigate(`/${localePrefix}${getDefaultLandingPath(user!.role)}`, {
      replace: true,
    });
  }

  if (role === "MOSQUE_ADMIN") {
    return (
      <OnboardingFrame onSignOut={handleLogout}>
        <PageHeader
          title={t("onboarding.title")}
          description={t("onboarding.mosqueAdmin.description")}
        />
        <MosqueAdminOnboarding
          onComplete={() => {
            void finishOnboarding();
          }}
        />
      </OnboardingFrame>
    );
  }

  if (role === "TEACHER" || role === "STUDENT") {
    const initialCode = searchParams.get("code") ?? undefined;
    const isPending =
      profileStatus === "pending" || searchParams.get("state") === "pending";

    return (
      <OnboardingFrame onSignOut={handleLogout}>
        <PageHeader
          title={t("onboarding.title")}
          description={t("onboarding.description", {
            role: t(`auth:roles.${user.role.toLowerCase().replace(/-/g, "_")}`),
          })}
        />
        <MemberOnboarding
          role={role}
          initialCode={initialCode}
          isPending={isPending}
          pendingMosqueName={profile?.pendingMosqueName}
          onComplete={() => {
            void finishOnboarding();
          }}
        />
      </OnboardingFrame>
    );
  }

  if (role === "PARENT") {
    return (
      <OnboardingFrame onSignOut={handleLogout}>
        <PageHeader
          title={t("onboarding.parentTitle", { ns: "staff" })}
          description={t("onboarding.parentDescription", { ns: "staff" })}
        />
        <ParentOnboarding
          onComplete={() => {
            void finishOnboarding();
          }}
        />
      </OnboardingFrame>
    );
  }

  return null;
}
