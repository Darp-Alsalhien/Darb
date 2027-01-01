import { useMemo, useRef, useState, type KeyboardEvent, type RefObject } from "react";

import { STATIONS, type FlatWorld, type LayoutKind } from "./types";

type Props = {
  flat: FlatWorld;
  kind: LayoutKind;
  rtl: boolean;
  completed: number;
  /** True once the 3D scene owns the button positions. */
  projected: boolean;
  buttons: RefObject<(HTMLButtonElement | null)[]>;
  onSelect: (index: number) => void;
  label?: (index: number) => string;
};

export function StationButtons({ flat, kind, rtl, completed, projected, buttons, onSelect, label }: Props) {
  const layout = useMemo(() => flat.layout(kind, rtl), [flat, kind, rtl]);
  const current = Math.min(completed, STATIONS - 1);
  const [focused, setFocused] = useState<number | null>(null);
  const container = useRef<HTMLDivElement>(null);
  const tabStop = focused ?? current;

  const onKeyDown = (event: KeyboardEvent, index: number) => {
    const forward = rtl ? "ArrowLeft" : "ArrowRight";
    const back = rtl ? "ArrowRight" : "ArrowLeft";
    let next: number;
    if (event.key === forward || event.key === "ArrowDown") next = index + 1;
    else if (event.key === back || event.key === "ArrowUp") next = index - 1;
    else if (event.key === "Home") next = 0;
    else if (event.key === "End") next = STATIONS - 1;
    else return;
    event.preventDefault();
    buttons.current[Math.min(STATIONS - 1, Math.max(0, next))]?.focus();
  };

  return (
    <div
      ref={container}
      className="pointer-events-none absolute inset-0"
      onBlur={(event) => {
        if (!container.current?.contains(event.relatedTarget)) setFocused(null);
      }}
    >
      {layout.stations.map((point, index) => (
        <button
          key={index}
          type="button"
          ref={(node) => {
            buttons.current[index] = node;
          }}
          tabIndex={index === tabStop ? 0 : -1}
          aria-label={label ? label(index) : String(index + 1)}
          aria-current={index === completed ? "step" : undefined}
          onClick={() => onSelect(index)}
          onFocus={() => setFocused(index)}
          onKeyDown={(event) => onKeyDown(event, index)}
          className="pointer-events-auto absolute size-6 -translate-x-1/2 -translate-y-1/2 cursor-pointer rounded-full border-0 bg-transparent p-0 hover:ring-2 hover:ring-[#f7f3eb]/70 focus-visible:z-10 focus-visible:outline-3 focus-visible:outline-offset-2 focus-visible:outline-white focus-visible:shadow-[0_0_0_7px_#021316] sm:size-7"
          style={
            projected
              ? undefined
              : {
                  left: `${(point.x / layout.width) * 100}%`,
                  top: `${(point.y / layout.height) * 100}%`,
                }
          }
        />
      ))}
    </div>
  );
}
