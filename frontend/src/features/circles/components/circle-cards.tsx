import { useTranslation } from "react-i18next";

import { Badge } from "@/components/ui/badge";
import { Button } from "@/components/ui/button";
import {
  Card,
  CardContent,
  CardFooter,
  CardHeader,
  CardTitle,
} from "@/components/ui/card";
import { formatSchedule } from "@/features/circles/lib/format-schedule.ts";
import type { CircleResponse } from "@/features/circles/types/index.ts";

type CircleCardsProps = {
  circles: CircleResponse[];
  isLoading?: boolean;
  canWrite?: boolean;
  onEdit?: (circle: CircleResponse) => void;
  onDelete?: (circle: CircleResponse) => void;
};

export function CircleCards({
  circles,
  isLoading,
  canWrite,
  onEdit,
  onDelete,
}: CircleCardsProps) {
  const { t } = useTranslation("app");

  if (isLoading) {
    return <p className="text-sm text-muted-foreground">…</p>;
  }

  return (
    <div className="grid gap-4 sm:grid-cols-2 lg:grid-cols-3">
      {circles.map((circle) => (
        <Card key={circle.id}>
          <CardHeader>
            <CardTitle className="text-lg">{circle.name}</CardTitle>
          </CardHeader>
          <CardContent className="flex flex-col gap-2 text-sm">
            <p>
              <span className="text-muted-foreground">{t("circles.teacher")}: </span>
              {circle.teacherName?.trim() || "—"}
            </p>
            <p>
              <span className="text-muted-foreground">{t("circles.level")}: </span>
              {t(`enums.circleLevel.${circle.level}`)}
            </p>
            <p>
              <span className="text-muted-foreground">{t("circles.type")}: </span>
              {t(`enums.circleType.${circle.type}`)}
            </p>
            <p>
              <span className="text-muted-foreground">{t("circles.schedule")}: </span>
              {formatSchedule(circle)}
            </p>
            <Badge
              variant={circle.status === "ACTIVE" ? "default" : "outline"}
              className="w-fit"
            >
              {t(`enums.circleStatus.${circle.status}`)}
            </Badge>
          </CardContent>
          {canWrite ? (
            <CardFooter className="gap-1">
              <Button
                variant="ghost"
                size="sm"
                disabled={circle.status === "ENDED"}
                onClick={() => onEdit?.(circle)}
              >
                {t("actions.edit")}
              </Button>
              <Button
                variant="ghost"
                size="sm"
                className="text-destructive"
                disabled={circle.status === "ENDED"}
                onClick={() => onDelete?.(circle)}
              >
                {t("actions.delete")}
              </Button>
            </CardFooter>
          ) : null}
        </Card>
      ))}
    </div>
  );
}
