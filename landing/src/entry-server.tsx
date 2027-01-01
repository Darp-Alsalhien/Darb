/** Renders a whole page to HTML at build time (see scripts/prerender.mjs). */
import { StrictMode } from "react";
import { renderToString } from "react-dom/server";

import { LEGAL_PAGE_IDS, isLegalPageEnabled, type LegalPageId } from "@/config/legal.ts";
import { initI18n, type Locale } from "@/i18n/index.ts";
import { LandingPage } from "@/pages/LandingPage.tsx";
import { LegalPage } from "@/pages/LegalPage.tsx";

/** The legal pages that may be built: none until the operator data is complete. */
export function enabledLegalPages(): LegalPageId[] {
  return LEGAL_PAGE_IDS.filter((page) => isLegalPageEnabled(page));
}

export async function render(locale: Locale, messages: object, page?: LegalPageId): Promise<string> {
  await initI18n(locale, messages);
  return renderToString(
    <StrictMode>{page ? <LegalPage page={page} /> : <LandingPage />}</StrictMode>,
  );
}
