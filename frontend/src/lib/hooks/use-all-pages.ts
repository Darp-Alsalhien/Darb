import { useQuery } from "@tanstack/react-query";

import type { PageResponse } from "@/lib/types/api.ts";

/**
 * Loads every row of a list. The key must start with the list's own prefix (for example
 * enrollmentKeys.lists()), so mutations that invalidate the list also refresh this query,
 * and it adds "all" so it never shares a cache entry with a one-page query.
 */
export function useAllPages<T>(
  queryKey: readonly unknown[],
  fetchAll: (signal: AbortSignal) => Promise<PageResponse<T>>,
  enabled = true,
) {
  return useQuery({
    queryKey: [...queryKey, "all"],
    queryFn: ({ signal }) => fetchAll(signal),
    enabled,
  });
}
