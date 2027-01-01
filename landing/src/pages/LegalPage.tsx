import { useEffect } from "react";
import { useTranslation } from "react-i18next";

import { Header } from "@/components/layout/Header.tsx";
import { legalOperator, type LegalPageId } from "@/config/legal.ts";
import { currentLocale } from "@/i18n/index.ts";
import { Footer } from "@/sections/Footer.tsx";

type PrivacySection = { heading: string; paragraphs: string[] };

const LINK = "text-primary underline underline-offset-4 hover:text-foreground";

/** The imprint or the privacy page. Only rendered when the operator data is complete (see config/legal.ts). */
export function LegalPage({ page }: { page: LegalPageId }) {
  const { t } = useTranslation();
  const locale = currentLocale();
  const base = `/${locale}`;

  useEffect(() => {
    document.title = t(`legal.${page}.title`);
  }, [page, t]);

  return (
    <div className="relative min-h-screen" lang={locale}>
      <Header base={base} />
      <main id="main" tabIndex={-1} className="mx-auto max-w-3xl px-4 py-16 sm:px-6 lg:px-8">
        <a href={base} className={`${LINK} inline-flex min-h-9 items-center text-sm`}>
          {t("legal.backHome")}
        </a>
        <h1 className="mt-6 font-serif text-4xl font-semibold text-primary sm:text-5xl">
          {t(`legal.${page}.h1`)}
        </h1>

        {page === "impressum" ? <Impressum /> : <PrivacyText />}
      </main>
      <Footer base={base} />
    </div>
  );
}

function Impressum() {
  const { t } = useTranslation();
  return (
    <section className="mt-10 space-y-8 text-base leading-relaxed text-foreground">
      <div>
        <h2 className="font-serif text-2xl font-semibold text-primary">{t("legal.impressum.providerTitle")}</h2>
        <p className="mt-3 font-semibold">{legalOperator.name}</p>
        <p className="mt-1 whitespace-pre-line">{legalOperator.address}</p>
      </div>
      <div>
        <h2 className="font-serif text-2xl font-semibold text-primary">{t("legal.impressum.contactTitle")}</h2>
        <p className="mt-3">
          {t("legal.impressum.emailLabel")}:{" "}
          <a href={`mailto:${legalOperator.email}`} className={LINK}>
            {legalOperator.email}
          </a>
        </p>
      </div>
    </section>
  );
}

function PrivacyText() {
  const { t } = useTranslation();
  const sections = t("legal.privacy.sections", { returnObjects: true }) as PrivacySection[];
  return (
    <article className="mt-10 space-y-8 text-base leading-relaxed text-foreground">
      <p className="text-muted-foreground">{t("legal.privacy.intro")}</p>
      {sections.map((section) => (
        <section key={section.heading}>
          <h2 className="font-serif text-2xl font-semibold text-primary">{section.heading}</h2>
          <div className="mt-3 space-y-3">
            {section.paragraphs.map((paragraph, index) => (
              <p key={index}>{paragraph}</p>
            ))}
          </div>
        </section>
      ))}
    </article>
  );
}
