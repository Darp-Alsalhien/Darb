import { apiFetch } from "@/lib/api-client.ts";
import {
  fetchAllPages,
  fetchData,
  fetchPage,
  mutateData,
} from "@/lib/api/pagination.ts";
import i18n from "@/i18n/index.ts";
import type {
  ApiResponse,
  PageParams,
  PageResponse,
} from "@/lib/types/api.ts";

import type { UserResponse, UserUpdateRequest } from "../types/index.ts";

const BASE_PATH = "/api/v1/users";

export interface UserSearchParams extends PageParams {
  q: string;
}

export const usersApi = {
  list: (params: PageParams = {}) =>
    fetchPage<UserResponse>(BASE_PATH, params),

  search: async (params: UserSearchParams) => {
    const search = new URLSearchParams();
    search.set("q", params.q);
    if (params.page !== undefined) search.set("page", String(params.page));
    if (params.size !== undefined) search.set("size", String(params.size));
    if (params.sort) search.set("sort", params.sort);
    const url = `${BASE_PATH}/search?${search.toString()}`;
    const response = await apiFetch<ApiResponse<PageResponse<UserResponse>>>(url, { auth: true });
    if (!response.data) throw new Error(i18n.t("errors.server", { ns: "common" }));
    return response.data;
  },

  listAll: (params: PageParams = {}, signal?: AbortSignal) =>
    fetchAllPages<UserResponse>(`${BASE_PATH}`, params, { signal }),

  getById: (id: string) => fetchData<UserResponse>(`${BASE_PATH}/${id}`),

  getMe: () => fetchData<UserResponse>(`${BASE_PATH}/me`),

  updateMe: (body: UserUpdateRequest) =>
    mutateData<UserResponse>(`${BASE_PATH}/me`, {
      method: "PUT",
      body: JSON.stringify(body),
    }),

  update: (id: string, body: UserUpdateRequest) =>
    mutateData<UserResponse>(`${BASE_PATH}/${id}`, {
      method: "PUT",
      body: JSON.stringify(body),
    }),

  delete: async (id: string): Promise<void> => {
    await apiFetch<ApiResponse<void>>(`${BASE_PATH}/${id}`, {
      method: "DELETE",
      auth: true,
    });
  },
};
