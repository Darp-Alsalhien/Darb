import { useTranslation } from "react-i18next";

/** Marks data that is made up to demonstrate the product. */
export function ExampleTag() {
  const { t } = useTranslation();
  return (
    <span className="shrink-0 rounded-full border border-dashed border-accent bg-accent/15 px-3 py-0.5 text-xs font-semibold text-foreground">
      {t("example")}
    </span>
  );
}
