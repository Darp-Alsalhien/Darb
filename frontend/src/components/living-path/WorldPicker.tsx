import { CheckIcon } from "lucide-react";
import { useEffect, useId, useRef, useState } from "react";

import { useIsRtl } from "./engine/hooks";
import { PATH_WORLDS, clampCompleted, type PathWorld } from "./engine/types";
import { FLAT_WORLDS } from "./engine/worlds";
import "./living-path.css";

export type WorldPickerProps = {
  value: PathWorld;
  onChange: (world: PathWorld) => void;
  completed: number;
  labels: Record<PathWorld, { name: string; description: string }>;
  legend: string;
};

export function WorldPicker({ value, onChange, completed, labels, legend }: WorldPickerProps) {
  const id = useId();
  const [root, setRoot] = useState<HTMLFieldSetElement | null>(null);
  const rtl = useIsRtl(root);
  const strip = useRef<HTMLDivElement>(null);
  const done = clampCompleted(completed);

  // Bring the chosen card into the phone carousel without scrolling the page.
  useEffect(() => {
    const box = strip.current;
    const card = box?.querySelector("input:checked")?.parentElement;
    if (!box || !card) return;
    const a = card.getBoundingClientRect();
    const b = box.getBoundingClientRect();
    box.scrollBy({ left: a.left + a.width / 2 - (b.left + b.width / 2) });
  }, [value, rtl]);

  return (
    <fieldset ref={setRoot} className="m-0 min-w-0 border-0 p-0">
      <legend className="mb-2 p-0 font-serif text-xl font-semibold">{legend}</legend>
      <div
        ref={strip}
        className="flex snap-x snap-mandatory gap-3 overflow-x-auto p-1 sm:grid sm:grid-cols-[repeat(auto-fit,minmax(11rem,1fr))] sm:overflow-visible"
      >
        {PATH_WORLDS.map((world) => {
          const { Preview } = FLAT_WORLDS[world];
          return (
            <label
              key={world}
              className="group relative flex w-[72%] min-w-44 shrink-0 cursor-pointer snap-center flex-col overflow-hidden rounded-2xl border-2 border-border bg-card transition-[transform,box-shadow,border-color] duration-300 hover:-translate-y-0.5 hover:shadow-lg has-[:checked]:border-accent has-[:checked]:shadow-[0_0_0_3px_color-mix(in_srgb,var(--accent)_45%,transparent)] has-[:focus-visible]:outline-3 has-[:focus-visible]:outline-offset-2 has-[:focus-visible]:outline-ring motion-reduce:transform-none motion-reduce:transition-none sm:w-auto"
            >
              <input
                type="radio"
                name={id}
                value={world}
                checked={value === world}
                onChange={() => onChange(world)}
                aria-labelledby={`${id}${world}n`}
                aria-describedby={`${id}${world}d`}
                className="peer absolute inset-0 z-10 m-0 cursor-pointer opacity-0"
              />
              <span aria-hidden="true" className="relative block aspect-[5/3] overflow-hidden bg-[#072b30]">
                <Preview completed={done} rtl={rtl} />
              </span>
              <span
                aria-hidden="true"
                className="absolute end-2 top-2 flex size-7 scale-0 items-center justify-center rounded-full bg-accent text-accent-foreground transition-transform duration-300 peer-checked:scale-100 motion-reduce:transition-none"
              >
                <CheckIcon className="size-4" />
              </span>
              <span className="flex flex-col gap-1 p-3">
                <span id={`${id}${world}n`} className="font-serif text-lg font-semibold leading-tight">
                  {labels[world].name}
                </span>
                <span id={`${id}${world}d`} className="text-sm text-muted-foreground">
                  {labels[world].description}
                </span>
              </span>
            </label>
          );
        })}
      </div>
    </fieldset>
  );
}
