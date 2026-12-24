import { Navigate, Route, Routes, useParams } from "react-router-dom";

import { DEFAULT_LOCALE, isLocale, SUPPORTED_LOCALES } from "@/i18n/index.ts";
import { LandingPage } from "@/pages/LandingPage.tsx";

function LocaleRedirect() {
  const stored =
    typeof window !== "undefined"
      ? window.localStorage.getItem("darb-landing-locale")
      : null;
  const browser = typeof navigator !== "undefined" ? navigator.language.slice(0, 2) : "";
  const candidate = stored ?? browser;
  const locale = (SUPPORTED_LOCALES as readonly string[]).includes(candidate ?? "")
    ? candidate
    : DEFAULT_LOCALE;
  return <Navigate to={`/${locale}`} replace />;
}

function LocaleGate() {
  const { locale } = useParams<{ locale: string }>();
  if (!isLocale(locale)) {
    return <Navigate to={`/${DEFAULT_LOCALE}`} replace />;
  }
  return <LandingPage />;
}

export default function App() {
  return (
    <Routes>
      <Route path="/" element={<LocaleRedirect />} />
      <Route path="/:locale" element={<LocaleGate />} />
      <Route path="*" element={<Navigate to={`/${DEFAULT_LOCALE}`} replace />} />
    </Routes>
  );
}
