import type { RefObject } from "react";
import { useTranslation } from "react-i18next";

import { TreasureViewer } from "@/components/treasury/index.ts";
import {
  Dialog,
  DialogContent,
  DialogDescription,
  DialogTitle,
} from "@/components/ui/dialog.tsx";

import type { JourneyBadge } from "../types/index.ts";
import { isTreasureCode } from "../treasure-codes.ts";
import { BadgeArt } from "./badge-art.tsx";

/** One treasure up close. The viewer only exists while the dialog is open. */
export function BadgeDialog({
  badge,
  onClose,
  returnFocus,
  forStudent,
}: {
  badge: JourneyBadge | null;
  onClose: () => void;
  returnFocus: RefObject<HTMLElement | null>;
  forStudent: boolean;
}) {
  const { t } = useTranslation("journey");
  if (!badge) return null;

  const name = t(`badges.names.${badge.code}`, { defaultValue: t("badges.unknown") });
  const progress = Math.min(badge.progress, badge.target);
  // With reduced motion the viewer is a still picture, so it cannot promise turning.
  const still = window.matchMedia("(prefers-reduced-motion: reduce)").matches;

  return (
    <Dialog open onOpenChange={(open) => !open && onClose()}>
      <DialogContent finalFocus={returnFocus} className="text-center">
        <DialogTitle className="px-10">{name}</DialogTitle>
        {isTreasureCode(badge.code) ? (
          <TreasureViewer
            code={badge.code}
            earned={badge.earned}
            progress={progress / badge.target}
            label={t(still ? "badges.viewerStill" : "badges.viewer", { name })}
            className="mx-auto max-w-64"
          />
        ) : (
          <BadgeArt code={badge.code} earned={badge.earned} progress={0} />
        )}
        <DialogDescription className="text-foreground">
          {t(`badges.descriptions.${badge.code}`, { defaultValue: "" })}
        </DialogDescription>
        <p className="font-semibold">
          {badge.earned
            ? t(forStudent ? "badges.youEarned" : "badges.earned")
            : t("badges.progressWords", { progress, target: badge.target })}
        </p>
        {forStudent ? (
          <p className="text-muted-foreground">
            {t(`badges.cheers.${badge.code}`, { defaultValue: "" })}
          </p>
        ) : null}
      </DialogContent>
    </Dialog>
  );
}
