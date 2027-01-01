// First import on purpose: the new-release reload listener must exist before the language file loads.
import "@/lib/preload-recovery.ts";
import { StrictMode } from "react";
import { createRoot, hydrateRoot } from "react-dom/client";

import {
  DEFAULT_LOCALE,
  LOCALE_STORAGE_KEY,
  initI18n,
  isLocale,
  isRtlLocale,
  type Locale,
} from "@/i18n/index.ts";
import { legalPageFromPath } from "@/lib/legal-route.ts";
import { LandingPage } from "@/pages/LandingPage.tsx";
import { LegalPage } from "@/pages/LegalPage.tsx";
import "@/index.css";

// Each language is its own chunk: a visitor downloads only theirs.
const MESSAGES: Record<Locale, () => Promise<{ default: object }>> = {
  en: () => import("@/i18n/locales/en.json"),
  ar: () => import("@/i18n/locales/ar.json"),
  de: () => import("@/i18n/locales/de.json"),
};

function preferred(): Locale {
  let stored: string | null = null;
  try {
    stored = localStorage.getItem(LOCALE_STORAGE_KEY);
  } catch {
    // Storage can be blocked.
  }
  const candidate = stored ?? navigator.language.slice(0, 2);
  return isLocale(candidate) ? candidate : DEFAULT_LOCALE;
}

async function start() {
  const locale = window.location.pathname.split("/")[1];
  if (!isLocale(locale)) {
    window.location.replace(`/${preferred()}`);
    return;
  }
  const root = document.getElementById("root");
  if (!root) throw new Error("Root element #root not found");

  const messages = (await MESSAGES[locale]()).default;
  await initI18n(locale, messages);

  const prerendered = document.documentElement.lang === locale && root.hasChildNodes();
  document.documentElement.lang = locale;
  document.documentElement.dir = isRtlLocale(locale) ? "rtl" : "ltr";

  const legal = legalPageFromPath(window.location.pathname);
  const app = (
    <StrictMode>
      {legal ? <LegalPage page={legal} /> : <LandingPage />}
    </StrictMode>
  );
  if (prerendered) hydrateRoot(root, app);
  else createRoot(root).render(app);
}

void start();
