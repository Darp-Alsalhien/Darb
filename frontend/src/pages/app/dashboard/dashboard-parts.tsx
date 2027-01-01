import type { LucideIcon } from "lucide-react";
import { Landmark } from "lucide-react";
import type { ReactNode } from "react";
import { useTranslation } from "react-i18next";
import { Link } from "react-router-dom";

import { AddressText } from "@/components/address-text.tsx";
import { PageHeader } from "@/components/shared/page-header.tsx";
import {
  Card,
  CardContent,
  CardDescription,
  CardHeader,
  CardTitle,
} from "@/components/ui/card";
import { useAuth } from "@/features/auth/hooks/use-auth.ts";
import { useMosque } from "@/features/mosques/hooks/use-mosques.ts";
import { useWorkspace } from "@/features/workspace/context/workspace-provider.tsx";
import { translateRole } from "@/i18n/index.ts";

export interface DashboardLink {
  to: string;
  icon: LucideIcon;
  title: string;
  description: string;
}

export function DashboardLayout({
  links,
  lead,
  children,
}: {
  links: DashboardLink[];
  /** Today's work, shown above the shortcuts. */
  lead?: ReactNode;
  children?: ReactNode;
}) {
  const { t } = useTranslation(["app", "auth"]);
  const { user } = useAuth();

  return (
    <div className="auth-stagger flex flex-col gap-6">
      <PageHeader
        title={t("auth:dashboard.title")}
        description={
          user
            ? t("auth:dashboard.welcome", {
                name: user.fullName,
                role: translateRole(user.role),
              })
            : undefined
        }
      />
      {lead}
      <div className="grid grid-cols-2 gap-3 sm:gap-4">
        {links.map((link) => (
          <Link key={link.to} to={link.to}>
            <Card className="h-full transition-colors hover:bg-muted/40">
              <CardHeader className="max-sm:px-3">
                <CardTitle className="flex items-center gap-2 text-lg max-sm:text-base">
                  <link.icon className="text-primary" />
                  {link.title}
                </CardTitle>
                <CardDescription className="max-sm:hidden">{link.description}</CardDescription>
              </CardHeader>
            </Card>
          </Link>
        ))}
        {children}
      </div>
    </div>
  );
}

export function MyMosqueCard() {
  const { t } = useTranslation("app");
  const { profile, needsOnboarding } = useWorkspace();
  const { data: mosque } = useMosque(profile?.mosqueId ?? "", {
    enabled: Boolean(profile?.mosqueId),
  });

  if (needsOnboarding || !profile?.mosqueId) return null;

  return (
    <Card className="col-span-2 h-full border-primary/20 sm:col-span-1">
      <CardHeader>
        <CardTitle className="flex items-center gap-2 text-lg">
          <Landmark className="text-primary" />
          {t("dashboard.myMosque")}
        </CardTitle>
        <CardDescription>{t("dashboard.myMosqueDescription")}</CardDescription>
      </CardHeader>
      <CardContent>
        <p className="font-medium">{profile.mosqueName}</p>
        {mosque ? <AddressText mosque={mosque} /> : null}
      </CardContent>
    </Card>
  );
}
