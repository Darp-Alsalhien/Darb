/**
 * Operator data for the imprint (Impressum) and the privacy page.
 *
 * TO GO LIVE: fill in name, address and email below with the operator's real
 * details, then set privacyReviewed to true only after a lawyer has reviewed the
 * privacy text. Until then the pages are not built, not linked in the footer and
 * not listed in the sitemap. Invent nothing: leave a field empty if it is unknown.
 *
 * - name:    full legal name of the person or organisation running the site
 * - address: postal address, one line per row, separated by "\n"
 * - email:   contact address for legal enquiries
 */
export const legalOperator = {
  name: "",
  address: "",
  email: "",
};

/** Set to true only after a lawyer has reviewed the privacy text. */
export const privacyReviewed = false;

export const LEGAL_PAGE_IDS = ["impressum", "privacy"] as const;
export type LegalPageId = (typeof LEGAL_PAGE_IDS)[number];

export function isLegalPageId(value: string | undefined): value is LegalPageId {
  return (LEGAL_PAGE_IDS as readonly string[]).includes(value ?? "");
}

/** A page is live only when all operator fields are filled in (and, for privacy, reviewed). */
export function isLegalPageEnabled(page: LegalPageId): boolean {
  const complete =
    legalOperator.name.trim() !== "" &&
    legalOperator.address.trim() !== "" &&
    legalOperator.email.trim() !== "";
  if (!complete) return false;
  return page === "impressum" || privacyReviewed;
}
