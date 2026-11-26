import { useEffect, useRef, useState } from "react";
import { useTranslation } from "react-i18next";

import { cn } from "@/lib/utils.ts";

import { JourneyFigure } from "./journey-figure.tsx";
import { journeyLevelLabel, type JourneyPeerRow } from "../lib/journey-peer-rows.ts";

// Keeps the DOM small on mosques with hundreds of students.
const INITIAL_VISIBLE_ROWS = 60;

interface JourneyPeerListProps {
  peers: JourneyPeerRow[];
  onSelect: (studentId: string) => void;
}

export function JourneyPeerList({ peers, onSelect }: JourneyPeerListProps) {
  const { t } = useTranslation("app");
  const [expanded, setExpanded] = useState(false);
  const firstRevealedRow = useRef<HTMLButtonElement>(null);

  // The Show all button unmounts on expand; hand focus to the first newly revealed row.
  useEffect(() => {
    if (expanded) firstRevealedRow.current?.focus();
  }, [expanded]);

  if (peers.length === 0) return null;

  const visiblePeers = expanded ? peers : peers.slice(0, INITIAL_VISIBLE_ROWS);

  return (
    <section className="mt-4 flex flex-col gap-2">
      <h2 className="text-sm font-semibold">
        {t("journey.studentsHere", { count: peers.length })}
      </h2>
      <ul className="flex flex-col gap-2">
        {visiblePeers.map((peer, index) => (
          <li key={peer.studentId}>
            <button
              ref={index === INITIAL_VISIBLE_ROWS ? firstRevealedRow : undefined}
              type="button"
              onClick={() => onSelect(peer.studentId)}
              className="flex min-h-11 w-full items-center gap-3 rounded-lg border border-current/20 bg-[var(--journey-card)] px-3 py-2 text-start text-[var(--journey-card-ink)] outline-none focus-visible:ring-2 focus-visible:ring-[var(--journey-self)]"
            >
              <JourneyFigure
                figure={peer.figure}
                size={28}
                className={cn(
                  "shrink-0",
                  peer.isSelf ? "text-[var(--journey-self)]" : "text-[var(--journey-peer)]",
                )}
              />
              <span className="flex min-w-0 flex-1 flex-col">
                <span className="flex items-center gap-2">
                  <span className="truncate text-sm font-medium">{peer.displayName}</span>
                  {peer.isSelf ? (
                    <span className="shrink-0 rounded-full border border-current/40 px-2 text-xs">
                      {t("journey.you")}
                    </span>
                  ) : null}
                </span>
                <span className="text-xs">{journeyLevelLabel(peer.landmarkPage, t)}</span>
                {peer.circles.length > 0 ? (
                  <span className="truncate text-xs opacity-80">
                    {peer.circles.map((circle) => circle.name).join(", ")}
                  </span>
                ) : null}
              </span>
            </button>
          </li>
        ))}
      </ul>
      {!expanded && peers.length > INITIAL_VISIBLE_ROWS ? (
        <button
          type="button"
          onClick={() => setExpanded(true)}
          className="min-h-11 self-start rounded-lg border border-current/40 px-4 text-sm font-medium outline-none focus-visible:ring-2 focus-visible:ring-[var(--journey-self)]"
        >
          {t("journey.showAll", { count: peers.length })}
        </button>
      ) : null}
    </section>
  );
}
