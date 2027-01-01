import { QueryClient } from "@tanstack/react-query";

import { abortAccountRequests, ApiError } from "./api-client.ts";

export const queryClient = new QueryClient({
  defaultOptions: {
    queries: {
      staleTime: 30_000,
      retry: (failureCount, error) => {
        if (error instanceof ApiError && error.status === 401) {
          return false;
        }
        return failureCount < 2;
      },
    },
    mutations: {
      retry: false,
    },
  },
});

export const staticQueryOptions = {
  staleTime: 5 * 60_000,
};

/** The account whose data the cache holds. `undefined` until the first account is entered. */
let cacheAccountId: string | null | undefined;

/**
 * Called by the auth layer before the signed-in user changes (sign-in, sign-out, expired session,
 * or a change in another tab). Cancels the running requests of the previous account and empties
 * the cache, so the next account never renders or receives the previous account's data. A late
 * answer to a removed query is written to that query alone, not to the new cache.
 */
export function enterAccount(userId: string | null): void {
  if (userId === cacheAccountId) return;
  cacheAccountId = userId;
  abortAccountRequests();
  void queryClient.cancelQueries();
  queryClient.clear();
}
