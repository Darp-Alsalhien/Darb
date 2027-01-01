import { useEffect, useState, type RefObject } from "react";

import type { TreasureCode } from "./codes";
import { loadEngine } from "./preload";
import type { View } from "./scene/engine";

/** Mounts a live 3D view into `host`; `ready` turns true with its first frame. */
export function useView(
  host: HTMLElement | null,
  view: RefObject<View | null>,
  enabled: boolean,
  code: TreasureCode,
  locked: boolean,
  progress: number,
  mode: "viewer" | "unlock",
): boolean {
  const key = `${code}|${locked}|${locked ? progress : 0}|${mode}`;
  const [readyKey, setReadyKey] = useState("");

  useEffect(() => {
    if (!host || !enabled) return;
    let cancelled = false;
    let opened: View | null = null;
    loadEngine()
      .then(({ openView }) => {
        if (cancelled) return;
        opened = openView({
          host,
          code,
          locked,
          progress,
          mode,
          onReady: () => setReadyKey(key),
          onLost: () => setReadyKey(""),
        });
        view.current = opened;
      })
      .catch(() => {});
    return () => {
      cancelled = true;
      opened?.close();
      view.current = null;
      setReadyKey("");
    };
  }, [host, view, enabled, key, code, locked, progress, mode]);

  return enabled && readyKey === key;
}
