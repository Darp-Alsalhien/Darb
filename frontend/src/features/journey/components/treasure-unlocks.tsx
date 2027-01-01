import { useEffect, useState } from "react";
import { useTranslation } from "react-i18next";
import { Link, useParams } from "react-router-dom";

import {
  preloadTreasury,
  TreasureUnlock,
} from "@/components/treasury/index.ts";
import { DEFAULT_LOCALE } from "@/i18n/index.ts";

import type { BadgeCode } from "../types/index.ts";
import { isTreasureCode } from "../treasure-codes.ts";

const AT_MOST = 3;

/** Plays newly earned treasures one after another, once `hold` is over. */
export function TreasureUnlocks({
  badges,
  hold,
}: {
  badges: BadgeCode[];
  hold: boolean;
}) {
  const { t } = useTranslation("journey");
  const { locale = DEFAULT_LOCALE } = useParams<{ locale: string }>();
  const codes = badges.filter(isTreasureCode);
  const shown = codes.slice(0, AT_MOST);
  const [index, setIndex] = useState(-1);

  useEffect(() => {
    let cancelled = false;
    // Fetched while the path still celebrates, shown when it is done.
    const loaded = preloadTreasury();
    if (!hold) {
      void loaded.then(() => {
        if (!cancelled) setIndex((i) => Math.max(i, 0));
      });
    }
    return () => {
      cancelled = true;
    };
  }, [hold]);

  const code = shown[index];
  const rest = codes.length - shown.length;

  if (code) {
    return (
      <TreasureUnlock
        code={code}
        active
        label={t(`badges.names.${code}`)}
        onDone={() => setIndex((i) => i + 1)}
      />
    );
  }

  return index >= shown.length && rest > 0 ? (
    <p className="rounded-xl border border-border bg-card px-4 py-3 text-sm">
      {t("celebrate.more", { count: rest })}{" "}
      <Link to={`/${locale}/journey`} className="font-semibold text-primary underline">
        {t("path.open")}
      </Link>
    </p>
  ) : null;
}
