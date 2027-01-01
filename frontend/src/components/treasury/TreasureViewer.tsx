import { useRef, useState, type KeyboardEvent, type PointerEvent } from "react";

import { TreasureArt } from "./TreasureArt";
import { clampProgress, familyOf, type TreasureCode } from "./codes";
import type { View } from "./scene/engine";
import { use3d } from "./use3d";
import { useView } from "./useView";
import "./treasury.css";

export type TreasureViewerProps = {
  code: TreasureCode;
  earned: boolean;
  progress: number;
  /** Translated accessible name; say there that it turns with the arrow keys. */
  label: string;
  className?: string;
};

const STEP = Math.PI / 12;
const KEYS: Record<string, [number, number]> = {
  ArrowLeft: [-STEP, 0],
  ArrowRight: [STEP, 0],
  ArrowUp: [0, -STEP],
  ArrowDown: [0, STEP],
};

export function TreasureViewer({ code, earned, progress, label, className = "" }: TreasureViewerProps) {
  const amount = clampProgress(progress);
  const enabled = use3d();
  const [host, setHost] = useState<HTMLDivElement | null>(null);
  const view = useRef<View | null>(null);
  const drag = useRef<{ id: number; x: number; y: number } | null>(null);
  const ready = useView(host, view, enabled, code, !earned, amount, "viewer");

  const onKeyDown = (event: KeyboardEvent) => {
    const step = KEYS[event.key];
    if (step) view.current?.turn(...step);
    else if (event.key === "Home") view.current?.reset();
    else return;
    event.preventDefault();
  };
  const onPointerDown = (event: PointerEvent<HTMLDivElement>) => {
    event.currentTarget.setPointerCapture(event.pointerId);
    drag.current = { id: event.pointerId, x: event.clientX, y: event.clientY };
    view.current?.hold(true);
  };
  const onPointerMove = (event: PointerEvent) => {
    const from = drag.current;
    if (!from || from.id !== event.pointerId) return;
    view.current?.turn((event.clientX - from.x) * 0.012, (event.clientY - from.y) * 0.008);
    drag.current = { id: from.id, x: event.clientX, y: event.clientY };
  };
  const onPointerEnd = () => {
    drag.current = null;
    view.current?.hold(false);
  };

  // Without 3D there is nothing to turn, so it is a plain picture.
  const interaction = enabled
    ? { role: "application", tabIndex: 0, onKeyDown, onPointerDown, onPointerMove, onPointerUp: onPointerEnd, onPointerCancel: onPointerEnd }
    : { role: "img" };

  return (
    <div
      {...interaction}
      aria-label={label}
      className={`tr-viewer tr-${familyOf(code)} ${className}`}
      data-earned={earned}
    >
      {!ready && (
        <span className="tr-placeholder">
          <TreasureArt code={code} earned={earned} progress={amount} />
        </span>
      )}
      <div ref={setHost} className="tr-host" />
    </div>
  );
}
