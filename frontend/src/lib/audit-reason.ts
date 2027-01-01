/** A super admin overrides a mosque's own records, so the server wants to know why. */
export const AUDIT_REASON_MIN = 8;
export const AUDIT_REASON_MAX = 500;

/** DELETE has no body. The header is always encoded so that any script survives the trip. */
export function auditReasonHeaders(reason: string | undefined): Record<string, string> | undefined {
  return reason ? { "X-Audit-Reason": `UTF-8''${encodeURIComponent(reason)}` } : undefined;
}

export function auditReasonError(reason: string): string | null {
  const length = reason.trim().length;
  if (length < AUDIT_REASON_MIN) return `staff:validation.minLength|min=${AUDIT_REASON_MIN}`;
  return length > AUDIT_REASON_MAX ? `staff:validation.maxLength|max=${AUDIT_REASON_MAX}` : null;
}
