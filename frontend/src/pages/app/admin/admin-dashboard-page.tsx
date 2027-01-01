import { useMutation, useQueries, useQuery } from "@tanstack/react-query";
import { CopyIcon } from "lucide-react";
import { Link, useParams } from "react-router-dom";
import { useTranslation } from "react-i18next";
import { toast } from "sonner";

import { DataTable } from "@/components/shared/data-table.tsx";
import { PageHeader } from "@/components/shared/page-header.tsx";
import { StatCard } from "@/components/shared/stat-card.tsx";
import { Badge } from "@/components/ui/badge";
import { Button } from "@/components/ui/button";
import { Card, CardContent, CardHeader, CardTitle } from "@/components/ui/card";
import { stuckWorkApi } from "@/features/admin/api/stuck-work-api.ts";
import { useAuth } from "@/features/auth/hooks/use-auth.ts";
import { mosqueAdminsApi } from "@/features/mosque-admins/api/mosque-admins-api.ts";
import { mosquesApi } from "@/features/mosques/api/mosques-api.ts";
import { enrollmentsApi } from "@/features/enrollments/api/enrollments-api.ts";
import { enrollmentKeys } from "@/features/enrollments/hooks/query-keys.ts";
import { useWorkspace } from "@/features/workspace/context/workspace-provider.tsx";
import { circleKeys } from "@/features/circles/hooks/query-keys.ts";
import { circlesApi } from "@/features/circles/api/circles-api.ts";
import { paymentKeys } from "@/features/payments/hooks/query-keys.ts";
import { getAllMosquePayments, getAllPayments } from "@/features/payments/api/payments-api.ts";
import { studentKeys } from "@/features/students/hooks/query-keys.ts";
import { studentsApi } from "@/features/students/api/students-api.ts";
import { normalizeApiRole } from "@/lib/navigation/app-nav.ts";
import { CheckCircle2Icon, CircleDot, CreditCard, GraduationCap, Users } from "lucide-react";
import { ErrorState } from "@/components/shared/error-state.tsx";
import { translateRole } from "@/i18n/index.ts";
import { toMutationError } from "@/lib/errors/map-api-error.ts";
import { formatShortId } from "@/lib/format/ids.ts";

export function AdminDashboardPage() {
  const { t, i18n } = useTranslation(["app", "staff", "auth"]);
  const { user } = useAuth();
  const { locale } = useParams<{ locale: string }>();
  const localePrefix = locale ?? "en";
  const { mosqueId } = useWorkspace();
  const role = user ? normalizeApiRole(user.role) : null;
  const isSuperAdmin = role === "SUPER_ADMIN";

  const stuckWorkQuery = useQuery({
    queryKey: ["admin", "stuck-work"],
    queryFn: () => stuckWorkApi.list(),
    enabled: isSuperAdmin,
  });

  const joinRequestsQuery = useQuery({
    queryKey: ["mosque-admins", "join-requests"],
    queryFn: () => mosqueAdminsApi.listJoinRequests(),
    enabled: !isSuperAdmin,
  });

  const inviteCodesQuery = useQuery({
    queryKey: ["mosques", "invite-codes"],
    queryFn: () => mosquesApi.getInviteCodes(),
    enabled: !isSuperAdmin,
  });

  const approveJoinRequest = useMutation({
    mutationFn: (id: string) => mosqueAdminsApi.approveJoinRequest(id),
    onSuccess: () => {
      toast.success(t("admin.joinRequests.approveSuccess"));
      void joinRequestsQuery.refetch();
    },
    onError: (error) => toast.error(toMutationError(error, t).message),
  });

  const rejectJoinRequest = useMutation({
    mutationFn: (id: string) => mosqueAdminsApi.rejectJoinRequest(id),
    onSuccess: () => {
      toast.success(t("admin.joinRequests.rejectSuccess"));
      void joinRequestsQuery.refetch();
    },
    onError: (error) => toast.error(toMutationError(error, t).message),
  });

  async function copyCode(code: string | undefined) {
    if (!code) return;
    try {
      await navigator.clipboard.writeText(code);
      toast.success(t("admin.inviteCodes.copied"));
    } catch {
      toast.error(t("onboarding.error"));
    }
  }

  const [studentsQuery, circlesQuery, enrollmentsQuery, paymentsQuery] =
    useQueries({
      queries: [
        {
          queryKey: studentKeys.list({ page: 0, size: 1 }),
          queryFn: () => studentsApi.list({ page: 0, size: 1 }),
        },
        {
          queryKey: circleKeys.list({ page: 0, size: 1 }),
          queryFn: () => circlesApi.list({ page: 0, size: 1 }),
        },
        {
          // Every row, same key as useAllEnrollments, so the dashboard reads the whole list.
          queryKey: [...enrollmentKeys.lists(), "all"],
          queryFn: ({ signal }) => enrollmentsApi.listAll({}, signal),
        },
        {
          queryKey: mosqueId
            ? [...paymentKeys.all, "mosque", mosqueId, "all"]
            : [...paymentKeys.all, "list", "all"],
          queryFn: ({ signal }) =>
            mosqueId ? getAllMosquePayments(mosqueId, signal) : getAllPayments(signal),
          enabled: true,
        },
      ],
    });

  const pendingEnrollments =
    enrollmentsQuery.data?.content.filter((e) => e.status === "PENDING") ?? [];
  const overdueCount = paymentsQuery.data?.content.filter((p) => p.status === "OVERDUE").length;
  const statQueries = [studentsQuery, circlesQuery, enrollmentsQuery, paymentsQuery];

  // A list keeps its card while loading, failing or holding rows. Settled and empty
  // lists are named together in one "all done" line instead.
  const listState = (
    query: { isLoading: boolean; isError: boolean },
    count: number | undefined,
  ) => (query.isLoading || query.isError || count === undefined || count > 0 ? "show" : "done");
  const stuckState = listState(stuckWorkQuery, stuckWorkQuery.data?.length);
  const joinState = listState(joinRequestsQuery, joinRequestsQuery.data?.length);
  const enrollmentState = listState(
    enrollmentsQuery,
    enrollmentsQuery.data ? pendingEnrollments.length : undefined,
  );
  const done = [
    isSuperAdmin && stuckState === "done" ? t("admin.sections.fleetStuckWork") : null,
    !isSuperAdmin && joinState === "done" ? t("admin.sections.pendingJoinRequests") : null,
    enrollmentState === "done" ? t("admin.sections.pendingEnrollments") : null,
    overdueCount === 0 ? t("admin.stats.overduePayments") : null,
  ].filter((label): label is string => label !== null);

  return (
    <div className="auth-stagger flex flex-col gap-8">
      <PageHeader
        title={t(isSuperAdmin ? "admin.fleetTitle" : "admin.title")}
        description={t(isSuperAdmin ? "admin.fleetDescription" : "admin.description")}
        actions={
          <div className="flex flex-wrap items-center gap-2">
            <Button size="sm" asChild>
              <Link to={`/${localePrefix}/students`}>
                {t("admin.quickActions.addStudent")}
              </Link>
            </Button>
            <Button size="sm" variant="outline" asChild>
              <Link to={`/${localePrefix}/circles`}>
                {t("admin.quickActions.createCircle")}
              </Link>
            </Button>
            <Button size="sm" variant="outline" asChild>
              <Link to={`/${localePrefix}/payments`}>
                {t("admin.quickActions.recordPayment")}
              </Link>
            </Button>
          </div>
        }
      />

      {statQueries.some((query) => query.isError) ? (
        <ErrorState onRetry={() => statQueries.forEach((query) => void query.refetch())} />
      ) : null}

      {!isSuperAdmin && joinState === "show" ? (
      <Card>
        <CardHeader>
          <CardTitle>{t("admin.sections.pendingJoinRequests")}</CardTitle>
        </CardHeader>
        <CardContent>
          <DataTable
            isLoading={joinRequestsQuery.isLoading}
            isError={joinRequestsQuery.isError}
            onRetry={() => void joinRequestsQuery.refetch()}
            data={
              joinRequestsQuery.data
                ? {
                    content: joinRequestsQuery.data,
                    pageNumber: 0,
                    pageSize: joinRequestsQuery.data.length,
                    totalElements: joinRequestsQuery.data.length,
                    totalPages: 1,
                    last: true,
                  }
                : undefined
            }
            emptyMessage={t("admin.joinRequests.empty")}
            columns={[
              {
                id: "name",
                header: t("profile.fullName"),
                cell: (row) => row.userFullName,
              },
              {
                id: "role",
                header: t("auth:register.role"),
                cell: (row) => <Badge variant="secondary">{translateRole(row.requestedRole)}</Badge>,
              },
              {
                id: "actions",
                header: t("teachers.actions"),
                cell: (row) => (
                  <div className="flex flex-wrap gap-2">
                    <Button
                      size="sm"
                      disabled={approveJoinRequest.isPending}
                      onClick={() => approveJoinRequest.mutate(row.id)}
                    >
                      {t("actions.approve")}
                    </Button>
                    <Button
                      size="sm"
                      variant="outline"
                      disabled={rejectJoinRequest.isPending}
                      onClick={() => rejectJoinRequest.mutate(row.id)}
                    >
                      {t("actions.reject")}
                    </Button>
                  </div>
                ),
              },
            ]}
          />
        </CardContent>
      </Card>
      ) : null}

      {isSuperAdmin && stuckState === "show" ? (
        <Card>
          <CardHeader>
            <CardTitle>{t("admin.sections.fleetStuckWork")}</CardTitle>
          </CardHeader>
          <CardContent>
            <DataTable
              isLoading={stuckWorkQuery.isLoading}
              isError={stuckWorkQuery.isError}
              onRetry={() => void stuckWorkQuery.refetch()}
              data={
                stuckWorkQuery.data
                  ? {
                      content: stuckWorkQuery.data,
                      pageNumber: 0,
                      pageSize: stuckWorkQuery.data.length,
                      totalElements: stuckWorkQuery.data.length,
                      totalPages: 1,
                      last: true,
                    }
                  : undefined
              }
              emptyMessage={t("admin.stuckWork.empty")}
              columns={[
                {
                  id: "kind",
                  header: t("admin.stuckWork.kind"),
                  cell: (row) => (
                    <Badge variant="secondary">{t(`staff:enums.stuckWork.${row.kind}`)}</Badge>
                  ),
                },
                {
                  id: "mosque",
                  header: t("mosques.name"),
                  cell: (row) => row.mosqueName,
                },
                {
                  id: "summary",
                  header: t("admin.stuckWork.summary"),
                  cell: (row) => row.summary,
                },
                {
                  id: "density",
                  header: t("admin.stuckWork.density"),
                  cell: (row) => row.densityScore,
                },
                {
                  id: "actions",
                  header: t("teachers.actions"),
                  cell: (row) => (
                    <Button size="sm" variant="outline" asChild>
                      <Link to={`/${localePrefix}/mosques/${row.mosqueId}`}>
                        {t("admin.stuckWork.openMosqueDesk")}
                      </Link>
                    </Button>
                  ),
                },
              ]}
            />
          </CardContent>
        </Card>
      ) : null}

      {enrollmentState === "show" ? (
      <Card>
        <CardHeader>
          <CardTitle>{t("admin.sections.pendingEnrollments")}</CardTitle>
        </CardHeader>
        <CardContent className="flex flex-col items-start gap-3">
          <Button size="sm" variant="outline" asChild>
            <Link to={`/${localePrefix}/enrollments`}>{t("admin.reviewEnrollments")}</Link>
          </Button>
          <DataTable
            isLoading={enrollmentsQuery.isLoading}
            isError={enrollmentsQuery.isError}
            onRetry={() => void enrollmentsQuery.refetch()}
            data={
              enrollmentsQuery.data
                ? {
                    ...enrollmentsQuery.data,
                    content: pendingEnrollments,
                  }
                : undefined
            }
            emptyMessage={t("table.empty")}
            columns={[
              {
                id: "student",
                header: t("students.title"),
                cell: (row) => row.studentName ?? formatShortId(row.studentId),
              },
              {
                id: "circle",
                header: t("circles.title"),
                cell: (row) => row.circleName ?? formatShortId(row.circleId),
              },
              {
                id: "status",
                header: t("enrollments.status"),
                cell: (row) => <Badge variant="secondary">{t(`enums.enrollmentStatus.${row.status}`)}</Badge>,
              },
            ]}
          />
        </CardContent>
      </Card>
      ) : null}

      {overdueCount ? (
        <Card>
          <CardContent className="flex flex-wrap items-center justify-between gap-3">
            <p className="font-medium">{t("admin.overdueWaiting", { total: overdueCount })}</p>
            <Button size="sm" variant="outline" asChild>
              <Link to={`/${localePrefix}/payments`}>{t("admin.reviewPayments")}</Link>
            </Button>
          </CardContent>
        </Card>
      ) : null}

      {done.length ? (
        <div role="status" className="flex items-start gap-3 rounded-xl border border-border bg-card/60 p-4">
          <CheckCircle2Icon aria-hidden="true" className="mt-0.5 size-5 shrink-0 text-primary" />
          <div className="flex min-w-0 flex-col items-start gap-1">
            <p className="font-medium">
              {t("admin.allDone.title", {
                list: new Intl.ListFormat(i18n.language, { type: "conjunction" }).format(done),
              })}
            </p>
            <p className="text-sm text-muted-foreground">
              {t(isSuperAdmin ? "admin.allDone.nextFleet" : "admin.allDone.nextMosque")}
            </p>
            {isSuperAdmin ? (
              <Button size="sm" variant="outline" className="mt-1" asChild>
                <Link to={`/${localePrefix}/mosques`}>{t("admin.stuckWork.openMosqueDesk")}</Link>
              </Button>
            ) : null}
          </div>
        </div>
      ) : null}

      <div className="grid grid-cols-2 gap-3 sm:gap-4 xl:grid-cols-4">
        <StatCard
          title={t("admin.stats.students")}
          value={studentsQuery.data?.totalElements ?? "—"}
          icon={Users}
        />
        <StatCard
          title={t("admin.stats.circles")}
          value={circlesQuery.data?.totalElements ?? "—"}
          icon={CircleDot}
        />
        <StatCard
          title={t("admin.stats.pendingEnrollments")}
          value={enrollmentsQuery.data ? pendingEnrollments.length : "—"}
          icon={GraduationCap}
        />
        <StatCard
          title={t("admin.stats.overduePayments")}
          value={overdueCount ?? "—"}
          icon={CreditCard}
          accent="gold"
        />
      </div>

      {!isSuperAdmin ? (
        <Card>
          <CardHeader>
            <CardTitle>{t("admin.sections.inviteCodes")}</CardTitle>
          </CardHeader>
          <CardContent className="flex flex-col gap-4">
            {inviteCodesQuery.isLoading ? (
              <p className="text-sm text-muted-foreground">{t("common:loading")}</p>
            ) : (
              ["adminInviteCode", "teacherInviteCode", "studentInviteCode"].map((key) => {
                const labelKey =
                  key === "adminInviteCode"
                    ? "admin"
                    : key === "teacherInviteCode"
                      ? "teacher"
                      : "student";
                const code = inviteCodesQuery.data?.[key as keyof typeof inviteCodesQuery.data];
                return (
                  <div
                    key={key}
                    className="flex flex-col gap-2 rounded-lg border border-border/70 p-4 sm:flex-row sm:items-center sm:justify-between"
                  >
                    <div className="flex flex-col gap-1">
                      <p className="text-sm font-medium">
                        {t(`admin.inviteCodes.${labelKey}`)}
                      </p>
                      <p className="font-mono text-sm break-all" dir="ltr">{code ?? "—"}</p>
                    </div>
                    <Button
                      size="sm"
                      variant="outline"
                      disabled={!code}
                      onClick={() => void copyCode(code as string | undefined)}
                    >
                      <CopyIcon data-icon="inline-start" />
                      {t("admin.inviteCodes.copy")}
                    </Button>
                  </div>
                );
              })
            )}
          </CardContent>
        </Card>
      ) : null}
    </div>
  );
}

