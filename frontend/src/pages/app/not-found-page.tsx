import { useTranslation } from "react-i18next";
import { Link, useParams } from "react-router-dom";

import { AppLogoLink } from "@/components/app-logo-link.tsx";
import { LocaleSwitcher } from "@/components/locale-switcher.tsx";
import { Button } from "@/components/ui/button";

export function NotFoundPage() {
  const { t, i18n } = useTranslation("app");
  const { locale } = useParams<{ locale: string }>();

  return (
    <div className="flex min-h-svh flex-col bg-background">
      <header className="flex items-center justify-between gap-3 p-4">
        <AppLogoLink size="sm" />
        <LocaleSwitcher />
      </header>
      <main className="flex flex-1 flex-col items-center justify-center gap-4 p-6 text-center">
        <p className="font-serif text-6xl font-semibold text-primary" aria-hidden>
          404
        </p>
        <h1 className="text-3xl">{t("notFound.title")}</h1>
        <p className="max-w-prose text-muted-foreground">
          {t("notFound.description")}
        </p>
        <Button asChild className="min-h-11">
          <Link to={`/${locale ?? i18n.language}/dashboard`}>
            {t("notFound.home")}
          </Link>
        </Button>
      </main>
    </div>
  );
}
