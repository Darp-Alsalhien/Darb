import { MenuIcon, XIcon } from "lucide-react";
import { motion, useReducedMotion, useScroll, useTransform } from "motion/react";
import { useState } from "react";
import { useTranslation } from "react-i18next";
import { Link, useParams } from "react-router-dom";

import { DarbLogoMark } from "@/components/icons/DarbLogoMark.tsx";
import { LocaleSwitcher } from "@/components/layout/LocaleSwitcher.tsx";
import { ButtonLink } from "@/components/ui/Button.tsx";
import { siteConfig } from "@/config/site.ts";
import { cn } from "@/lib/utils.ts";

const NAV_ITEMS = [
  { href: "#features", key: "features" },
  { href: "#how", key: "how" },
  { href: "#audiences", key: "audiences" },
  { href: "#apps", key: "apps" },
] as const;

export function Header() {
  const { t } = useTranslation();
  const { locale = "en" } = useParams<{ locale: string }>();
  const [open, setOpen] = useState(false);
  const reduce = useReducedMotion();
  const { scrollY } = useScroll();
  const headerBg = useTransform(
    scrollY,
    [0, 80],
    ["rgba(247,243,235,0)", "rgba(247,243,235,0.92)"],
  );
  const border = useTransform(
    scrollY,
    [0, 80],
    ["rgba(217,210,196,0)", "rgba(217,210,196,0.9)"],
  );

  return (
    <motion.header
      className="sticky top-0 z-40 backdrop-blur-md"
      style={
        reduce
          ? undefined
          : {
              backgroundColor: headerBg,
              borderBottomColor: border,
              borderBottomWidth: 1,
            }
      }
    >
      <div className="mx-auto flex h-16 max-w-6xl items-center justify-between gap-4 px-4 sm:px-6 lg:px-8">
        <Link
          to={`/${locale}`}
          className="group inline-flex items-center gap-2.5 no-underline"
          aria-label={t("hero.brand")}
        >
          <span className="relative flex size-9 shrink-0 items-center justify-center rounded-full shadow-[0_0_0_1px_color-mix(in_srgb,var(--accent)_35%,transparent),0_2px_8px_color-mix(in_srgb,#000_12%,transparent)] transition-shadow group-hover:shadow-[0_0_0_1px_color-mix(in_srgb,var(--accent)_55%,transparent),0_4px_14px_color-mix(in_srgb,#000_16%,transparent)]">
            <DarbLogoMark className="size-full rounded-full" />
          </span>
          <span className="font-serif text-2xl font-semibold tracking-tight text-primary">
            {t("hero.brand")}
          </span>
        </Link>

        <nav className="hidden items-center gap-7 md:flex" aria-label="Primary">
          {NAV_ITEMS.map((item) => (
            <a
              key={item.key}
              href={item.href}
              className="text-sm font-medium text-muted-foreground no-underline transition-colors hover:text-foreground"
            >
              {t(`nav.${item.key}`)}
            </a>
          ))}
        </nav>

        <div className="hidden items-center gap-3 md:flex">
          <LocaleSwitcher />
          <ButtonLink href={siteConfig.webAppUrl} external variant="primary">
            {t("nav.openApp")}
          </ButtonLink>
        </div>

        <button
          type="button"
          className="inline-flex size-10 items-center justify-center rounded-full border border-border bg-card/80 md:hidden"
          aria-expanded={open}
          aria-controls="mobile-nav"
          aria-label={t("nav.menu")}
          onClick={() => setOpen((value) => !value)}
        >
          {open ? <XIcon className="size-5" /> : <MenuIcon className="size-5" />}
        </button>
      </div>

      <div
        id="mobile-nav"
        className={cn(
          "border-t border-border bg-background/95 px-4 py-4 md:hidden",
          open ? "block" : "hidden",
        )}
      >
        <nav className="flex flex-col gap-3" aria-label="Mobile">
          {NAV_ITEMS.map((item) => (
            <a
              key={item.key}
              href={item.href}
              className="rounded-lg px-2 py-2 text-sm font-medium text-foreground no-underline hover:bg-secondary"
              onClick={() => setOpen(false)}
            >
              {t(`nav.${item.key}`)}
            </a>
          ))}
        </nav>
        <div className="mt-4 flex flex-col gap-3">
          <LocaleSwitcher className="w-full justify-between" />
          <ButtonLink
            href={siteConfig.webAppUrl}
            external
            variant="primary"
            className="w-full"
          >
            {t("nav.openApp")}
          </ButtonLink>
        </div>
      </div>
    </motion.header>
  );
}
