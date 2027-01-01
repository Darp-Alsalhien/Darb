import {
  useMutation,
  useQuery,
  useQueryClient,
  type QueryClient,
  type UseMutationOptions,
  type UseQueryOptions,
} from "@tanstack/react-query";

import { circlesApi } from "@/features/circles/api/circles-api.ts";
import { circleKeys } from "@/features/circles/hooks/query-keys.ts";
import type { PageParams, PageResponse } from "@/lib/types/api.ts";
import { useAllPages } from "@/lib/hooks/use-all-pages.ts";

import { attendanceApi } from "../api/attendance-api.ts";
import type {
  AttendanceCreateRequest,
  AttendanceResponse,
  AttendanceUpdateRequest,
} from "../types/index.ts";
import { attendanceKeys } from "./attendance-keys.ts";

/**
 * The roster does not send a session start time, but the database requires one. A session starts
 * when its circle does, so a missing start time is taken from the circle.
 */
async function withScheduledStart(
  queryClient: QueryClient,
  body: AttendanceCreateRequest,
): Promise<AttendanceCreateRequest> {
  if (body.scheduledStart) return body;
  const circle = await queryClient.fetchQuery({
    queryKey: circleKeys.detail(body.circleId),
    queryFn: () => circlesApi.getById(body.circleId),
  });
  return circle.startTime ? { ...body, scheduledStart: circle.startTime } : body;
}

export function useAttendanceList(
  params: PageParams = {},
  options?: Omit<
    UseQueryOptions<PageResponse<AttendanceResponse>>,
    "queryKey" | "queryFn"
  >,
) {
  return useQuery({
    queryKey: attendanceKeys.list(params),
    queryFn: () => attendanceApi.list(params),
    ...options,
  });
}

export function useAttendanceByCircle(
  circleId: string | undefined,
  params: PageParams = {},
  options?: Omit<
    UseQueryOptions<PageResponse<AttendanceResponse>>,
    "queryKey" | "queryFn" | "enabled"
  >,
) {
  return useQuery({
    queryKey: attendanceKeys.circle(circleId ?? "", params),
    queryFn: () => attendanceApi.listByCircle(circleId!, params),
    enabled: !!circleId,
    ...options,
  });
}

export function useAttendanceByStudent(
  studentId: string | undefined,
  params: PageParams = {},
  options?: Omit<
    UseQueryOptions<PageResponse<AttendanceResponse>>,
    "queryKey" | "queryFn" | "enabled"
  >,
) {
  return useQuery({
    queryKey: attendanceKeys.student(studentId ?? "", params),
    queryFn: () => attendanceApi.listByStudent(studentId!, params),
    enabled: !!studentId,
    ...options,
  });
}

export function useAttendance(
  id: string | undefined,
  options?: Omit<
    UseQueryOptions<AttendanceResponse>,
    "queryKey" | "queryFn" | "enabled"
  >,
) {
  return useQuery({
    queryKey: attendanceKeys.detail(id ?? ""),
    queryFn: () => attendanceApi.getById(id!),
    enabled: !!id,
    ...options,
  });
}

export function useCreateAttendance(
  options?: UseMutationOptions<
    AttendanceResponse,
    Error,
    AttendanceCreateRequest
  >,
) {
  const queryClient = useQueryClient();

  const userOnSuccess = options?.onSuccess;

  return useMutation({
    ...options,
    mutationFn: async (body) =>
      attendanceApi.create(await withScheduledStart(queryClient, body)),
    onSuccess: (...args) => {
      void queryClient.invalidateQueries({ queryKey: attendanceKeys.all });
      return userOnSuccess?.(...args);
    },
  });
}

export function useUpdateAttendance(
  options?: UseMutationOptions<
    AttendanceResponse,
    Error,
    { id: string; body: AttendanceUpdateRequest }
  >,
) {
  const queryClient = useQueryClient();

  const userOnSuccess = options?.onSuccess;

  return useMutation({
    ...options,
    mutationFn: ({ id, body }) => attendanceApi.update(id, body),
    onSuccess: (...args) => {
      const [, variables] = args;
      queryClient.setQueryData(attendanceKeys.detail(variables.id), args[0]);
      void queryClient.invalidateQueries({ queryKey: attendanceKeys.all });
      return userOnSuccess?.(...args);
    },
  });
}

export function useSubmitExcuse(
  options?: UseMutationOptions<
    AttendanceResponse,
    Error,
    { id: string; body: { absenceReason?: string; excuseDocumentUrl?: string } }
  >,
) {
  const queryClient = useQueryClient();
  const userOnSuccess = options?.onSuccess;

  return useMutation({
    ...options,
    mutationFn: ({ id, body }) => attendanceApi.submitExcuse(id, body),
    onSuccess: (...args) => {
      const [, variables] = args;
      queryClient.setQueryData(attendanceKeys.detail(variables.id), args[0]);
      void queryClient.invalidateQueries({ queryKey: attendanceKeys.all });
      return userOnSuccess?.(...args);
    },
  });
}

/** Every attendance record of one circle, read page after page. */
export function useAllAttendanceByCircle(circleId: string | undefined) {
  return useAllPages(
    [...attendanceKeys.circles(), circleId ?? ""],
    (signal) => attendanceApi.listByCircleAll(circleId!, signal),
    !!circleId,
  );
}
