import { isLegalPageEnabled, isLegalPageId, type LegalPageId } from "@/config/legal.ts";

/**
 * The legal page for a URL such as /en/impressum, or null for the home page.
 * A disabled page is never returned, so its URL shows the home page instead.
 */
export function legalPageFromPath(pathname: string): LegalPageId | null {
  const page = pathname.split("/").filter(Boolean)[1];
  return isLegalPageId(page) && isLegalPageEnabled(page) ? page : null;
}
