import { useMutation, useQuery, useQueryClient } from "@tanstack/react-query";

import type { PageParams } from "@/lib/types/api.ts";
import { useAllPages } from "@/lib/hooks/use-all-pages.ts";
import { enrollmentsApi } from "../api/enrollments-api.ts";
import type {
  EnrollmentCreateRequest,
  EnrollmentUpdateRequest,
} from "../types/index.ts";
import { enrollmentKeys } from "./query-keys.ts";

export function useEnrollments(params: PageParams = {}) {
  return useQuery({
    queryKey: enrollmentKeys.list(params),
    queryFn: () => enrollmentsApi.list(params),
  });
}

export function useStudentEnrollments(
  studentId: string | undefined,
  params: PageParams = {},
  options?: { enabled?: boolean },
) {
  return useQuery({
    queryKey: enrollmentKeys.student(studentId ?? "", params),
    queryFn: () => enrollmentsApi.listByStudent(studentId!, params),
    enabled: !!studentId && (options?.enabled ?? true),
  });
}

export function useEnrollment(id: string, options?: { enabled?: boolean }) {
  return useQuery({
    queryKey: enrollmentKeys.detail(id),
    queryFn: () => enrollmentsApi.getById(id),
    enabled: options?.enabled ?? Boolean(id),
  });
}

export function useCreateEnrollment() {
  const queryClient = useQueryClient();

  return useMutation({
    mutationFn: (body: EnrollmentCreateRequest) =>
      enrollmentsApi.create(body),
    onSuccess: () => {
      void queryClient.invalidateQueries({
        queryKey: enrollmentKeys.lists(),
      });
    },
  });
}

export function useUpdateEnrollment() {
  const queryClient = useQueryClient();

  return useMutation({
    mutationFn: ({
      id,
      body,
    }: {
      id: string;
      body: EnrollmentUpdateRequest;
    }) => enrollmentsApi.update(id, body),
    onSuccess: (_data, { id }) => {
      void queryClient.invalidateQueries({
        queryKey: enrollmentKeys.lists(),
      });
      void queryClient.invalidateQueries({
        queryKey: enrollmentKeys.detail(id),
      });
    },
  });
}

/** Every enrollment, read page after page. The server has no filter by circle. */
export function useAllEnrollments(enabled = true) {
  return useAllPages(enrollmentKeys.lists(), (signal) => enrollmentsApi.listAll({}, signal), enabled);
}

/** Every enrollment of one student, read page after page. */
export function useAllStudentEnrollments(studentId: string | undefined, enabled = true) {
  return useAllPages(
    [...enrollmentKeys.students(), studentId ?? ""],
    (signal) => enrollmentsApi.listByStudentAll(studentId!, {}, signal),
    !!studentId && enabled,
  );
}
