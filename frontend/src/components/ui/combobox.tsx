import { useTranslation } from "react-i18next";
import { Combobox as ComboboxPrimitive } from "@base-ui/react/combobox";
import { CheckIcon, ChevronDownIcon } from "lucide-react";
import { useMemo } from "react";

import { cn } from "@/lib/utils.ts";

export type ComboboxOption = { value: string; label: string };

type ComboboxProps = {
  options: ComboboxOption[];
  value: string | null;
  onValueChange: (value: string | null) => void;
  placeholder?: string;
  className?: string;
  id?: string;
};

export function Combobox({
  options,
  value,
  onValueChange,
  placeholder,
  className,
  id,
}: ComboboxProps) {
  const { t } = useTranslation("staff");
  const items = useMemo(() => options.map((option) => option.value), [options]);
  const labelByValue = useMemo(
    () => new Map(options.map((option) => [option.value, option.label])),
    [options],
  );
  const selected = options.find((option) => option.value === value);

  return (
    <ComboboxPrimitive.Root
      items={items}
      value={value}
      onValueChange={onValueChange}
      itemToStringLabel={(itemValue) => labelByValue.get(itemValue) ?? itemValue}
      id={id}
    >
      <ComboboxPrimitive.Trigger
        type="button"
        data-slot="combobox-trigger"
        className={cn(
          "flex h-10 w-full items-center justify-between gap-2 rounded-lg border border-input bg-card px-3 py-2 text-sm whitespace-nowrap text-foreground shadow-xs transition-colors outline-hidden motion-reduce:transition-none max-md:min-h-11 max-md:text-base focus-visible:border-ring focus-visible:ring-2 focus-visible:ring-ring disabled:cursor-not-allowed disabled:opacity-50 [&_svg]:opacity-60",
          className,
        )}
      >
        <span className={cn("truncate", !selected && "text-muted-foreground")}>
          {selected?.label ?? placeholder ?? t("ui.selectPlaceholder")}
        </span>
        <ChevronDownIcon className="size-4 opacity-60" />
      </ComboboxPrimitive.Trigger>
      <ComboboxPrimitive.Portal>
        <ComboboxPrimitive.Positioner sideOffset={4} className="z-50">
          <ComboboxPrimitive.Popup
            data-slot="combobox-popup"
            className="w-(--anchor-width) min-w-32 overflow-hidden rounded-lg border border-border bg-popover p-1 text-popover-foreground shadow-md"
          >
            <ComboboxPrimitive.Input
              data-slot="combobox-input"
              placeholder={t("ui.searchPlaceholder")}
              aria-label={t("ui.searchPlaceholder")}
              className="mb-1 flex h-10 w-full min-w-0 rounded-lg border border-input bg-card px-3 py-2 text-sm text-foreground shadow-xs outline-hidden placeholder:text-muted-foreground max-md:min-h-11 max-md:text-base focus-visible:border-ring focus-visible:ring-2 focus-visible:ring-ring"
            />
            <ComboboxPrimitive.Empty>
              <span className="block px-2 py-1.5 text-sm text-muted-foreground">
                {t("ui.noResults")}
              </span>
            </ComboboxPrimitive.Empty>
            <ComboboxPrimitive.List className="max-h-64 overflow-auto">
              {(item: string) => (
                <ComboboxPrimitive.Item
                  key={item}
                  value={item}
                  data-slot="combobox-item"
                  className="flex w-full cursor-default items-center justify-between gap-2 rounded-md px-2 py-1.5 text-sm outline-hidden select-none max-md:min-h-11 max-md:text-base data-highlighted:ring-2 data-highlighted:ring-ring data-highlighted:ring-inset data-highlighted:bg-muted data-highlighted:text-foreground data-disabled:pointer-events-none data-disabled:opacity-50"
                >
                  <span className="truncate">{labelByValue.get(item) ?? item}</span>
                  <ComboboxPrimitive.ItemIndicator className="shrink-0">
                    <CheckIcon className="size-4" />
                  </ComboboxPrimitive.ItemIndicator>
                </ComboboxPrimitive.Item>
              )}
            </ComboboxPrimitive.List>
          </ComboboxPrimitive.Popup>
        </ComboboxPrimitive.Positioner>
      </ComboboxPrimitive.Portal>
    </ComboboxPrimitive.Root>
  );
}
