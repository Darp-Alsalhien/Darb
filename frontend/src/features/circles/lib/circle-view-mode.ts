import type { SetURLSearchParams } from "react-router-dom";

export type CircleViewMode = "list" | "cards";

const VIEW_PARAM = "view";

function autoDefault(isMobile: boolean): CircleViewMode {
  return isMobile ? "cards" : "list";
}

export function parseCircleViewParam(
  searchParams: URLSearchParams,
): CircleViewMode | null {
  const raw = searchParams.get(VIEW_PARAM);
  if (raw === "list" || raw === "cards") return raw;
  return null;
}

export function resolveCircleViewMode(
  searchParams: URLSearchParams,
  isMobile: boolean,
): CircleViewMode {
  return parseCircleViewParam(searchParams) ?? autoDefault(isMobile);
}

export function setCircleViewMode(
  searchParams: URLSearchParams,
  setSearchParams: SetURLSearchParams,
  next: CircleViewMode,
  isMobile: boolean,
): void {
  const nextParams = new URLSearchParams(searchParams);
  if (next === autoDefault(isMobile)) {
    nextParams.delete(VIEW_PARAM);
  } else {
    nextParams.set(VIEW_PARAM, next);
  }
  setSearchParams(nextParams, { replace: true });
}
