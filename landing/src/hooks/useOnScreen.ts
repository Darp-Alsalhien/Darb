import { useEffect, useState } from "react";

/** Whether the element is on screen now, and whether it ever has been. */
export function useOnScreen(element: Element | null): { visible: boolean; seen: boolean } {
  const [state, setState] = useState({ visible: false, seen: false });

  useEffect(() => {
    if (!element) return;
    const observer = new IntersectionObserver((entries) => {
      const visible = entries[entries.length - 1].isIntersecting;
      setState((old) => ({ visible, seen: old.seen || visible }));
    });
    observer.observe(element);
    return () => observer.disconnect();
  }, [element]);

  return state;
}
