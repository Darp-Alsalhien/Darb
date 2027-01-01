import { useAuth } from "@/features/auth/hooks/use-auth.ts";
import { normalizeApiRole } from "@/lib/navigation/app-nav.ts";

import { ParentDashboard } from "./dashboard/parent-dashboard.tsx";
import { StaffDashboard } from "./dashboard/staff-dashboard.tsx";
import { StudentDashboard } from "./dashboard/student-dashboard.tsx";

export function DashboardPage() {
  const { user } = useAuth();
  const role = normalizeApiRole(user?.role ?? "");

  if (role === "STUDENT") return <StudentDashboard />;
  if (role === "PARENT") return <ParentDashboard />;
  return <StaffDashboard />;
}
