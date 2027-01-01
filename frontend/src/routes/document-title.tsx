import { useEffect } from "react";
import { useTranslation } from "react-i18next";
import { useMatches } from "react-router-dom";

/** Sets document.title from the deepest matched route's `handle.titleKey`. */
export function DocumentTitle() {
  const { t } = useTranslation(["app", "auth", "common"]);
  const matches = useMatches();
  const titleKey = matches
    .map((match) => (match.handle as { titleKey?: string } | undefined)?.titleKey)
    .filter(Boolean)
    .at(-1);
  const appName = t("common:appName");
  const title = titleKey ? `${t(titleKey)} · ${appName}` : appName;

  useEffect(() => {
    document.title = title;
  }, [title]);

  return null;
}
