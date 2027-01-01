import { useCallback, useId, useState } from "react";

import { useAuth } from "@/features/auth/hooks/use-auth.ts";
import { auditReasonError } from "@/lib/audit-reason.ts";
import { normalizeApiRole } from "@/lib/navigation/app-nav.ts";

/** State for the reason field. For everyone but a super admin it asks and sends nothing. */
export function useAuditReason() {
  const { user } = useAuth();
  const required = user ? normalizeApiRole(user.role) === "SUPER_ADMIN" : false;
  const [value, setValue] = useState("");
  const [checked, setChecked] = useState(false);
  const inputId = useId();

  const reset = useCallback(() => {
    setValue("");
    setChecked(false);
  }, []);

  return {
    required,
    value,
    setValue,
    inputId,
    error: checked ? auditReasonError(value) : null,
    reset,
    /** Call on submit. Shows the error when the reason will not do. */
    check(): { ok: boolean; reason?: string } {
      if (!required) return { ok: true };
      setChecked(true);
      return auditReasonError(value) ? { ok: false } : { ok: true, reason: value.trim() };
    },
  };
}
