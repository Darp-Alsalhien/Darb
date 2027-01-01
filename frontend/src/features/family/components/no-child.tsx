import { UserRoundPlusIcon } from "lucide-react";
import { useTranslation } from "react-i18next";
import { Link, useParams } from "react-router-dom";

import { EmptyState } from "@/components/shared/empty-state.tsx";
import { Button } from "@/components/ui/button.tsx";
import { DEFAULT_LOCALE } from "@/i18n/index.ts";

export function NoChildState() {
  const { t } = useTranslation("family");
  const { locale = DEFAULT_LOCALE } = useParams<{ locale: string }>();

  return (
    <EmptyState
      icon={<UserRoundPlusIcon />}
      title={t("noChild.title")}
      description={t("noChild.description")}
      action={
        <Button asChild>
          <Link to={`/${locale}/onboarding`}>{t("noChild.action")}</Link>
        </Button>
      }
    />
  );
}
