import { useEffect } from "react";
import { useTranslation } from "react-i18next";
import { useParams } from "react-router-dom";

import { Header } from "@/components/layout/Header.tsx";
import { ScrollRibbon } from "@/components/svg/ScrollRibbon.tsx";
import {
  applyDocumentLocale,
  isLocale,
  persistLocale,
  type Locale,
} from "@/i18n/index.ts";
import { Audiences } from "@/sections/Audiences.tsx";
import { Features } from "@/sections/Features.tsx";
import { FinalCta } from "@/sections/FinalCta.tsx";
import { Footer } from "@/sections/Footer.tsx";
import { Hero } from "@/sections/Hero.tsx";
import { HowItWorks } from "@/sections/HowItWorks.tsx";
import { MobileApps } from "@/sections/MobileApps.tsx";

export function LandingPage() {
  const { t, i18n } = useTranslation();
  const { locale: localeParam } = useParams<{ locale: string }>();

  useEffect(() => {
    if (!isLocale(localeParam)) {
      return;
    }
    if (i18n.language !== localeParam) {
      persistLocale(localeParam);
    } else {
      applyDocumentLocale(localeParam);
    }

    document.title = t("meta.title");
    const description = t("meta.description");
    let meta = document.querySelector('meta[name="description"]');
    if (!meta) {
      meta = document.createElement("meta");
      meta.setAttribute("name", "description");
      document.head.appendChild(meta);
    }
    meta.setAttribute("content", description);
  }, [localeParam, i18n.language, t]);

  const locale: Locale = isLocale(localeParam) ? localeParam : "en";

  return (
    <div className="relative min-h-screen" lang={locale}>
      <Header />
      <main className="relative">
        <ScrollRibbon />
        <Hero />
        <Features />
        <HowItWorks />
        <Audiences />
        <MobileApps />
        <FinalCta />
      </main>
      <Footer />
    </div>
  );
}
