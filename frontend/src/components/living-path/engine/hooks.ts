import { useCallback, useEffect, useState, useSyncExternalStore } from "react";

export function useMediaQuery(query: string): boolean {
  const subscribe = useCallback(
    (notify: () => void) => {
      const list = window.matchMedia(query);
      list.addEventListener("change", notify);
      return () => list.removeEventListener("change", notify);
    },
    [query],
  );
  return useSyncExternalStore(subscribe, () => window.matchMedia(query).matches);
}

function subscribeDirection(notify: () => void) {
  const observer = new MutationObserver(notify);
  observer.observe(document.documentElement, {
    subtree: true,
    attributes: true,
    attributeFilter: ["dir"],
  });
  return () => observer.disconnect();
}

export function useIsRtl(element: HTMLElement | null): boolean {
  return useSyncExternalStore(subscribeDirection, () =>
    element
      ? getComputedStyle(element).direction === "rtl"
      : document.documentElement.dir === "rtl",
  );
}

/** True while the element is on screen and the tab is visible. */
export function useIsShowing(element: HTMLElement | null): boolean {
  const [onScreen, setOnScreen] = useState(false);
  const [tabVisible, setTabVisible] = useState(() => !document.hidden);

  useEffect(() => {
    if (!element) return;
    const observer = new IntersectionObserver((entries) => {
      setOnScreen(entries[entries.length - 1].isIntersecting);
    });
    observer.observe(element);
    return () => observer.disconnect();
  }, [element]);

  useEffect(() => {
    const update = () => setTabVisible(!document.hidden);
    document.addEventListener("visibilitychange", update);
    return () => document.removeEventListener("visibilitychange", update);
  }, []);

  return onScreen && tabVisible;
}

let webgl: boolean | undefined;

export function hasWebGL(): boolean {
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
