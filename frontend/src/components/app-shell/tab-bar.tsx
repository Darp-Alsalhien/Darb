import { MenuIcon } from "lucide-react";
import { useTranslation } from "react-i18next";
import { Link, useLocation, useParams } from "react-router-dom";

import { useSidebar } from "@/components/ui/sidebar";
import { DEFAULT_LOCALE } from "@/i18n/index.ts";
import { getTabItemsForRole } from "@/lib/navigation/app-nav.ts";
import { cn } from "@/lib/utils.ts";

const tabClass =
  "flex min-h-14 min-w-11 flex-1 flex-col items-center justify-center gap-1 px-0.5 text-xs outline-none focus-visible:ring-2 focus-visible:ring-inset focus-visible:ring-ring [&_svg]:size-5";

/** Bottom navigation for phones (under 768px). */
export function TabBar({ role }: { role: string }) {
  const { t } = useTranslation("app");
  const { locale } = useParams<{ locale: string }>();
  const { pathname } = useLocation();
  const { openMobile, setOpenMobile } = useSidebar();
  const localePrefix = locale ?? DEFAULT_LOCALE;

  return (
    <nav
      aria-label={t("shell.tabBar")}
      className="fixed inset-x-0 bottom-0 z-40 flex border-t border-border bg-card pr-[env(safe-area-inset-right)] pb-[env(safe-area-inset-bottom)] pl-[env(safe-area-inset-left)] md:hidden"
    >
      {getTabItemsForRole(role).map((item) => {
        const href = `/${localePrefix}${item.href}`;
        const isActive = pathname === href || pathname.startsWith(`${href}/`);
        // A short tab label keeps the full name as the accessible name (aria-label).
        const shortKey = item.tabLabelKey;
        return (
          <Link
            key={item.id}
            to={href}
            aria-current={isActive ? "page" : undefined}
            aria-label={shortKey ? t(item.tabAriaKey ?? item.labelKey) : undefined}
            className={cn(
              tabClass,
              isActive ? "font-semibold text-primary" : "text-muted-foreground",
            )}
          >
            <item.icon aria-hidden />
            <span className="max-w-full truncate">{t(shortKey ?? item.labelKey)}</span>
          </Link>
        );
      })}
      <button
        type="button"
        onClick={() => setOpenMobile(true)}
        aria-haspopup="dialog"
        aria-expanded={openMobile}
        className={cn(tabClass, "text-muted-foreground")}
      >
        <MenuIcon aria-hidden />
        <span className="max-w-full truncate">{t("nav.more")}</span>
      </button>
    </nav>
  );
}
