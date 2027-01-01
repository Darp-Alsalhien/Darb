import { Suspense, lazy, useState } from "react";
import { useTranslation } from "react-i18next";

import { EXAMPLES } from "@/components/treasures/codes.ts";
import { ExampleTag } from "@/components/ui/ExampleTag.tsx";
import { Section } from "@/components/ui/Section.tsx";
import { useOnScreen } from "@/hooks/useOnScreen.ts";

const Gallery = lazy(() => import("@/components/treasures/Gallery.tsx"));

export function Treasures() {
  const { t } = useTranslation();
  const [area, setArea] = useState<HTMLDivElement | null>(null);
  const { visible, seen } = useOnScreen(area);
  // Until the gallery is wanted, and in the prerendered HTML: the names.
  const names = (
    <ul className="grid min-h-[40rem] lg:min-h-[36rem] grid-cols-3 content-start gap-3 text-center text-sm text-primary-foreground sm:grid-cols-4">
      {EXAMPLES.map(({ code }) => (
        <li key={code} className="rounded-2xl border border-primary-foreground/15 px-1 py-6">
          {t(`treasures.items.${code}.name`)}
        </li>
      ))}
    </ul>
  );

  return (
    <Section
      id="treasures"
      tone="night"
      eyebrow={t("treasures.eyebrow")}
      title={t("treasures.title")}
      subtitle={t("treasures.subtitle")}
    >
      <div className="mb-4 flex justify-center">
        <span className="rounded-full bg-card">
          <ExampleTag />
        </span>
      </div>
      <div ref={setArea}>
        {seen ? (
          <Suspense fallback={names}>
            <Gallery onScreen={visible} />
          </Suspense>
        ) : (
          names
        )}
      </div>
    </Section>
  );
}
