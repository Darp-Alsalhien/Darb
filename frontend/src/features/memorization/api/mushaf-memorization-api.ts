import { fetchData, mutateData } from "@/lib/api/pagination.ts";
import type { ApiResponse } from "@/lib/types/api.ts";
import { apiFetch } from "@/lib/api-client.ts";
import type { JuzMetadataResponse } from "@/features/mushaf/types/index.ts";
import {
  getHalvesForJuz,
  getLocalMushafMetadata,
  getPageMetadata,
} from "@/features/mushaf/lib/mushaf-map.ts";

import type {
  CoverageGrain,
  CoverageResponse,
  LessonAssignmentResponse,
  LessonAssignmentUpsertRequest,
  MemorizationAttemptCreateRequest,
  MemorizationAttemptResponse,
} from "../types/index.ts";
import {
  normalizeCoverageResponse,
  type RawCoverageResponse,
} from "./normalize-coverage-response.ts";

const BASE = "/api/v1/memorization";

async function fetchNullable<T>(path: string): Promise<T | null> {
  const response = await apiFetch<ApiResponse<T>>(path, { auth: true });
  return response.data ?? null;
}

function buildQuery(params: Record<string, string | number | undefined>): string {
  const search = new URLSearchParams();
  for (const [key, value] of Object.entries(params)) {
    if (value !== undefined && value !== "") {
      search.set(key, String(value));
    }
  }
  const query = search.toString();
  return query ? `?${query}` : "";
}

export const mushafMemorizationApi = {
  fetchMushafMetadata() {
    return Promise.resolve(getLocalMushafMetadata());
  },

  fetchJuzMetadata(juz: number): Promise<JuzMetadataResponse> {
    const halves = getHalvesForJuz(juz);
    const pageFrom = halves[0]?.page ?? 1;
    const pageTo = halves[halves.length - 1]?.page ?? pageFrom;
    return Promise.resolve({ juz, pageFrom, pageTo, halves });
  },

  fetchPageMetadata(page: number) {
    return Promise.resolve(getPageMetadata(page));
  },

  async fetchCoverage(
    studentId: string,
    circleId: string,
    grain: CoverageGrain,
  ): Promise<CoverageResponse> {
    try {
      const raw = await fetchData<RawCoverageResponse>(
        `${BASE}/students/${studentId}/coverage${buildQuery({ circleId, grain })}`,
      );
      return normalizeCoverageResponse(raw, grain);
    } catch {
      return {
        grain,
        circleId,
        entries: [],
      };
    }
  },

  fetchAttempts(
    studentId: string,
    params: { circleId?: string; juz?: number; page?: number } = {},
  ) {
    return fetchData<MemorizationAttemptResponse[]>(
      `${BASE}/students/${studentId}/attempts${buildQuery(params)}`,
    );
  },

  fetchAttempt(
    studentId: string,
    page: number,
    half: string,
    circleId: string,
  ) {
    return fetchNullable<MemorizationAttemptResponse>(
      `${BASE}/students/${studentId}/attempts/${page}/${half}${buildQuery({ circleId })}`,
    );
  },

  createAttempt(studentId: string, body: MemorizationAttemptCreateRequest) {
    return mutateData<MemorizationAttemptResponse>(
      `${BASE}/students/${studentId}/attempts`,
      {
        method: "POST",
        body: JSON.stringify(body),
      },
    );
  },

  fetchLesson(studentId: string, circleId: string) {
    return fetchNullable<LessonAssignmentResponse>(
      `${BASE}/students/${studentId}/lesson${buildQuery({ circleId })}`,
    );
  },

  upsertLesson(studentId: string, body: LessonAssignmentUpsertRequest) {
    return mutateData<LessonAssignmentResponse>(
      `${BASE}/students/${studentId}/lesson`,
      {
        method: "PUT",
        body: JSON.stringify(body),
      },
    );
  },
};
