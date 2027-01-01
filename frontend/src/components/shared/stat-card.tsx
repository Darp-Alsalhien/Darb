import {
  type LucideIcon,
  MinusIcon,
  TrendingDownIcon,
  TrendingUpIcon,
} from "lucide-react";
import { useTranslation } from "react-i18next";

import { Card } from "@/components/ui/card";
import { cn } from "@/lib/utils";

type StatCardProps = {
  /** The label shown above the value. */
  title: string;
  value: string | number;
  description?: string;
  icon?: LucideIcon;
  accent?: "default" | "gold";
  trend?: {
    value: string;
    direction: "up" | "down" | "flat";
    /** Defaults to positive for up and negative for down. */
    tone?: "positive" | "negative" | "neutral";
  };
  className?: string;
};

const TRENDS = {
  up: { icon: TrendingUpIcon, label: "ui.trendUp", tone: "positive" },
  down: { icon: TrendingDownIcon, label: "ui.trendDown", tone: "negative" },
  flat: { icon: MinusIcon, label: "ui.trendFlat", tone: "neutral" },
} as const;

const TONES = {
  positive: "text-primary",
  negative: "text-destructive",
  neutral: "text-muted-foreground",
};

export function StatCard({
  title,
  value,
  description,
  icon: Icon,
  accent = "default",
  trend,
  className,
}: StatCardProps) {
  const { t } = useTranslation("staff");
  const direction = trend ? TRENDS[trend.direction] : null;
  const TrendIcon = direction?.icon;

  return (
    <Card className={cn("min-w-0 gap-2 p-4 sm:p-5", className)}>
      <div className="flex items-start justify-between gap-3">
        <p className="min-w-0 text-sm font-medium wrap-break-word text-muted-foreground">
          {title}
        </p>
        {Icon ? (
          <span
            aria-hidden="true"
            className={cn(
              "flex size-9 shrink-0 items-center justify-center rounded-lg bg-muted",
              accent === "gold"
                ? "text-[color-mix(in_srgb,var(--accent)_70%,var(--foreground))]"
                : "text-primary",
            )}
          >
            <Icon className="size-5" />
          </span>
        ) : null}
      </div>
      <p className="font-serif text-3xl leading-tight font-semibold wrap-break-word tabular-nums lining-nums">
        {value}
      </p>
      {trend && direction && TrendIcon ? (
        <p
          className={cn(
            "flex items-center gap-1.5 text-sm font-medium",
            TONES[trend.tone ?? direction.tone],
          )}
        >
          <TrendIcon aria-hidden="true" className="size-4 shrink-0 rtl:-scale-x-100" />
          <span className="sr-only">{t(direction.label)}</span>
          <bdi>{trend.value}</bdi>
        </p>
      ) : null}
      {description ? (
        <p className="text-xs text-muted-foreground">{description}</p>
      ) : null}
    </Card>
  );
}
