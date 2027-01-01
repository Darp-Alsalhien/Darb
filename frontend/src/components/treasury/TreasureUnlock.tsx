import { useEffect, useRef, useState } from "react";
import { createPortal } from "react-dom";

import { TreasureArt } from "./TreasureArt";
import { familyOf, tierOf, type TreasureCode } from "./codes";
import type { View } from "./scene/engine";
import { use3d } from "./use3d";
import { useView } from "./useView";
import "./treasury.css";

export type TreasureUnlockProps = {
  code: TreasureCode;
  active: boolean;
  /** Called once, when the sequence ends or is skipped. Set `active` to false in it. */
  onDone: () => void;
  label: string;
};

/** Seconds by tier; never more than four. */
const LENGTH = { 1: 3.2, 2: 3.6, 3: 4 } as const;

function Sequence({ code, onDone, label }: Omit<TreasureUnlockProps, "active">) {
  const enabled = use3d();
  const [host, setHost] = useState<HTMLDivElement | null>(null);
  const view = useRef<View | null>(null);
  const ready = useView(host, view, enabled, code, false, 1, "unlock");
  const [waited, setWaited] = useState(false);
  const overlay = useRef<HTMLDivElement>(null);
  const done = useRef(onDone);
  const finished = useRef(false);
  const finish = useRef(() => {
    if (finished.current) return;
    finished.current = true;
    done.current();
  });

  useEffect(() => {
    done.current = onDone;
  }, [onDone]);

  useEffect(() => {
    finished.current = false;
    const before = document.activeElement as HTMLElement | null;
    const overflow = document.body.style.overflow;
    document.body.style.overflow = "hidden";
    overlay.current?.focus();
    const end = finish.current;
    const onKey = (event: KeyboardEvent) => {
      // Nothing behind the overlay may react while it is up.
      if (event.key === "Tab") event.preventDefault();
      if ((event.key === "Escape" || event.key === "Enter") && !event.repeat) {
        event.preventDefault();
        event.stopPropagation();
        end();
      }
    };
    window.addEventListener("keydown", onKey, true);
    const cap = window.setTimeout(end, LENGTH[tierOf(code)] * 1000);
    // If the 3D picture is slow to arrive, show the drawn one meanwhile.
    const slow = window.setTimeout(() => setWaited(true), 900);
    return () => {
      window.removeEventListener("keydown", onKey, true);
      window.clearTimeout(cap);
      window.clearTimeout(slow);
      document.body.style.overflow = overflow;
      before?.focus();
    };
  }, [code]);

  return createPortal(
    <div
      ref={overlay}
      role="dialog"
      aria-modal="true"
      aria-label={label}
      tabIndex={-1}
      className={`tr-unlock tr-${familyOf(code)}`}
      data-tier={tierOf(code)}
      onClick={() => finish.current()}
    >
      {(!enabled || (!ready && waited)) && (
        <span className="tr-placeholder">
          <TreasureArt code={code} earned progress={1} />
        </span>
      )}
      <div ref={setHost} className="tr-host" />
      <p className="tr-caption">{label}</p>
    </div>,
    document.body,
  );
}

export function TreasureUnlock({ active, ...props }: TreasureUnlockProps) {
  return active ? <Sequence key={props.code} {...props} /> : null;
}
