import { useEffect, useRef, useState, type MouseEvent } from "react";
import { useTranslation } from "react-i18next";

import { useAuth } from "@/features/auth/hooks/use-auth.ts";
import { normalizeApiRole } from "@/lib/navigation/app-nav.ts";
import { cn } from "@/lib/utils.ts";

import { groupBadges, nextBadge } from "../badge-families.ts";
import type { JourneyBadge } from "../types/index.ts";
import { BadgeArt } from "./badge-art.tsx";
import { BadgeDialog } from "./badge-dialog.tsx";

type Open = (badge: JourneyBadge, event: MouseEvent<HTMLButtonElement>) => void;

function BadgeTile({
  badge,
  isNext,
  visible,
  onOpen,
  forStudent,
}: {
  badge: JourneyBadge;
  isNext: boolean;
  visible: boolean;
  onOpen: Open;
  forStudent: boolean;
}) {
  const { t } = useTranslation("journey");
  const progress = Math.min(badge.progress, badge.target);

  return (
    <li className="min-w-0">
      <button
        type="button"
        aria-haspopup="dialog"
        onClick={(event) => onOpen(badge, event)}
        className={cn(
        "flex h-full w-full cursor-pointer flex-col items-center gap-2 rounded-xl border p-3 text-center transition-shadow hover:shadow-md focus-visible:ring-2 focus-visible:ring-ring focus-visible:outline-hidden motion-reduce:transition-none",
        badge.earned ? "border-accent bg-accent/10" : "border-border bg-card",
        isNext && "border-2 border-primary",
      )}
    >
      {isNext ? (
        <span className="rounded-full bg-primary px-2 py-0.5 text-xs font-semibold text-primary-foreground">
          {t("badges.next")}
        </span>
      ) : null}
      <BadgeArt
        code={badge.code}
        earned={badge.earned}
        progress={progress / badge.target}
        visible={visible}
      />
      <span className="text-sm leading-snug font-semibold wrap-break-word hyphens-auto">
        {t(`badges.names.${badge.code}`, { defaultValue: t("badges.unknown") })}
      </span>
      <span className="text-xs wrap-break-word hyphens-auto text-muted-foreground">
        {t(`badges.descriptions.${badge.code}`, { defaultValue: "" })}
      </span>
      {forStudent && (badge.earned || isNext) ? (
        <span className="text-xs wrap-break-word hyphens-auto">
          {t(`badges.cheers.${badge.code}`, { defaultValue: "" })}
        </span>
      ) : null}
      {badge.earned ? (
        <span className="mt-auto text-xs font-semibold text-primary">
          {t("badges.earned")}
        </span>
      ) : (
        <span className="mt-auto flex w-full flex-col gap-1">
          <span aria-hidden="true" className="h-1.5 w-full overflow-hidden rounded-full bg-muted">
            <span
              className="block h-full rounded-full bg-primary"
              style={{ width: `${(progress / badge.target) * 100}%` }}
            />
          </span>
          <span className="text-xs text-muted-foreground tabular-nums">
            {t("badges.progress", { progress, target: badge.target })}
          </span>
        </span>
      )}
      </button>
    </li>
  );
}

// A lone last tile on a phone takes the full row instead of hanging on one side.
const GRID =
  "grid grid-cols-2 gap-3 max-sm:[&>li:last-child:nth-child(odd)]:col-span-2 sm:grid-cols-3 lg:grid-cols-4";

/** True once the element has come near the screen. */
function useSeen() {
  const [seen, setSeen] = useState(() => !("IntersectionObserver" in window));
  const [element, ref] = useState<HTMLElement | null>(null);

  useEffect(() => {
    if (!element || seen) return;
    const observer = new IntersectionObserver(
      (entries) => entries.some((e) => e.isIntersecting) && setSeen(true),
      { rootMargin: "100px" },
    );
    observer.observe(element);
    return () => observer.disconnect();
  }, [element, seen]);

  return [ref, seen] as const;
}

function Tiles({
  badges,
  next,
  className,
  onOpen,
  forStudent,
}: {
  badges: JourneyBadge[];
  next: JourneyBadge | undefined;
  className: string;
  onOpen: Open;
  forStudent: boolean;
}) {
  const [ref, seen] = useSeen();

  return (
    <ul ref={ref} className={className}>
      {badges.map((badge) => (
        <BadgeTile
          key={badge.code}
          badge={badge}
          isNext={badge === next}
          visible={seen}
          onOpen={onOpen}
          forStudent={forStudent}
        />
      ))}
    </ul>
  );
}

/**
 * Badges with progress, by family, with the nearest unearned one marked. Selecting one opens it.
 * `grouped={false}` keeps the given order without family headings.
 * Card content only: wrap it in a SectionCard.
 */
export function BadgeGrid({
  badges,
  grouped = true,
}: {
  badges: JourneyBadge[];
  grouped?: boolean;
}) {
  const { t } = useTranslation("journey");
  const { user } = useAuth();
  const [open, setOpen] = useState<string | null>(null);
  const opener = useRef<HTMLElement | null>(null);
  // The cheer speaks to the student who earned the badge. A parent looking at a child gets none.
  const forStudent = !!user && normalizeApiRole(user.role) === "STUDENT";

  if (badges.length === 0) {
    return <p className="text-sm text-muted-foreground">{t("badges.empty")}</p>;
  }

  const next = nextBadge(badges);
  const onOpen: Open = (badge, event) => {
    opener.current = event.currentTarget;
    setOpen(badge.code);
  };

  return (
    <>
      {grouped ? (
        <div className="flex flex-col gap-5">
          {groupBadges(badges).map((group) => (
            <div key={group.family} className="flex flex-col gap-2">
              <h3 className="text-lg">{t(`badges.families.${group.family}`)}</h3>
              <Tiles badges={group.badges} next={next} className={GRID} onOpen={onOpen} forStudent={forStudent} />
            </div>
          ))}
        </div>
      ) : (
        <Tiles
          badges={badges}
          next={next}
          className="grid grid-cols-2 gap-3 lg:grid-cols-4"
          onOpen={onOpen}
          forStudent={forStudent}
        />
      )}
      <BadgeDialog
        badge={badges.find((b) => b.code === open) ?? null}
        onClose={() => setOpen(null)}
        returnFocus={opener}
        forStudent={forStudent}
      />
    </>
  );
}
