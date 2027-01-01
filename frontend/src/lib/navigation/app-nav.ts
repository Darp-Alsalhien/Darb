import type { LucideIcon } from "lucide-react";
import {
  Award,
  Bell,
  CircleDot,
  ClipboardList,
  CreditCard,
  FileText,
  GraduationCap,
  House,
  LayoutDashboard,
  MessageSquare,
  Route,
  Landmark,
  Settings,
  UserCheck,
  Users,
} from "lucide-react";

import type { UserRole } from "@/lib/types/api.ts";

export type NavItem = {
  id: string;
  labelKey: string;
  /**
   * Shorter label for the phone tab bar only. It must be contained in the full label, so the
   * visible text stays inside the accessible name (WCAG 2.5.3, label in name).
   */
  tabLabelKey?: string;
  /** Accessible name of the tab when tabLabelKey is used; it must contain the visible label. */
  tabAriaKey?: string;
  href: string;
  icon: LucideIcon;
  roles: UserRole[];
};

export const APP_NAV_ITEMS: NavItem[] = [
  {
    id: "home",
    labelKey: "nav.home",
    href: "/dashboard",
    icon: House,
    roles: ["STUDENT", "PARENT", "TEACHER"],
  },
  {
    id: "journey",
    labelKey: "nav.myPath",
    href: "/journey",
    icon: Route,
    roles: ["STUDENT"],
  },
  {
    id: "admin",
    labelKey: "nav.admin",
    href: "/admin",
    icon: LayoutDashboard,
    roles: ["SUPER_ADMIN", "MOSQUE_ADMIN"],
  },
  {
    id: "mosques",
    labelKey: "nav.mosques",
    href: "/mosques",
    icon: Landmark,
    roles: ["SUPER_ADMIN", "MOSQUE_ADMIN"],
  },
  {
    id: "mosque-admins",
    labelKey: "nav.mosqueAdmins",
    tabLabelKey: "nav.mosqueAdminsShort",
    tabAriaKey: "nav.mosqueAdminsTabAria",
    href: "/mosque-admins",
    icon: UserCheck,
    roles: ["SUPER_ADMIN"],
  },
  {
    id: "teachers",
    labelKey: "nav.teachers",
    href: "/teachers",
    icon: GraduationCap,
    roles: ["SUPER_ADMIN", "MOSQUE_ADMIN"],
  },
  {
    id: "students",
    labelKey: "nav.students",
    href: "/students",
    icon: Users,
    roles: ["SUPER_ADMIN", "MOSQUE_ADMIN", "TEACHER", "PARENT"],
  },
  {
    id: "parent-students",
    labelKey: "nav.parentStudents",
    href: "/parent-students",
    icon: Users,
    roles: ["SUPER_ADMIN", "MOSQUE_ADMIN"],
  },
  {
    id: "circles",
    labelKey: "nav.circles",
    href: "/circles",
    icon: CircleDot,
    roles: ["SUPER_ADMIN", "MOSQUE_ADMIN", "TEACHER", "STUDENT", "PARENT"],
  },
  {
    id: "enrollments",
    labelKey: "nav.enrollments",
    href: "/enrollments",
    icon: ClipboardList,
    roles: ["SUPER_ADMIN", "MOSQUE_ADMIN", "TEACHER"],
  },
  {
    id: "attendance",
    labelKey: "nav.attendance",
    href: "/attendance",
    icon: UserCheck,
    roles: ["SUPER_ADMIN", "MOSQUE_ADMIN", "TEACHER", "STUDENT", "PARENT"],
  },
  {
    id: "achievements",
    labelKey: "nav.achievements",
    href: "/achievements",
    icon: Award,
    roles: ["SUPER_ADMIN", "MOSQUE_ADMIN", "TEACHER", "STUDENT", "PARENT"],
  },
  {
    id: "messages",
    labelKey: "nav.messages",
    href: "/messages",
    icon: MessageSquare,
    roles: ["SUPER_ADMIN", "MOSQUE_ADMIN", "TEACHER", "STUDENT", "PARENT"],
  },
  {
    id: "notifications",
    labelKey: "nav.notifications",
    href: "/notifications",
    icon: Bell,
    roles: ["SUPER_ADMIN", "MOSQUE_ADMIN", "TEACHER", "STUDENT", "PARENT"],
  },
  {
    id: "payments",
    labelKey: "nav.payments",
    href: "/payments",
    icon: CreditCard,
    roles: ["SUPER_ADMIN", "MOSQUE_ADMIN"],
  },
  {
    id: "reports",
    labelKey: "nav.reports",
    href: "/reports",
    icon: FileText,
    roles: ["SUPER_ADMIN", "MOSQUE_ADMIN"],
  },
  {
    id: "profile",
    labelKey: "nav.profile",
    href: "/settings/profile",
    icon: Settings,
    roles: ["SUPER_ADMIN", "MOSQUE_ADMIN", "TEACHER", "STUDENT", "PARENT"],
  },
];

export function getNavItemsForRole(role: string): NavItem[] {
  const normalized = role.toUpperCase().replace(/-/g, "_") as UserRole;
  return APP_NAV_ITEMS.filter((item) => item.roles.includes(normalized));
}

/** Phone tab bar: four destinations per role; the fifth tab ("More") opens the sidebar. */
const TAB_IDS: Record<UserRole, string[]> = {
  STUDENT: ["home", "journey", "circles", "messages"],
  PARENT: ["home", "students", "attendance", "messages"],
  TEACHER: ["circles", "students", "attendance", "messages"],
  MOSQUE_ADMIN: ["admin", "students", "circles", "messages"],
  SUPER_ADMIN: ["mosques", "admin", "mosque-admins", "reports"],
};

export function getTabItemsForRole(role: string): NavItem[] {
  const items = getNavItemsForRole(role);
  return (TAB_IDS[normalizeApiRole(role)] ?? []).flatMap(
    (id) => items.find((item) => item.id === id) ?? [],
  );
}

export function mosqueNavMeta(role: string): { labelKey: string; icon: LucideIcon } {
  const normalized = role.toUpperCase().replace(/-/g, "_");
  if (normalized === "MOSQUE_ADMIN") {
    return { labelKey: "nav.mosqueSettings", icon: Settings };
  }
  return { labelKey: "nav.mosques", icon: Landmark };
}

export function getDefaultLandingPath(role: string): string {
  const normalized = role.toUpperCase().replace(/-/g, "_") as UserRole;
  switch (normalized) {
    case "SUPER_ADMIN":
      return "/mosques";
    case "MOSQUE_ADMIN":
      return "/admin";
    case "TEACHER":
      return "/circles";
    case "STUDENT":
      return "/dashboard";
    case "PARENT":
      return "/dashboard";
    default:
      return "/dashboard";
  }
}

export function normalizeApiRole(role: string): UserRole {
  return role.toUpperCase().replace(/-/g, "_") as UserRole;
}
