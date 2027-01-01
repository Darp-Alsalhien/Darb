import type {
  AbsenceReason,
  AttendanceStatus,
  Instant,
  LocalDate,
  LocalTime,
  Uuid,
} from "@/lib/types/api.ts";

export interface AttendanceResponse {
  id: Uuid;
  enrollmentId: Uuid;
  studentName: string;
  circleId: Uuid;
  circleName: string;
  sessionDate: LocalDate;
  status: AttendanceStatus;
  scheduledStart?: LocalTime;
  actualCheckIn?: LocalTime;
  minutesLate?: number;
  parentNotified?: boolean;
  absenceReason?: AbsenceReason;
  excuseDocumentUrl?: string;
  recordedBy?: Uuid;
  createdAt?: Instant;
  /** Excused by the student or parent and not yet confirmed by staff. */
  excuseSelfSubmitted?: boolean;
}

export interface AttendanceCreateRequest {
  enrollmentId: Uuid;
  circleId: Uuid;
  sessionDate: LocalDate;
  status: AttendanceStatus;
  scheduledStart?: LocalTime;
  actualCheckIn?: LocalTime;
  minutesLate?: number;
  parentNotified?: boolean;
  absenceReason?: AbsenceReason;
  excuseDocumentUrl?: string;
  recordedBy?: Uuid;
}

export interface AttendanceUpdateRequest {
  /** Required from a super admin, ignored otherwise. */
  auditReason?: string;
  status?: AttendanceStatus;
  actualCheckIn?: LocalTime;
  minutesLate?: number;
  parentNotified?: boolean;
  absenceReason?: AbsenceReason;
  excuseDocumentUrl?: string;
}
