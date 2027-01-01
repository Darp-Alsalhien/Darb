import type { ReactNode } from "react";

import { ErrorState } from "@/components/shared/error-state.tsx";
import { Skeleton } from "@/components/ui/skeleton.tsx";

type QueryLike<T> = {
  data: T | undefined;
  isError: boolean;
  refetch: () => unknown;
};

/** Loading, error (with retry) and empty states around one query. */
export function QueryContent<T>({
  query,
  empty,
  isEmpty,
  children,
}: {
  query: QueryLike<T>;
  empty?: string;
  isEmpty?: (data: T) => boolean;
  children: (data: T) => ReactNode;
}) {
  if (query.data === undefined) {
    if (query.isError) return <ErrorState onRetry={() => void query.refetch()} />;
    return (
      <div className="flex flex-col gap-3">
        <Skeleton className="h-6 w-2/3" />
        <Skeleton className="h-16 w-full" />
      </div>
    );
  }
  if (isEmpty?.(query.data)) {
    return <p className="text-sm text-muted-foreground">{empty}</p>;
  }
  return children(query.data);
}
