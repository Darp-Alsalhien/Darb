import type { ReactNode } from "react";
import { useTranslation } from "react-i18next";

import { AppLogoLink } from "@/components/app-logo-link.tsx";
import { LocaleSwitcher } from "@/components/locale-switcher.tsx";
import { ValleyBanner, ValleyPanelArt } from "@/features/auth/components/valley-scene.tsx";
import { cn } from "@/lib/utils.ts";

type AuthShellProps = {
  title: string;
  subtitle?: string;
  children: ReactNode;
  footer?: ReactNode;
  className?: string;
};

export function AuthShell({
  title,
  subtitle,
  children,
  footer,
  className,
}: AuthShellProps) {
  const { t } = useTranslation("common");

  return (
    <div
      className={cn(
        "grid min-h-svh lg:grid-cols-[minmax(0,1.05fr)_minmax(0,1fr)]",
        className,
      )}
    >

      {/* The art sits between the header and the text, so they can never overlap it.
          Its sky and ground bleed out behind both, which makes the panel one picture. */}
      <aside className="relative hidden flex-col overflow-hidden bg-[#072b30] text-primary-foreground lg:sticky lg:top-0 lg:flex lg:h-svh">
        <div className="relative z-10 flex items-start justify-between gap-4 px-10 pt-10">
          <AppLogoLink variant="onPrimary" size="lg" />
          <LocaleSwitcher variant="onPrimary" />
        </div>

        <ValleyPanelArt className="relative mx-6 my-2 min-h-0 flex-1" />

        <div className="relative z-10 flex flex-col gap-4 px-10 pt-6 pb-8">
          <div className="flex max-w-md flex-col gap-3">
            <p className="font-serif text-4xl leading-tight font-semibold tracking-tight">
              {t("tagline")}
            </p>
            <div className="h-1 w-16 rounded-full bg-accent" aria-hidden />
            <p className="text-sm leading-relaxed text-primary-foreground/85">
              {subtitle ?? t("tagline")}
            </p>
          </div>
          <p className="text-xs text-primary-foreground/70">
            © {new Date().getFullYear()} {t("appName")}
          </p>
        </div>
      </aside>

      <div className="flex flex-col">
        <header className="flex items-center justify-between gap-4 border-b border-border bg-background/80 px-6 py-4 backdrop-blur-sm lg:hidden">
          <AppLogoLink size="md" />
          <LocaleSwitcher />
        </header>
        <ValleyBanner className="relative h-28 shrink-0 sm:h-36 lg:hidden" />

        <main className="flex flex-1 flex-col items-center justify-center px-6 py-10 sm:px-10">
          <div className="auth-stagger flex w-full max-w-md flex-col gap-8">
            <div className="flex flex-col gap-2 text-start">
              <h1 className="font-serif text-3xl font-semibold tracking-tight text-foreground sm:text-4xl">
                {title}
              </h1>
              {subtitle ? (
                <p className="text-sm text-muted-foreground">{subtitle}</p>
              ) : null}
            </div>

            {children}

            {footer ? (
              <div className="border-t border-border pt-6 text-center text-sm text-muted-foreground">
                {footer}
              </div>
            ) : null}
          </div>
        </main>
      </div>
    </div>
  );
}
