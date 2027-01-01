import { MenuIcon, XIcon } from "lucide-react";
import { useRef, useState, type KeyboardEvent } from "react";
import { useTranslation } from "react-i18next";

import { DarbLogoMark } from "@/components/icons/DarbLogoMark.tsx";
import { LocaleSwitcher } from "@/components/layout/LocaleSwitcher.tsx";
import { ButtonLink } from "@/components/ui/Button.tsx";
import { siteConfig } from "@/config/site.ts";
import { currentLocale } from "@/i18n/index.ts";
import { NAV_ITEMS } from "@/lib/nav.ts";
import { cn } from "@/lib/utils.ts";

/** `base` is the home page the section anchors belong to ("" on the home page, "/en" on legal pages). */
export function Header({ base = "" }: { base?: string }) {
  const { t } = useTranslation();
  const locale = currentLocale();
  const [open, setOpen] = useState(false);
  const toggle = useRef<HTMLButtonElement>(null);

  function onKeyDown(event: KeyboardEvent) {
    if (event.key === "Escape" && open) {
      setOpen(false);
      toggle.current?.focus();
    }
  }

  return (
    <header
      className="sticky top-0 z-40 border-b border-border bg-background/95 backdrop-blur-md"
      onKeyDown={onKeyDown}
    >
      <a
        href="#main"
        className="sr-only rounded-full bg-card px-4 py-2 text-sm font-semibold text-foreground focus:not-sr-only focus:absolute focus:start-4 focus:top-3 focus:z-50"
      >
        {t("nav.skip")}
      </a>
      <div className="mx-auto flex h-16 max-w-6xl items-center justify-between gap-4 px-4 sm:px-6 lg:px-8">
        <a href={`/${locale}`} className="inline-flex items-center gap-2.5 no-underline">
          <DarbLogoMark className="size-9 rounded-full" />
          <span className="font-serif text-2xl font-semibold text-primary">{t("hero.brand")}</span>
        </a>

        <nav className="hidden items-center gap-5 lg:flex" aria-label={t("nav.primary")}>
          {NAV_ITEMS.map((item) => (
            <a
              key={item.key}
              href={`${base}${item.href}`}
              className="text-sm font-medium whitespace-nowrap text-muted-foreground no-underline hover:text-foreground"
            >
              {t(`nav.${item.key}`)}
            </a>
          ))}
        </nav>

        <div className="hidden items-center gap-3 lg:flex">
          <LocaleSwitcher />
          <ButtonLink href={siteConfig.webAppUrl} external variant="primary" className="whitespace-nowrap">
            {t("nav.openApp")}
          </ButtonLink>
        </div>

        <button
          ref={toggle}
          type="button"
          className="inline-flex size-11 items-center justify-center rounded-full border border-border bg-card lg:hidden"
          aria-expanded={open}
          aria-controls="mobile-nav"
          aria-label={t("nav.menu")}
          onClick={() => setOpen((value) => !value)}
        >
          {open ? <XIcon className="size-5" aria-hidden /> : <MenuIcon className="size-5" aria-hidden />}
        </button>
      </div>

      <div
        id="mobile-nav"
        className={cn(
          "absolute inset-x-0 top-full max-h-[calc(100svh-4rem)] overflow-y-auto border-b border-border bg-background shadow-xl px-4 py-4 lg:hidden",
          open ? "block" : "hidden",
        )}
      >
        <nav className="flex flex-col gap-1" aria-label={t("nav.primary")}>
          {NAV_ITEMS.map((item) => (
            <a
              key={item.key}
              href={`${base}${item.href}`}
              className="flex min-h-11 items-center rounded-lg px-2 font-medium text-foreground no-underline hover:bg-secondary"
              onClick={() => setOpen(false)}
            >
              {t(`nav.${item.key}`)}
            </a>
          ))}
        </nav>
        <div className="mt-4 flex flex-col gap-3">
          <LocaleSwitcher className="w-full justify-between" />
          <ButtonLink href={siteConfig.webAppUrl} external variant="primary" className="w-full">
            {t("nav.openApp")}
          </ButtonLink>
        </div>
      </div>
    </header>
  );
}
