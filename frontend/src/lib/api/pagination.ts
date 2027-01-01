import type { ApiResponse, PageParams, PageResponse } from "../types/api.ts";
import { apiFetch } from "../api-client.ts";
import i18n from "../../i18n/index.ts";

export function buildPageUrl(path: string, params: PageParams = {}): string {
  const search = new URLSearchParams();
  if (params.page !== undefined) {
    search.set("page", String(params.page));
  }
  if (params.size !== undefined) {
    search.set("size", String(params.size));
  }
  if (params.sort) {
    search.set("sort", params.sort);
  }
  if (params.q) {
    search.set("q", params.q);
  }
  if (params.country) {
    search.set("country", params.country);
  }
  if (params.city) {
    search.set("city", params.city);
  }
  const query = search.toString();
  return query ? `${path}?${query}` : path;
}

export async function fetchPage<T>(
  path: string,
  params: PageParams = {},
): Promise<PageResponse<T>> {
  const response = await apiFetch<ApiResponse<PageResponse<T>>>(
    buildPageUrl(path, params),
    { auth: true },
  );
  if (!response.data) {
    throw new Error(i18n.t("errors.server", { ns: "common" }));
  }
  return response.data;
}

/** Page size used when every row is needed. */
export const ALL_PAGES_SIZE = 500;
/** Stops a runaway loop if the server keeps answering with more pages. */
const MAX_PAGES = 1000;

function buildAllPagesUrl(path: string, params: PageParams, page: number): string {
  const base = buildPageUrl(path, {
    page,
    size: ALL_PAGES_SIZE,
    q: params.q,
    country: params.country,
    city: params.city,
  });
  // Several sort keys are sent as separate parameters. "id" is the last key, so rows
  // with equal sort values keep the same order on every page and none is skipped or repeated.
  const sorts = [params.sort, "id,asc"]
    .filter((value): value is string => Boolean(value))
    .map((value) => `sort=${encodeURIComponent(value)}`);
  return `${base}${base.includes("?") ? "&" : "?"}${sorts.join("&")}`;
}

/**
 * Reads every page of a list and returns them as one page. Throws when a page fails or
 * when fewer rows arrive than the server reports; it never returns a partial list.
 */
export async function fetchAllPages<T extends { id: string }>(
  path: string,
  params: PageParams = {},
  init: { signal?: AbortSignal } = {},
): Promise<PageResponse<T>> {
  const rows = new Map<string, T>();
  for (let page = 0; page < MAX_PAGES; page += 1) {
    const response = await apiFetch<ApiResponse<PageResponse<T>>>(
      buildAllPagesUrl(path, params, page),
      { auth: true, signal: init.signal },
    );
    if (!response.data) {
      throw new Error(i18n.t("errors.server", { ns: "common" }));
    }
    const data = response.data;
    for (const row of data.content) {
      if (!rows.has(row.id)) rows.set(row.id, row);
    }
    if (data.last || data.content.length === 0 || page + 1 >= data.totalPages) {
      if (rows.size < data.totalElements) {
        throw new Error(i18n.t("errors.server", { ns: "common" }));
      }
      const content = [...rows.values()];
      return {
        content,
        pageNumber: 0,
        pageSize: content.length,
        totalElements: content.length,
        totalPages: 1,
        last: true,
      };
    }
  }
  throw new Error(i18n.t("errors.server", { ns: "common" }));
}

export async function fetchData<T>(path: string): Promise<T> {
  const response = await apiFetch<ApiResponse<T>>(path, { auth: true });
  if (!response.data) {
    throw new Error(i18n.t("errors.server", { ns: "common" }));
  }
  return response.data;
}

export async function mutateData<T>(
  path: string,
  init: RequestInit,
): Promise<T> {
  const response = await apiFetch<ApiResponse<T>>(path, {
    auth: true,
    ...init,
  });
  if (!response.data) {
    throw new Error(i18n.t("errors.server", { ns: "common" }));
  }
  return response.data;
}
