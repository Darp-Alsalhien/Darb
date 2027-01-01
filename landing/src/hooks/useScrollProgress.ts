import { useEffect, useState, type RefCallback } from "react";

import { useReducedMotion } from "./useMediaQuery.ts";

/**
 * Sets `--p` (0 to 1) on the element as it scrolls up the screen, for CSS to draw
 * with. Without JavaScript or with reduced motion `--p` stays unset, which the
 * styles read as 1: everything complete and still.
 */
export function useScrollProgress(): RefCallback<HTMLElement> {
  const [node, setNode] = useState<HTMLElement | null>(null);
  const reduced = useReducedMotion();

  useEffect(() => {
    if (!node || reduced) return;
    let frame = 0;
    const update = () => {
      frame = 0;
      const { top, height } = node.getBoundingClientRect();
      const view = window.innerHeight;
      const travel = view * 0.3 + Math.min(height, view) * 0.35;
      const p = Math.min(1, Math.max(0, (view * 0.92 - top) / travel));
      node.style.setProperty("--p", p.toFixed(3));
    };
    const schedule = () => {
      frame ||= requestAnimationFrame(update);
    };
    update();
    window.addEventListener("scroll", schedule, { passive: true });
    window.addEventListener("resize", schedule);
    return () => {
      cancelAnimationFrame(frame);
      window.removeEventListener("scroll", schedule);
      window.removeEventListener("resize", schedule);
      node.style.removeProperty("--p");
    };
  }, [node, reduced]);

  return setNode;
}
