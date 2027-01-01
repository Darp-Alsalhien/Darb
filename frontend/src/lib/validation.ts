import i18n from "@/i18n/index.ts";

const KEY = /^(staff|auth|common|app):/;
/** Zod's own English messages, for rules that were given no message of their own. */
const ZOD_DEFAULT = /^(Invalid input|Invalid option|Invalid string|Invalid UUID|Invalid ISO|Too small:|Too big:)/;

/**
 * Schemas store namespaced i18n keys, optionally with values ("staff:validation.maxLength|max=200"),
 * and they are translated when shown, so a visible error follows a language change.
 */
export function translateError(message: string | undefined): string | undefined {
  if (!message) return message;
  if (/^(Invalid UUID|Invalid option)/.test(message)) {
    return i18n.t("validation.selection", { ns: "staff" });
  }
  if (ZOD_DEFAULT.test(message)) return i18n.t("validation.invalid", { ns: "staff" });
  if (!KEY.test(message)) return message;
  const [key, ...params] = message.split("|");
  return String(i18n.t(key!, Object.fromEntries(params.map((p) => p.split("=")))));
}

/** For `register(name, …)` on optional number inputs: an empty box is "not set", not NaN. */
export const optionalNumber = {
  setValueAs: (value: unknown) =>
    value === "" || value === null || value === undefined ? undefined : Number(value),
};

/** The same for optional text inputs, whose schemas reject "". */
export const optionalText = {
  setValueAs: (value: unknown) => (value === "" || value === null ? undefined : value),
};
