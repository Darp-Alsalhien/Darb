import { useEffect, useState, type PointerEvent } from "react";

import { TreasureArt } from "./TreasureArt";
import { clampProgress, familyOf, type TreasureCode } from "./codes";
import { loadEngine } from "./preload";
import { use3d } from "./use3d";
import "./treasury.css";

export type TreasureThumbProps = {
  code: TreasureCode;
  earned: boolean;
  /** 0-1, shown as light filling a locked treasure from below. */
  progress: number;
  /** Edge length in CSS pixels. */
  size?: number;
  /** Translated accessible name, including the state. */
  label: string;
};

function tilt(event: PointerEvent<HTMLSpanElement>) {
  const box = event.currentTarget.getBoundingClientRect();
  event.currentTarget.style.setProperty("--tr-x", String((event.clientX - box.left) / box.width - 0.5));
  event.currentTarget.style.setProperty("--tr-y", String((event.clientY - box.top) / box.height - 0.5));
}

function rest(event: PointerEvent<HTMLSpanElement>) {
  event.currentTarget.style.removeProperty("--tr-x");
  event.currentTarget.style.removeProperty("--tr-y");
}

export function TreasureThumb({ code, earned, progress, size = 96, label }: TreasureThumbProps) {
  const amount = clampProgress(progress);
  const enabled = use3d();
  const step = earned ? 0 : Math.round(amount * 20) / 20;
  const key = `${code}|${earned}|${step}`;
  const [picture, setPicture] = useState<{ key: string; url: string } | null>(null);

  useEffect(() => {
    if (!enabled) return;
    let cancelled = false;
    loadEngine()
      .then((engine) => engine.thumbnail(code, !earned, step))
      .then((url) => {
        if (!cancelled) setPicture({ key, url });
      })
      .catch(() => {});
    return () => {
      cancelled = true;
    };
  }, [enabled, key, code, earned, step]);

  const url = enabled && picture?.key === key ? picture.url : null;
  // The drawing stays underneath until the picture has faded in over it, so the
  // square is never empty.
  const [appeared, setAppeared] = useState<string | null>(null);

  return (
    <span
      role="img"
      aria-label={label}
      className={`tr-thumb tr-${familyOf(code)}`}
      data-earned={earned}
      style={{ width: size, height: size }}
      onPointerMove={tilt}
      onPointerLeave={rest}
    >
      <span className="tr-card">
        {(!url || appeared !== url) && <TreasureArt code={code} earned={earned} progress={amount} />}
        {url && (
          <img className="tr-picture" src={url} alt="" draggable={false} onAnimationEnd={() => setAppeared(url)} />
        )}
        <span className="tr-sweep" />
      </span>
    </span>
  );
}
