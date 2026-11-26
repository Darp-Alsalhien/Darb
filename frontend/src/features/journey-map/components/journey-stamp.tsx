import type { ReactNode } from "react";
import { cn } from "../../../lib/utils.ts";
import type { JuzGateState, PageStampState } from "../lib/journey-view-model.ts";

type JourneyStampState = PageStampState | JuzGateState;

const STAMP_COLOR_CLASS_NAMES: Record<JourneyStampState, string> = {
  fog: "text-[var(--journey-ink)]",
  progress: "text-[var(--journey-ink)]",
  sprout: "text-[var(--journey-sprout)]",
  stamped: "text-[var(--journey-stamp)]",
  gate: "text-[var(--journey-gate)]",
};

export function JourneyStamp({
  state,
  size = 16,
  className,
}: {
  state: JourneyStampState;
  size?: number;
  className?: string;
}) {
  return (
    <svg
      aria-hidden="true"
      focusable="false"
      width={size}
      height={size}
      viewBox="0 0 24 24"
      className={cn(STAMP_COLOR_CLASS_NAMES[state], className)}
    >
      {renderStampGlyph(state)}
    </svg>
  );
}

function renderStampGlyph(state: JourneyStampState): ReactNode {
  switch (state) {
    case "fog":
      return (
        <circle
          cx="12"
          cy="12"
          r="9"
          fill="none"
          stroke="currentColor"
          strokeWidth="2"
          strokeDasharray="3 3"
        />
      );
    case "sprout":
      return (
        <path
          d="M11 21h2v-8h-2z M12 13c0-5-4-7-8-7 0 4 3 7 8 7z M12 12c0-5 4-7 8-7 0 4-3 7-8 7z"
          fill="currentColor"
        />
      );
    case "stamped":
      return (
        <path
          d="M8 3h8a5 5 0 0 1 5 5v8a5 5 0 0 1-5 5H8a5 5 0 0 1-5-5V8a5 5 0 0 1 5-5z M6.1 12.9l4.1 4.1 7.7-7.7-1.8-1.8-5.9 5.9-2.3-2.3z"
          fill="currentColor"
          fillRule="evenodd"
        />
      );
    case "progress":
      return (
        <>
          <circle cx="12" cy="12" r="9" fill="none" stroke="currentColor" strokeWidth="2" />
          <path d="M12 3a9 9 0 0 1 0 18z" fill="currentColor" />
        </>
      );
    case "gate":
      return (
        <path
          d="M4 21V11Q4 3 12 3Q20 3 20 11V21H16V11Q16 8 12 8Q8 8 8 11V21Z"
          fill="currentColor"
        />
      );
    default: {
      const unhandledState: never = state;
      return unhandledState;
    }
  }
}
