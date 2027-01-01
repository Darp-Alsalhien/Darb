import { useTranslation } from "react-i18next";
import { useNavigate, useParams } from "react-router-dom";

import { ErrorState } from "@/components/shared/error-state.tsx";
import { Button } from "@/components/ui/button.tsx";
import { useAuth } from "@/features/auth/hooks/use-auth.ts";
import { DEFAULT_LOCALE } from "@/i18n/index.ts";

/**
 * Shown when the profile could not be loaded. It is not onboarding: the URL stays, nothing is
 * redirected, and the user can retry or sign out.
 */
export function ProfileLoadError({ onRetry }: { onRetry: () => void }) {
  const { t } = useTranslation("auth");
  const { logout } = useAuth();
  const navigate = useNavigate();
  const { locale } = useParams<{ locale: string }>();
  const localePrefix = locale ?? DEFAULT_LOCALE;

  function handleSignOut() {
    logout();
    navigate(`/${localePrefix}/login`, { replace: true });
  }

  return (
    <div className="mx-auto flex min-h-svh max-w-xl flex-col gap-6 px-4 py-4 sm:px-8">
      <header className="flex items-center justify-end">
        <Button variant="ghost" className="min-h-11" onClick={handleSignOut}>
          {t("logout")}
        </Button>
      </header>
      <main className="flex flex-1 flex-col justify-center pb-8">
        <ErrorState onRetry={onRetry} />
      </main>
    </div>
  );
}
