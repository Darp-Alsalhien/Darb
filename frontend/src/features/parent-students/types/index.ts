import type { Uuid } from "@/lib/types/api.ts";

export interface ParentStudentResponse {
  id: Uuid;
  parentUserId: Uuid;
  parentName: string;
  studentId: Uuid;
  studentName: string;
  relationship: string | null;
  isPrimary: boolean;
  receivesNotifications: boolean;
}

export interface ParentStudentCreateRequest {
  /** Required from a super admin, ignored otherwise. */
  auditReason?: string;
  parentUserId: Uuid;
  studentId: Uuid;
  relationship?: string;
  isPrimary?: boolean;
  receivesNotifications?: boolean;
}

export interface ParentStudentUpdateRequest {
  /** Required from a super admin, ignored otherwise. */
  auditReason?: string;
  relationship?: string;
  isPrimary?: boolean;
  receivesNotifications?: boolean;
}
