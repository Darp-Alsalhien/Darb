import { useTranslation } from "react-i18next";

import { RankingCard } from "@/components/demo/RankingCard.tsx";
import { StreakCard } from "@/components/demo/StreakCard.tsx";
import { Section } from "@/components/ui/Section.tsx";

export function Students() {
  const { t } = useTranslation();

  return (
    <Section
      id="students"
      eyebrow={t("students.eyebrow")}
      title={t("students.title")}
      subtitle={t("students.subtitle")}
    >
      <div className="mx-auto grid max-w-md gap-5 lg:max-w-4xl lg:grid-cols-2">
        <StreakCard />
        <RankingCard />
      </div>
    </Section>
  );
}
