import { useCallback, useSyncExternalStore } from "react";

const QUERY = "(prefers-reduced-motion: reduce)";
let webgl: boolean | undefined;

function hasWebGL(): boolean {
  if (webgl === undefined) {
    try {
      const context = document.createElement("canvas").getContext("webgl2");
      context?.getExtension("WEBGL_lose_context")?.loseContext();
      webgl = context !== null;
    } catch {
      webgl = false;
    }
  }
  return webgl;
}

/** False with reduced motion (no canvas is ever made then) or without WebGL. */
export function use3d(): boolean {
  const subscribe = useCallback((notify: () => void) => {
    const list = window.matchMedia(QUERY);
    list.addEventListener("change", notify);
    return () => list.removeEventListener("change", notify);
  }, []);
  const reducedMotion = useSyncExternalStore(subscribe, () => window.matchMedia(QUERY).matches);
  return !reducedMotion && hasWebGL();
}
