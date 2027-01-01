import { BookOpenIcon, CircleDotIcon, FileTextIcon } from "lucide-react";
import { useTranslation } from "react-i18next";
import { Link, useParams } from "react-router-dom";

import { ErrorState } from "@/components/shared/error-state.tsx";
import { Button } from "@/components/ui/button.tsx";
import { Card } from "@/components/ui/card.tsx";
import { Skeleton } from "@/components/ui/skeleton.tsx";
import { EncourageButton } from "@/features/family/components/encourage-button.tsx";
import { NoChildState } from "@/features/family/components/no-child.tsx";
import { useMyChildren } from "@/features/parent-students/hooks/use-parent-students.ts";
import { DEFAULT_LOCALE } from "@/i18n/index.ts";

export function ParentChildrenView() {
  const { t } = useTranslation("family");
  const { locale = DEFAULT_LOCALE } = useParams<{ locale: string }>();
  const children = useMyChildren();

  if (children.data === undefined) {
    return children.isError ? (
      <ErrorState description={t("children.error")} onRetry={() => void children.refetch()} />
    ) : (
      <div className="grid gap-4 md:grid-cols-2">
        <Skeleton className="h-64 w-full" />
        <Skeleton className="h-64 w-full" />
      </div>
    );
  }
  if (children.data.length === 0) return <NoChildState />;

  return (
    <ul className="grid gap-4 md:grid-cols-2 2xl:grid-cols-3">
      {children.data.map((child) => {
        const name = child.fullName ?? "";
        const links = [
          { to: `memorization/student/${child.id}`, icon: BookOpenIcon, label: t("roster.memorization") },
          { to: `goals/student/${child.id}`, icon: CircleDotIcon, label: t("roster.goals") },
          { to: `students/${child.id}`, icon: FileTextIcon, label: t("roster.record") },
        ];
        return (
          <li key={child.id} className="min-w-0">
            <Card className="h-full min-w-0 gap-4 p-4 sm:p-5">
              <div className="flex min-w-0 flex-col gap-1">
                <h2 className="text-2xl leading-snug wrap-break-word">
                  <bdi>{name}</bdi>
                </h2>
                <p className="text-sm wrap-break-word text-muted-foreground">
                  <bdi>{child.mosqueName}</bdi>
                </p>
              </div>
              <p className="font-serif text-xl font-semibold lining-nums">
                {t("card.juz", { done: child.memorizedJuz ?? 0, total: 30 })}
              </p>
              <ul className="flex flex-wrap gap-2">
                {links.map((link) => (
                  <li key={link.to}>
                    <Button variant="ghost" size="sm" asChild>
                      <Link to={`/${locale}/${link.to}`}>
                        <link.icon data-icon="inline-start" aria-hidden="true" />
                        {link.label}
                      </Link>
                    </Button>
                  </li>
                ))}
              </ul>
              <div className="mt-auto grid grid-cols-2 gap-2">
                <Button variant="outline" asChild>
                  <Link
                    to={`/${locale}/family/${child.id}`}
                    aria-label={t("card.detailsName", { name })}
                  >
                    {t("card.details")}
                  </Link>
                </Button>
                <EncourageButton studentId={child.id} childName={name} />
              </div>
            </Card>
          </li>
        );
      })}
    </ul>
  );
}
