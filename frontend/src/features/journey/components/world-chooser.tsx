import { useTranslation } from "react-i18next";
import { toast } from "sonner";

import {
  PATH_WORLDS,
  WorldPicker,
  type PathWorld,
  type WorldPickerProps,
} from "@/components/living-path/index.ts";
import { Card } from "@/components/ui/card.tsx";

import { useSetPathWorld } from "../hooks/use-journey.ts";
import type { Journey } from "../types/index.ts";

/** The student picks which world their path runs through. */
export function WorldChooser({ journey }: { journey: Journey }) {
  const { t } = useTranslation("journey");
  const save = useSetPathWorld(journey.studentId, () =>
    toast.error(t("worlds.saveError")),
  );
  const labels = Object.fromEntries(
    PATH_WORLDS.map((world: PathWorld) => [
      world,
      {
        name: t(`worlds.names.${world}`),
        description: t(`worlds.descriptions.${world}`),
      },
    ]),
  ) as WorldPickerProps["labels"];

  return (
    <Card className="min-w-0 p-3 sm:p-5">
      <WorldPicker
        legend={t("worlds.legend")}
        labels={labels}
        value={journey.pathWorld ?? "VALLEY"}
        completed={journey.memorizedJuz}
        onChange={(world) => save.mutate(world)}
      />
    </Card>
  );
}
