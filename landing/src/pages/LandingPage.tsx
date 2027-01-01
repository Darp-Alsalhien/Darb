import { useEffect } from "react";
import { useTranslation } from "react-i18next";

import { Header } from "@/components/layout/Header.tsx";
import { currentLocale } from "@/i18n/index.ts";
import { Features } from "@/sections/Features.tsx";
import { FinalCta } from "@/sections/FinalCta.tsx";
import { Footer } from "@/sections/Footer.tsx";
import { Hero } from "@/sections/Hero.tsx";
import { HowItWorks } from "@/sections/HowItWorks.tsx";
import { MobileApps } from "@/sections/MobileApps.tsx";
import { Parents } from "@/sections/Parents.tsx";
import { Students } from "@/sections/Students.tsx";
import { Treasures } from "@/sections/Treasures.tsx";

export function LandingPage() {
  const { t } = useTranslation();

  // The prerendered pages already carry these; this covers the dev server.
  useEffect(() => {
    document.title = t("meta.title");
  }, [t]);

  return (
    <div className="relative min-h-screen" lang={currentLocale()}>
      <Header />
      <main id="main" tabIndex={-1}>
        <Hero />
        <Students />
        <Treasures />
        <Parents />
        <Features />
        <HowItWorks />
        <MobileApps />
        <FinalCta />
      </main>
      <Footer />
    </div>
  );
}
