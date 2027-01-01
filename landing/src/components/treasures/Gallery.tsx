import { useState } from "react";
import { useTranslation } from "react-i18next";

import { cn } from "@/lib/utils.ts";
import { TreasureThumb } from "@/vendor/treasury/TreasureThumb";
import { TreasureViewer } from "@/vendor/treasury/TreasureViewer";

import { EXAMPLES } from "./codes.ts";

/** `onScreen` closes the live 3D view as soon as the section leaves the screen. */
export default function Gallery({ onScreen }: { onScreen: boolean }) {
  const { t } = useTranslation();
  const [selected, setSelected] = useState(0);
  const { code, have, target } = EXAMPLES[selected];
  const earned = have >= target;
  const name = t(`treasures.items.${code}.name`);
  const state = earned ? t("treasures.earned") : t("treasures.locked");

  return (
    <div className="grid gap-6 lg:grid-cols-[2fr_3fr] lg:gap-10">
      <div className="min-w-0 self-center lg:order-2">
        <ul className="grid grid-cols-3 gap-2 sm:grid-cols-4 sm:gap-3">
          {EXAMPLES.map((item, index) => {
            const done = item.have >= item.target;
            const itemName = t(`treasures.items.${item.code}.name`);
            return (
              <li key={item.code} className="min-w-0">
                <button
                  type="button"
                  aria-pressed={index === selected}
                  onClick={() => setSelected(index)}
                  className={cn(
                    "flex h-full w-full flex-col items-center gap-2 rounded-2xl border px-1 py-3 transition-[transform,background-color] hover:-translate-y-0.5",
                    index === selected ? "border-[#ffd666] bg-primary-foreground/12" : "border-primary-foreground/15",
                  )}
                >
                  <TreasureThumb
                    code={item.code}
                    earned={done}
                    progress={item.have / item.target}
                    size={76}
                    label={done ? t("treasures.earned") : t("treasures.locked")}
                  />
                  <span className="text-xs leading-snug font-semibold text-primary-foreground sm:text-sm">
                    {itemName}
                  </span>
                  <span
                    className={cn(
                      "mt-auto text-xs tabular-nums",
                      done ? "font-semibold text-[#ffd666]" : "text-primary-foreground/80",
                    )}
                  >
                    {t("treasures.count", { have: item.have, target: item.target })}
                  </span>
                </button>
              </li>
            );
          })}
        </ul>
      </div>

      <div className="order-first flex min-w-0 flex-col rounded-3xl bg-[#072b30] p-4 ring-1 ring-primary-foreground/15 lg:order-1">
        <div className="relative aspect-square w-full">
          {onScreen ? (
            <TreasureViewer
              key={code}
              code={code}
              earned={earned}
              progress={have / target}
              label={t("treasures.turn", { name })}
              className="h-full w-full"
            />
          ) : (
            // The live view is closed off screen; the still picture keeps its place.
            <div className="flex h-full w-full items-center justify-center">
              <TreasureThumb code={code} earned={earned} progress={have / target} size={240} label={name} />
            </div>
          )}
        </div>
        <div className="mt-4" aria-live="polite">
          <p className="font-serif text-2xl font-semibold text-[#ffd666]">{name}</p>
          <p className="mt-1 text-sm text-primary-foreground/90">{t(`treasures.items.${code}.how`)}</p>
          <p className="mt-2 text-sm font-semibold text-primary-foreground">
            {state} ·{" "}
            <bdi dir="ltr" className="tabular-nums">
              {have} / {target}
            </bdi>
          </p>
        </div>
        <p className="mt-2 text-xs text-primary-foreground/70">{t("treasures.hint")}</p>
      </div>
    </div>
  );
}
