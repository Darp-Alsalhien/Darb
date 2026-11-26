import { useQuery, type UseQueryOptions } from "@tanstack/react-query";

import { fetchPageWords, type PageWords } from "../lib/page-words.ts";

export const mushafPageWordsKeys = {
  all: ["mushaf", "page-words"] as const,
  page: (page: number) => [...mushafPageWordsKeys.all, page] as const,
};

export function usePageWords(
  page: number | undefined,
  options?: Omit<
    UseQueryOptions<PageWords>,
    "queryKey" | "queryFn" | "enabled"
  >,
) {
  return useQuery({
    queryKey: mushafPageWordsKeys.page(page ?? 0),
    queryFn: () => fetchPageWords(page!),
    enabled: !!page && page >= 1 && page <= 604,
    staleTime: 24 * 60 * 60 * 1000,
    ...options,
  });
}
