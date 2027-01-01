import { useEffect } from "react";
import { useTranslation } from "react-i18next";
import { useRouteError } from "react-router-dom";

import { Button } from "@/components/ui/button";

export function RouteError() {
  const { t } = useTranslation(["app", "common"]);
  const error = useRouteError();

  useEffect(() => {
    console.error(error);
    document.title = `${t("routeError.title")} · ${t("common:appName")}`;
  }, [error, t]);

  return (
    <main
      role="alert"
      className="flex min-h-svh flex-col items-center justify-center gap-4 bg-background p-6 text-center"
    >
      <h1 className="text-3xl">{t("routeError.title")}</h1>
      <p className="max-w-prose text-muted-foreground">
        {t("routeError.description")}
      </p>
      {/* A full reload also recovers from a lazy chunk that failed to download. */}
      <Button className="min-h-11" onClick={() => window.location.reload()}>
        {t("routeError.retry")}
      </Button>
    </main>
  );
}
