import type { ReactNode } from "react";
import { Link, useLocation, useParams } from "react-router-dom";
import { useTranslation } from "react-i18next";

import { AppLogoLink } from "@/components/app-logo-link.tsx";
import { CapabilityChip } from "@/components/shared/capability-chip.tsx";
import { LocaleSwitcher } from "@/components/locale-switcher.tsx";
import { TabBar } from "@/components/app-shell/tab-bar.tsx";
import { Button } from "@/components/ui/button";
import { TooltipProvider } from "@/components/ui/tooltip";
import {
  DropdownMenu,
  DropdownMenuContent,
  DropdownMenuItem,
  DropdownMenuSeparator,
  DropdownMenuTrigger,
} from "@/components/ui/dropdown-menu";
import {
  Sidebar,
  SidebarContent,
  SidebarFooter,
  SidebarGroup,
  SidebarGroupContent,
  SidebarGroupLabel,
  SidebarHeader,
  SidebarInset,
  SidebarMenu,
  SidebarMenuButton,
  SidebarMenuItem,
  SidebarProvider,
  SidebarRail,
  SidebarTrigger,
  useSidebar,
} from "@/components/ui/sidebar";
import { useAuth } from "@/features/auth/hooks/use-auth.ts";
import { isRtlLocale, translateRole } from "@/i18n/index.ts";
import { getNavItemsForRole, mosqueNavMeta } from "@/lib/navigation/app-nav.ts";
import { LogOutIcon, UserIcon } from "lucide-react";

type AppShellProps = {
  children: ReactNode;
};

export function AppShell({ children }: AppShellProps) {
  return (
    <TooltipProvider>
      <SidebarProvider>
        <Shell>{children}</Shell>
      </SidebarProvider>
    </TooltipProvider>
  );
}

/** Split from AppShell so it can read the sidebar context. */
function Shell({ children }: AppShellProps) {
  const { t, i18n } = useTranslation(["app", "auth", "common"]);
  const { setOpenMobile } = useSidebar();
  const isRtl = isRtlLocale(i18n.language);
  const direction = isRtl ? "rtl" : "ltr";
  const { locale } = useParams<{ locale: string }>();
  const location = useLocation();
  const { user, logout } = useAuth();
  const localePrefix = locale ?? "en";
  const navItems = user ? getNavItemsForRole(user.role) : [];

  return (
    <>
      <a
        href="#main-content"
        className="sr-only rounded-lg bg-primary text-primary-foreground focus:not-sr-only focus:fixed focus:start-2 focus:top-2 focus:z-[60] focus:px-4 focus:py-3"
      >
        {t("shell.skipToContent")}
      </a>
      <Sidebar
        collapsible="icon"
        side={isRtl ? "right" : "left"}
        dir={direction}
        className="border-border"
      >
        <SidebarHeader className="brand-panel-pattern border-b border-border/60 px-4 py-4">
          <AppLogoLink size="sm" />
        </SidebarHeader>
        <SidebarContent>
          <SidebarGroup>
            <SidebarGroupLabel>{t("nav.section")}</SidebarGroupLabel>
            <SidebarGroupContent>
              <SidebarMenu>
                {navItems.map((item) => {
                  const href = `/${localePrefix}${item.href}`;
                  const isActive =
                    location.pathname === href ||
                    location.pathname.startsWith(`${href}/`);
                  const navMeta =
                    item.id === "mosques" && user ? mosqueNavMeta(user.role) : null;
                  const labelKey = navMeta?.labelKey ?? item.labelKey;
                  const NavIcon = navMeta?.icon ?? item.icon;
                  return (
                    <SidebarMenuItem key={item.id}>
                      <SidebarMenuButton
                        isActive={isActive}
                        render={
                          <Link
                            to={href}
                            aria-current={isActive ? "page" : undefined}
                            onClick={() => setOpenMobile(false)}
                          />
                        }
                        tooltip={{
                          children: t(labelKey),
                          side: isRtl ? "left" : "right",
                        }}
                        className="text-start max-md:min-h-11"
                      >
                        <NavIcon />
                        <span>{t(labelKey)}</span>
                      </SidebarMenuButton>
                    </SidebarMenuItem>
                  );
                })}
              </SidebarMenu>
            </SidebarGroupContent>
          </SidebarGroup>
        </SidebarContent>
        <SidebarFooter className="border-t border-border p-2">
          {user ? (
            <p className="truncate px-2 text-xs text-muted-foreground">
              {user.fullName} · {translateRole(user.role)}
            </p>
          ) : null}
        </SidebarFooter>
        <SidebarRail
          aria-label={t("shell.toggleSidebar")}
          title={t("shell.toggleSidebar")}
        />
      </Sidebar>
      <SidebarInset>
        <header className="flex h-14 shrink-0 items-center justify-between gap-4 border-b border-border bg-card/80 px-4 backdrop-blur-sm">
          <div className="flex min-w-0 items-center gap-2">
            <SidebarTrigger
              aria-label={t("shell.toggleSidebar")}
              className="max-md:size-11 rtl:[&_svg]:-scale-x-100"
            />
            <CapabilityChip className="hidden sm:inline-flex" />
          </div>
          <div className="flex items-center gap-2">
            <LocaleSwitcher />
            <DropdownMenu dir={direction}>
              <DropdownMenuTrigger asChild>
                <Button
                  variant="outline"
                  size="sm"
                  className="max-md:size-11 max-md:px-0"
                >
                  <UserIcon data-icon="inline-start" />
                  <span className="max-w-48 truncate max-md:sr-only">
                    {user?.fullName ?? t("nav.account")}
                  </span>
                </Button>
              </DropdownMenuTrigger>
              <DropdownMenuContent align="end">
                <DropdownMenuItem asChild className="max-md:min-h-11">
                  <Link to={`/${localePrefix}/settings/profile`}>
                    {t("nav.profile")}
                  </Link>
                </DropdownMenuItem>
                <DropdownMenuItem asChild className="max-md:min-h-11">
                  <Link to={`/${localePrefix}/settings/change-password`}>
                    {t("auth:changePassword.title")}
                  </Link>
                </DropdownMenuItem>
                <DropdownMenuSeparator />
                <DropdownMenuItem onClick={logout} className="max-md:min-h-11">
                  <LogOutIcon data-icon="inline-start" className="rtl:-scale-x-100" />
                  {t("auth:dashboard.signOut")}
                </DropdownMenuItem>
              </DropdownMenuContent>
            </DropdownMenu>
          </div>
        </header>
        {/* SidebarInset already renders <main>. */}
        <div
          id="main-content"
          tabIndex={-1}
          className="flex min-w-0 flex-1 flex-col gap-6 p-4 outline-none max-md:pb-[calc(5rem+env(safe-area-inset-bottom))] md:p-6"
        >
          {children}
        </div>
      </SidebarInset>
      {user ? <TabBar role={user.role} /> : null}
    </>
  );
}
