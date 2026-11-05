import { MoonIcon, SunIcon } from "lucide-react";
import { useTranslation } from "react-i18next";

import { Button } from "@/components/ui/button.tsx";

import { useAppTheme } from "./use-app-theme.ts";

export function AppThemeToggle() {
  const { t } = useTranslation("app");
  const [theme, setTheme] = useAppTheme();
  const next = theme === "dark" ? "light" : "dark";

  return (
    <Button
      type="button"
      variant="outline"
      size="sm"
      aria-label={
        next === "dark"
          ? t("settings.appThemeDark")
          : t("settings.appThemeLight")
      }
      title={t("settings.appTheme")}
      onClick={() => setTheme(next)}
    >
      {theme === "dark" ? (
        <SunIcon data-icon="inline-start" />
      ) : (
        <MoonIcon data-icon="inline-start" />
      )}
      <span className="hidden sm:inline">
        {theme === "dark"
          ? t("settings.appThemeLight")
          : t("settings.appThemeDark")}
      </span>
    </Button>
  );
}
