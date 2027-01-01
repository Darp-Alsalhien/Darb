import { useTranslation } from "react-i18next";

import { Field, FieldDescription, FieldLabel } from "@/components/ui/field";
import { Textarea } from "@/components/ui/textarea";
import { AUDIT_REASON_MAX } from "@/lib/audit-reason.ts";
import type { useAuditReason } from "@/lib/hooks/use-audit-reason.ts";
import { translateError } from "@/lib/validation.ts";

export function AuditReasonField({ audit }: { audit: ReturnType<typeof useAuditReason> }) {
  const { t } = useTranslation("staff");
  const id = audit.inputId;
  if (!audit.required) return null;

  return (
    <Field>
      <FieldLabel htmlFor={id}>{t("audit.label")}</FieldLabel>
      <FieldDescription id={`${id}-why`}>{t("audit.why")}</FieldDescription>
      <Textarea
        id={id}
        rows={2}
        required
        maxLength={AUDIT_REASON_MAX}
        value={audit.value}
        onChange={(event) => audit.setValue(event.target.value)}
        aria-invalid={!!audit.error}
        aria-describedby={audit.error ? `${id}-why ${id}-error` : `${id}-why`}
      />
      {audit.error ? (
        <p id={`${id}-error`} className="text-sm text-destructive">
          {translateError(audit.error)}
        </p>
      ) : null}
    </Field>
  );
}
