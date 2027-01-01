import {
  ArrowLeftIcon,
  CheckCheckIcon,
  CheckCircle2Icon,
  CircleAlertIcon,
  CircleDashedIcon,
  Undo2Icon,
} from "lucide-react";
import { useEffect, useState } from "react";
import { useTranslation } from "react-i18next";
import { Link, Navigate, useParams } from "react-router-dom";
import { toast } from "sonner";

import { AuditReasonField } from "@/components/shared/audit-reason-field.tsx";
import { useAuditReason } from "@/lib/hooks/use-audit-reason.ts";
import { setUnsavedCount } from "@/lib/unsaved-changes.ts";
import { EntityFormDialog } from "@/components/shared/entity-form-dialog.tsx";
import { EmptyState } from "@/components/shared/empty-state.tsx";
import { ErrorState } from "@/components/shared/error-state.tsx";
import { PageHeader } from "@/components/shared/page-header.tsx";
import { Button } from "@/components/ui/button.tsx";
import { Field, FieldLabel } from "@/components/ui/field.tsx";
import { Input } from "@/components/ui/input.tsx";
import { Skeleton } from "@/components/ui/skeleton.tsx";
import { Spinner } from "@/components/ui/spinner.tsx";
import {
  useAllAttendanceByCircle,
  useCreateAttendance,
  useUpdateAttendance,
} from "@/features/attendance/hooks/use-attendance.ts";
import type { AttendanceResponse } from "@/features/attendance/types/index.ts";
import { useAuth } from "@/features/auth/hooks/use-auth.ts";
import { useCircle } from "@/features/circles/hooks/use-circles.ts";
import {
  useAllEnrollments,
} from "@/features/enrollments/hooks/use-enrollments.ts";
import { DEFAULT_LOCALE } from "@/i18n/index.ts";
import { toMutationError } from "@/lib/errors/map-api-error.ts";
import { todayLocalIso } from "@/lib/format/dates.ts";
import { formatShortId } from "@/lib/format/ids.ts";
import { canMarkAttendance } from "@/lib/navigation/role-permissions.ts";
import type { AttendanceStatus } from "@/lib/types/api.ts";
import { cn } from "@/lib/utils.ts";

const STATUSES: AttendanceStatus[] = ["PRESENT", "LATE", "ABSENT", "EXCUSED", "HOLIDAY"];

const SELECTED: Record<AttendanceStatus, string> = {
  PRESENT: "border-primary bg-primary text-primary-foreground hover:bg-primary hover:text-primary-foreground",
  LATE: "border-foreground bg-accent/30 text-foreground hover:bg-accent/30",
  ABSENT: "border-destructive bg-destructive text-destructive-foreground hover:bg-destructive hover:text-destructive-foreground",
  EXCUSED: "border-primary bg-secondary text-secondary-foreground",
  HOLIDAY: "border-primary bg-secondary text-secondary-foreground",
};

type Drafts = Record<string, AttendanceStatus>;
type RowState = "saving" | "failed";

function without<T>(record: Record<string, T>, key: string): Record<string, T> {
  const next = { ...record };
  delete next[key];
  return next;
}

/** Family excuses are free text for the reason and a link they supply; only web links are opened. */
const isWebLink = (url: string | undefined) => /^https?:\/\//i.test(url ?? "");

export function CircleAttendancePage() {
  const { t } = useTranslation(["app", "staff"]);
  const { user } = useAuth();
  const { locale, circleId } = useParams<{ locale: string; circleId: string }>();
  const localePrefix = locale ?? DEFAULT_LOCALE;

  const [sessionDate, setSessionDate] = useState(() => todayLocalIso());
  const [drafts, setDrafts] = useState<Drafts>({});
  const [beforeAll, setBeforeAll] = useState<Drafts | null>(null);
  const [rowState, setRowState] = useState<Record<string, RowState>>({});
  const [isSaving, setIsSaving] = useState(false);
  const audit = useAuditReason();
  const [asking, setAsking] = useState<{ run: (auditReason?: string) => Promise<void> } | null>(null);

  const circleQuery = useCircle(circleId ?? "", { enabled: Boolean(circleId) });
  const enrollmentsQuery = useAllEnrollments();
  const attendanceQuery = useAllAttendanceByCircle(circleId);
  const createAttendance = useCreateAttendance();
  const updateAttendance = useUpdateAttendance();

  const records = new Map(
    (attendanceQuery.data?.content ?? [])
      .filter((record) => record.sessionDate === sessionDate)
      .map((record) => [record.enrollmentId, record]),
  );
  const roster = (enrollmentsQuery.data?.content ?? [])
    .filter((e) => e.circleId === circleId && e.status === "ACTIVE")
    .map((enrollment) => {
      const record = records.get(enrollment.id);
      const status = drafts[enrollment.id] ?? record?.status;
      return {
        enrollmentId: enrollment.id,
        name: enrollment.studentName ?? formatShortId(enrollment.studentId),
        record,
        status,
        changed: status !== undefined && status !== record?.status,
      };
    });
  const unsaved = roster.filter((row) => row.changed);
  const marked = roster.filter((row) => row.status !== undefined).length;

  // Unsaved marks would be lost on a reload after a new release: tell the reload guard they exist.
  useEffect(() => {
    setUnsavedCount("attendance-roster", unsaved.length);
    return () => setUnsavedCount("attendance-roster", 0);
  }, [unsaved.length]);

  const isError = circleQuery.isError || enrollmentsQuery.isError || attendanceQuery.isError;
  const isLoading = !circleQuery.data || !enrollmentsQuery.data || !attendanceQuery.data;

  function clearRowState(enrollmentId: string) {
    setRowState((prev) => without(prev, enrollmentId));
  }

  function mark(enrollmentId: string, status: AttendanceStatus) {
    setDrafts((prev) => ({ ...prev, [enrollmentId]: status }));
    clearRowState(enrollmentId);
  }

  function markAllPresent() {
    setBeforeAll(drafts);
    setRowState({});
    setDrafts({
      ...drafts,
      // A family's excuse stays until the teacher decides on that row.
      ...Object.fromEntries(
        roster
          .filter((row) => !row.record?.excuseSelfSubmitted)
          .map((row) => [row.enrollmentId, "PRESENT" as const]),
      ),
    });
  }

  function undo() {
    if (!beforeAll) return;
    setDrafts(beforeAll);
    setBeforeAll(null);
  }

  /** Saves one row and shows the outcome on it. */
  async function saveRow(enrollmentId: string, status: AttendanceStatus, record?: AttendanceResponse, auditReason?: string) {
    if (!circleId) return false;
    setRowState((prev) => ({ ...prev, [enrollmentId]: "saving" }));
    try {
      if (record) {
        await updateAttendance.mutateAsync({ id: record.id, body: { status, auditReason } });
      } else {
        await createAttendance.mutateAsync({ enrollmentId, circleId, sessionDate, status });
      }
      clearRowState(enrollmentId);
      return true;
    } catch (error) {
      setRowState((prev) => ({ ...prev, [enrollmentId]: "failed" }));
      toast.error(toMutationError(error, t).message, { id: "attendance-error" });
      return false;
    }
  }

  /** Changing saved records is logged, so a super admin is asked why, once, before saving. */
  function withReason(changesRecords: boolean, run: (auditReason?: string) => Promise<void>) {
    if (!audit.required || !changesRecords) {
      void run();
      return;
    }
    audit.reset();
    setAsking({ run });
  }

  async function handleSave(auditReason?: string) {
    setIsSaving(true);
    setBeforeAll(null);
    let failed = 0;
    for (const row of unsaved) {
      if (!(await saveRow(row.enrollmentId, row.status!, row.record, auditReason))) failed++;
    }
    // Read the records back before showing rows as saved.
    await attendanceQuery.refetch();
    setIsSaving(false);
    if (failed) toast.error(t("staff:roster.failedToast", { total: failed }));
    else toast.success(t("staff:roster.savedToast", { total: unsaved.length }));
  }

  async function confirmExcuse(enrollmentId: string, record: AttendanceResponse, auditReason?: string) {
    if (await saveRow(enrollmentId, "EXCUSED", record, auditReason)) {
      setDrafts((prev) => without(prev, enrollmentId));
      toast.success(t("staff:roster.excuseConfirmed"));
    }
  }

  if (!canMarkAttendance(user?.role)) {
    return <Navigate to={`/${localePrefix}/forbidden`} replace />;
  }

  return (
    <div className="flex flex-col gap-4">
      <Button variant="ghost" size="sm" className="min-h-11 w-fit" asChild>
        <Link to={`/${localePrefix}/attendance`}>
          <ArrowLeftIcon data-icon="inline-start" className="rtl:-scale-x-100" />
          {t("attendance.back")}
        </Link>
      </Button>

      <PageHeader
        title={circleQuery.data?.name ?? t("attendance.rosterTitle")}
        description={t("attendance.rosterDescription")}
      />

      <div className="flex flex-wrap items-end gap-3">
        <Field className="w-full max-w-48">
          <FieldLabel htmlFor="session-date">{t("attendance.sessionDate")}</FieldLabel>
          <Input
            id="session-date"
            type="date"
            className="min-h-11"
            disabled={isSaving}
            value={sessionDate}
            onChange={(event) => {
              setSessionDate(event.target.value);
              setDrafts({});
              setBeforeAll(null);
              setRowState({});
            }}
          />
        </Field>
        <Button variant="outline" className="min-h-11" disabled={isSaving || roster.length === 0} onClick={markAllPresent}>
          <CheckCheckIcon data-icon="inline-start" />
          {t("staff:roster.allPresent")}
        </Button>
        {beforeAll ? (
          <Button variant="ghost" className="min-h-11" onClick={undo}>
            <Undo2Icon data-icon="inline-start" className="rtl:-scale-x-100" />
            {t("staff:roster.undo")}
          </Button>
        ) : null}
      </div>

      {isError ? (
        <ErrorState
          onRetry={() => {
            void circleQuery.refetch();
            void enrollmentsQuery.refetch();
            void attendanceQuery.refetch();
          }}
        />
      ) : isLoading ? (
        <div className="flex flex-col gap-2">
          {Array.from({ length: 4 }).map((_, index) => (
            <Skeleton key={index} className="h-32 w-full" />
          ))}
        </div>
      ) : roster.length === 0 ? (
        <EmptyState description={t("attendance.noEnrollments")} />
      ) : (
        <>
          <ul className="flex flex-col gap-3">
            {roster.map((row) => {
              const state: "saving" | "failed" | "unsaved" | "saved" | "notMarked" =
                (rowState[row.enrollmentId] as RowState | undefined) ??
                (row.changed ? "unsaved" : row.record ? "saved" : "notMarked");
              return (
                <li key={row.enrollmentId} className="flex min-w-0 flex-col gap-3 rounded-xl border border-border bg-card p-4">
                  <div className="flex flex-wrap items-center justify-between gap-2">
                    <h2 className="text-lg wrap-break-word">{row.name}</h2>
                    <p
                      role="status"
                      className={cn(
                        "flex items-center gap-1.5 text-sm",
                        state === "saved" ? "text-primary" : state === "failed" ? "font-medium text-destructive" : "text-muted-foreground",
                      )}
                    >
                      {state === "saving" ? (
                        <Spinner />
                      ) : state === "saved" ? (
                        <CheckCircle2Icon aria-hidden="true" className="size-4" />
                      ) : state === "failed" ? (
                        <CircleAlertIcon aria-hidden="true" className="size-4" />
                      ) : (
                        <CircleDashedIcon aria-hidden="true" className="size-4" />
                      )}
                      {t(`staff:roster.${state}`)}
                    </p>
                  </div>

                  <div
                    role="group"
                    aria-label={t("staff:roster.statusFor", { name: row.name })}
                    className="grid grid-cols-3 gap-2 sm:grid-cols-5"
                  >
                    {STATUSES.map((status) => (
                      <Button
                        key={status}
                        variant="outline"
                        aria-pressed={row.status === status}
                        disabled={isSaving}
                        className={cn("h-auto min-h-12 px-2 whitespace-normal", row.status === status && SELECTED[status])}
                        onClick={() => mark(row.enrollmentId, status)}
                      >
                        {t(`attendance.statuses.${status}`)}
                      </Button>
                    ))}
                  </div>

                  {row.record?.excuseSelfSubmitted ? (
                    <div className="flex flex-col gap-2 rounded-lg border border-accent bg-accent/10 p-3 sm:flex-row sm:items-center sm:justify-between">
                      <div className="text-sm">
                        <p className="font-medium">{t("staff:roster.excuse")}</p>
                        {row.record.absenceReason ? (
                          <p className="text-muted-foreground">
                            {t(`attendance.absenceReasons.${row.record.absenceReason}`)}
                          </p>
                        ) : null}
                        {isWebLink(row.record.excuseDocumentUrl) ? (
                          <a className="text-primary underline" href={row.record.excuseDocumentUrl} target="_blank" rel="noreferrer">
                            {t("staff:roster.document")}
                          </a>
                        ) : null}
                      </div>
                      <Button
                        className="min-h-11"
                        disabled={isSaving || rowState[row.enrollmentId] === "saving"}
                        onClick={() =>
                          withReason(true, (reason) => confirmExcuse(row.enrollmentId, row.record!, reason))
                        }
                      >
                        {t("staff:roster.confirmExcuse")}
                      </Button>
                    </div>
                  ) : null}
                </li>
              );
            })}
          </ul>

          <div className="sticky bottom-20 z-10 flex flex-wrap items-center justify-between gap-3 rounded-xl border border-border bg-card p-3 shadow-lg md:bottom-4">
            <p className="text-sm text-muted-foreground">
              {t("staff:roster.summary", { marked, total: roster.length, unsaved: unsaved.length })}
            </p>
            <Button className="min-h-11 grow sm:grow-0" disabled={isSaving || unsaved.length === 0} onClick={() => withReason(unsaved.some((row) => row.record), handleSave)}>
              {isSaving ? <Spinner data-icon="inline-start" /> : null}
              {t("staff:roster.save")}
            </Button>
          </div>
        </>
      )}

      <EntityFormDialog
        open={asking !== null}
        onOpenChange={(open) => !open && setAsking(null)}
        title={t("staff:audit.title")}
        submitLabel={t("staff:roster.save")}
        onSubmit={() => {
          const { ok, reason } = audit.check();
          if (!ok || !asking) return;
          setAsking(null);
          void asking.run(reason);
        }}
      >
        <AuditReasonField audit={audit} />
      </EntityFormDialog>
    </div>
  );
}
