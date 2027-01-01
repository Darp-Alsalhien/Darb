import { BookOpenIcon, TargetIcon, UsersIcon } from "lucide-react";
import { useTranslation } from "react-i18next";
import { Link, useParams } from "react-router-dom";

import { Button } from "@/components/ui/button.tsx";
import { Card } from "@/components/ui/card.tsx";
import { DEFAULT_LOCALE } from "@/i18n/index.ts";
import { formatDate, todayLocalIso } from "@/lib/format/dates.ts";

import type { Journey } from "../types/index.ts";

/** One clear thing to do next: join a circle, finish a goal, or log a recitation. */
export function NextStepCard({
  journey,
  needsMosque = false,
}: {
  journey?: Journey;
  needsMosque?: boolean;
}) {
  const { t, i18n } = useTranslation("journey");
  const { locale = DEFAULT_LOCALE } = useParams<{ locale: string }>();
  const noCircle = !journey || journey.circles.length === 0;
  const goal = noCircle ? null : journey.nextGoal;

  const step = noCircle
    ? {
        icon: UsersIcon,
        title: t("next.noCircleTitle"),
        text: needsMosque ? t("next.noMosqueText") : t("next.noCircleText"),
        action: needsMosque ? t("next.joinMosque") : t("next.circlesAction"),
        to: needsMosque ? `/${locale}/onboarding` : `/${locale}/circles`,
      }
    : goal
      ? {
          icon: TargetIcon,
          title: goal.title,
          text: !goal.dueDate
            ? t("next.noDue")
            : t(goal.dueDate < todayLocalIso() ? "next.wasDue" : "next.due", {
                date: formatDate(goal.dueDate, i18n.language),
              }),
          action: t("next.viewGoals"),
          to: `/${locale}/goals/student/${journey.studentId}`,
        }
      : {
          icon: BookOpenIcon,
          title: t("next.logTitle"),
          text: t("next.logText"),
          action: t("next.logAction"),
          to: `/${locale}/memorization/student/${journey.studentId}?log=1`,
        };

  return (
    <Card className="gap-3 border-primary bg-primary/10 p-4 sm:flex-row sm:items-center sm:p-6">
      <span
        aria-hidden="true"
        className="flex size-12 shrink-0 items-center justify-center rounded-full bg-primary text-primary-foreground"
      >
        <step.icon className="size-6" />
      </span>
      <div className="min-w-0 flex-1">
        <p className="text-sm font-semibold text-primary">{t("next.title")}</p>
        <h2 className="text-xl leading-snug wrap-break-word">
          <bdi>{step.title}</bdi>
        </h2>
        <p className="text-sm">{step.text}</p>
      </div>
      <Button asChild size="lg" className="shrink-0">
        <Link to={step.to}>{step.action}</Link>
      </Button>
    </Card>
  );
}
