import type { ApiResponse } from "./types/api.ts";
import i18n from "../i18n/index.ts";
import type { AuthResponse, UserSession } from "../features/auth/types/index.ts";
import {
  clearSession,
  getAccessToken,
  getRefreshToken,
  getStoredUser,
  getUserSession,
  setSessionFromAuthResponse,
} from "../features/auth/session/storage.ts";

export type { ApiResponse } from "./types/api.ts";

// Single source of truth for the backend URL. Change here → all API calls follow.
const API_BASE_URL = import.meta.env.VITE_API_URL ?? "http://localhost:8089";

const REFRESH_PATH = "/api/v1/auth/refresh";
/** One refresh at a time for all tabs: the server rotates the refresh token on every use. */
const REFRESH_LOCK_NAME = "darb.refresh";

export class ApiError extends Error {
  readonly status: number;
  readonly body: unknown;

  constructor(status: number, message: string, body?: unknown) {
    super(message);
    this.name = "ApiError";
    this.status = status;
    this.body = body;
  }
}

export interface ApiFetchOptions extends Omit<RequestInit, "headers"> {
  headers?: HeadersInit;
  /** Attach Bearer access token from session storage. */
  auth?: boolean;
  /** Skip automatic refresh-and-retry on 401 (used internally). */
  skipRefresh?: boolean;
}

/**
 * Statuses the refresh endpoint answers for a refresh token it refuses (backend AuthService:
 * invalid, expired, wrong type, unknown or deactivated user -> 401; a body that fails validation
 * -> 400). Only these end the session. Any other failure keeps the tokens.
 */
export const SESSION_ENDING_REFRESH_STATUSES: readonly number[] = [400, 401, 403];

/**
 * Outcome of one refresh attempt, shared by every caller that waited for it.
 * - refreshed: this attempt rotated the tokens; the new session is stored.
 * - reused: the tokens were already replaced (another tab refreshed, or an account signed in);
 *   the stored session is used and no request was sent.
 * - ended: the refresh token was refused, or there is no session.
 * - transient: no verdict (network, server); the session is kept.
 */
export type RefreshOutcome =
  | { kind: "refreshed"; session: AuthResponse }
  | { kind: "reused"; session: UserSession }
  | { kind: "ended" }
  | { kind: "transient"; status: number };

/** Requests of the signed-in account. Aborted when the account changes. Refreshes are not part of it. */
let accountController = new AbortController();

/** Cancels the running requests of the account that is going away. Later requests get a fresh signal. */
export function abortAccountRequests(): void {
  accountController.abort();
  accountController = new AbortController();
}

let refreshInFlight: { refreshToken: string; outcome: Promise<RefreshOutcome> } | null = null;

async function readResponseText(response: Response): Promise<string> {
  return response.text();
}

function parseJsonBody<T>(text: string): T | undefined {
  if (!text) {
    return undefined;
  }
  return JSON.parse(text) as T;
}

function extractErrorMessage(body: unknown, fallback: string): string {
  if (
    body &&
    typeof body === "object" &&
    "message" in body &&
    typeof (body as ApiResponse<unknown>).message === "string"
  ) {
    return (body as ApiResponse<unknown>).message;
  }
  return fallback;
}

/** The error a request shows when a refresh gave no verdict. */
export function refreshFailureError(status: number): ApiError {
  const key =
    status === 0 ? "errors.network" : status >= 500 ? "errors.server" : "errors.unknown";
  return new ApiError(status, i18n.t(key, { ns: "common" }));
}

/** The session the stored tokens describe now: another tab or a sign-in has written them. */
function reusedOutcome(): RefreshOutcome {
  const session = getUserSession();
  return session ? { kind: "reused", session } : { kind: "ended" };
}

/**
 * Markers held for a moment after a successful rotation, named after the refresh token:
 * - ROTATED: the token was replaced. A tab that still starts with it must not send it again.
 * - ISSUED: the token was just issued. A tab that starts with it already has a fresh session.
 */
const ROTATED_MARKER = "darb.rotated.";
const ISSUED_MARKER = "darb.issued.";
const ROTATION_MARKER_MS = 10_000;
/** How long a tab waits for its storage to show the token another tab has just written. */
const STORAGE_CATCH_UP_MS = 2_000;
/** Safety net: how long a refused refresh waits for a newly written token before it ends the session. */
const REFUSAL_CATCH_UP_MS = 500;
const CATCH_UP_POLL_MS = 50;

function canHashRotationMarker(): boolean {
  return typeof crypto !== "undefined" && typeof crypto.subtle?.digest === "function";
}

async function rotationMarkerName(prefix: string, token: string): Promise<string> {
  const digest = await crypto.subtle.digest("SHA-256", new TextEncoder().encode(token));
  const hex = Array.from(new Uint8Array(digest), (byte) => byte.toString(16).padStart(2, "0")).join("");
  return `${prefix}${hex}`;
}

/** True when a marker of `prefix` for `token` is held by any tab. */
async function rotationMarkerHeld(prefix: string, token: string): Promise<boolean> {
  const locks = typeof navigator === "undefined" ? undefined : navigator.locks;
  if (!locks || typeof locks.query !== "function" || !canHashRotationMarker()) {
    return false;
  }
  const name = await rotationMarkerName(prefix, token);
  const state = await locks.query();
  return (state.held ?? []).some((lock) => lock.name === name);
}

/**
 * Holds a marker for `token`. It does not block other locks, and it resolves once the marker is
 * granted, so it is held before the refresh lock is released.
 */
function holdRotationMarker(prefix: string, token: string): Promise<void> {
  const locks = typeof navigator === "undefined" ? undefined : navigator.locks;
  if (!locks || typeof locks.request !== "function" || !canHashRotationMarker()) {
    return Promise.resolve();
  }
  return rotationMarkerName(prefix, token).then(
    (name) =>
      new Promise<void>((granted) => {
        locks
          .request(name, () => {
            granted();
            return new Promise<void>((done) => setTimeout(done, ROTATION_MARKER_MS));
          })
          .catch(() => granted());
      }),
    () => undefined,
  );
}

/** Resolves true as soon as the stored refresh token differs from `token`; false when time runs out. */
async function storedTokenChangedWithin(token: string, ms: number): Promise<boolean> {
  const deadline = Date.now() + ms;
  while (getRefreshToken() === token) {
    if (Date.now() >= deadline) {
      return false;
    }
    await new Promise((resolve) => setTimeout(resolve, CATCH_UP_POLL_MS));
  }
  return true;
}

/** One refresh inside the lock: the token is checked again before anything is sent. */
async function refreshInsideLock(startToken: string): Promise<RefreshOutcome> {
  if (getRefreshToken() !== startToken) {
    return reusedOutcome();
  }
  if (await rotationMarkerHeld(ROTATED_MARKER, startToken)) {
    // Another tab replaced this token; its write may not be visible here yet. Never send it again.
    return (await storedTokenChangedWithin(startToken, STORAGE_CATCH_UP_MS))
      ? reusedOutcome()
      : { kind: "transient", status: 0 };
  }
  if (await rotationMarkerHeld(ISSUED_MARKER, startToken)) {
    // Another tab issued this token moments ago: the stored session is already fresh.
    return reusedOutcome();
  }
  return sendRefresh(startToken);
}

async function sendRefresh(sentToken: string): Promise<RefreshOutcome> {
  const stillCurrent = () => getRefreshToken() === sentToken;

  let response: Response;
  try {
    response = await fetch(`${API_BASE_URL}${REFRESH_PATH}`, {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({ refreshToken: sentToken }),
    });
  } catch {
    // No response at all (connection lost, server unreachable): the tokens are not judged.
    return stillCurrent() ? { kind: "transient", status: 0 } : reusedOutcome();
  }

  // The stored tokens were replaced while this request was in flight. The answer belongs to a
  // session that is no longer stored: it is neither used nor judged, so a 401 cannot end the
  // session that replaced it.
  if (!stillCurrent()) {
    return reusedOutcome();
  }

  if (SESSION_ENDING_REFRESH_STATUSES.includes(response.status)) {
    // Safety net: another tab may have replaced this token a moment ago, with storage not yet
    // showing it. Only a refusal that stays unanswered by a new token ends the session.
    if (await storedTokenChangedWithin(sentToken, REFUSAL_CATCH_UP_MS)) {
      return reusedOutcome();
    }
    clearSession();
    return { kind: "ended" };
  }
  if (!response.ok) {
    return { kind: "transient", status: response.status };
  }

  let body: ApiResponse<AuthResponse> | undefined;
  try {
    body = parseJsonBody<ApiResponse<AuthResponse>>(await readResponseText(response));
  } catch {
    // An unreadable body on a success status is not a refusal either.
    body = undefined;
  }
  if (!stillCurrent()) {
    return reusedOutcome();
  }
  if (!body?.success || !body.data) {
    return { kind: "transient", status: 0 };
  }
  setSessionFromAuthResponse(body.data);
  // Marked while the refresh lock is still held, so a tab that queued behind this one sees them.
  await Promise.all([
    holdRotationMarker(ROTATED_MARKER, sentToken),
    holdRotationMarker(ISSUED_MARKER, body.data.refreshToken),
  ]);
  return { kind: "refreshed", session: body.data };
}

/** Runs the task under the cross-tab refresh lock. Without Web Locks, it runs at once. */
function runExclusiveRefresh<T>(task: () => Promise<T>): Promise<T> {
  const locks = typeof navigator === "undefined" ? undefined : navigator.locks;
  if (!locks || typeof locks.request !== "function") {
    return task();
  }
  return locks.request(REFRESH_LOCK_NAME, task);
}

/**
 * The only code path that calls the refresh endpoint. Inside the lock it reads the stored refresh
 * token again: if it is no longer the one this call started with, another tab has already rotated
 * it, and the stored session is used instead of sending a second request.
 */
export function refreshSessionTokens(
  startToken: string | null = getRefreshToken(),
): Promise<RefreshOutcome> {
  if (!startToken) {
    clearSession();
    return Promise.resolve({ kind: "ended" });
  }
  if (refreshInFlight?.refreshToken === startToken) {
    return refreshInFlight.outcome;
  }

  const outcome = runExclusiveRefresh(() => refreshInsideLock(startToken)).finally(() => {
    if (refreshInFlight?.outcome === outcome) {
      refreshInFlight = null;
    }
  });
  refreshInFlight = { refreshToken: startToken, outcome };
  return outcome;
}

function buildHeaders(
  initHeaders: HeadersInit | undefined,
  auth: boolean,
  accessToken?: string,
): Headers {
  const headers = new Headers(initHeaders);
  if (!headers.has("Content-Type")) {
    headers.set("Content-Type", "application/json");
  }
  if (auth && accessToken) {
    headers.set("Authorization", `Bearer ${accessToken}`);
  }
  return headers;
}

function storedUserId(): string | null {
  return getStoredUser()?.userId ?? null;
}

/** Rejects a request of an account that is no longer signed in, the same way an abort does. */
function accountChangedError(): DOMException {
  return new DOMException("The account changed while the request was running.", "AbortError");
}

function resolveUrl(path: string): string {
  return path.startsWith("http") ? path : `${API_BASE_URL}${path}`;
}

export async function apiFetch<T>(
  path: string,
  options: ApiFetchOptions = {},
): Promise<T> {
  const { auth = false, skipRefresh = false, headers: initHeaders, ...init } =
    options;

  const url = resolveUrl(path);
  // Token and account are read in the same synchronous step, so they come from one stored session.
  let accessToken = auth ? getAccessToken() : null;
  const startedUserId = auth ? storedUserId() : null;

  const doRequest = async (token: string | null) => {
    try {
      return await fetch(url, {
        ...init,
        signal: init.signal ?? accountController.signal,
        headers: buildHeaders(initHeaders, auth, token ?? undefined),
      });
    } catch (error) {
      // fetch rejects with a TypeError when the server cannot be reached; aborts pass through.
      if (error instanceof TypeError) {
        throw new ApiError(0, i18n.t("errors.network", { ns: "common" }));
      }
      throw error;
    }
  };

  let response = await doRequest(accessToken);

  if (response.status === 401 && auth && !skipRefresh) {
    const outcome = await refreshSessionTokens();
    if (outcome.kind === "refreshed" || outcome.kind === "reused") {
      // A request is repeated only for the account that started it. If another tab has signed that
      // account out or another account in, nothing is sent; the request fails like an aborted one.
      if (outcome.session.userId !== startedUserId || storedUserId() !== startedUserId) {
        throw accountChangedError();
      }
      accessToken = outcome.session.accessToken;
      response = await doRequest(accessToken);
    } else if (outcome.kind === "ended") {
      throw new ApiError(401, i18n.t("errors.refreshTokenInvalid", { ns: "auth" }));
    } else {
      // The refresh failed for a reason other than a refusal: the session stays, and this request
      // fails with the refresh status so that the page shows its error state with retry.
      throw refreshFailureError(outcome.status);
    }
  }

  const text = await readResponseText(response);
  const body = parseJsonBody<T | ApiResponse<unknown>>(text);

  if (!response.ok) {
    throw new ApiError(
      response.status,
      extractErrorMessage(
        body,
        i18n.t(response.status >= 500 ? "errors.server" : "errors.unknown", { ns: "common" }),
      ),
      body,
    );
  }

  return (body ?? (undefined as T)) as T;
}
