import {
  createContext,
  useCallback,
  useEffect,
  useMemo,
  useRef,
  useState,
  type ReactNode,
} from "react";
import {
  changePassword as changePasswordApi,
  login as loginApi,
  refresh as refreshApi,
  register as registerApi,
} from "../api/auth-api.ts";
import type { ChangePasswordRequestBody } from "../schemas/change-password.schema.ts";
import type { LoginRequestBody } from "../schemas/login.schema.ts";
import type { RegisterRequestBody } from "../schemas/register.schema.ts";
import {
  clearSession,
  getRefreshToken,
  getUserSession,
  subscribeToSync,
} from "../session/storage.ts";
import type { UserSession } from "../types/index.ts";
import {
  ApiError,
  SESSION_ENDING_REFRESH_STATUSES,
} from "../../../lib/api-client.ts";
import { enterAccount } from "../../../lib/query-client.ts";
import i18n from "../../../i18n/index.ts";
import { normalizeRole } from "../utils/role.ts";

const DEFAULT_EXPIRES_IN_SEC = 900;
const REFRESH_LEAD_MS = 60_000;
/** After a refresh that failed for a reason other than a refusal, try again after this delay. */
const TRANSIENT_REFRESH_RETRY_MS = 30_000;

/** True when the refresh was refused (or there is no refresh token): the session has ended. */
function refreshEndedSession(error: unknown): boolean {
  if (!getRefreshToken()) return true;
  return (
    error instanceof ApiError &&
    SESSION_ENDING_REFRESH_STATUSES.includes(error.status)
  );
}

export type AuthActionResult =
  | { ok: true }
  | { ok: false; message: string; fieldErrors?: Record<string, string> };

export interface AuthContextValue {
  user: UserSession | null;
  isAuthenticated: boolean;
  isLoading: boolean;
  /**
   * Counts the changes from one signed-in account to another or to no account. The router is keyed
   * by it, so a page of the previous account is rebuilt, never kept on screen.
   */
  accountGeneration: number;
  login: (body: LoginRequestBody) => Promise<AuthActionResult>;
  logout: () => void;
  register: (body: RegisterRequestBody) => Promise<AuthActionResult>;
  changePassword: (body: ChangePasswordRequestBody) => Promise<AuthActionResult>;
}

// Context lives with provider; fast-refresh rule waived for co-located hook contract.
// eslint-disable-next-line react-refresh/only-export-components
export const AuthContext = createContext<AuthContextValue | null>(null);

function toActionError(error: unknown): AuthActionResult {
  if (error instanceof ApiError) {
    const fieldErrors = extractFieldErrors(error.body);
    return {
      ok: false,
      message: error.message,
      ...(fieldErrors ? { fieldErrors } : {}),
    };
  }
  if (error instanceof Error) {
    return { ok: false, message: error.message };
  }
  return { ok: false, message: i18n.t("errors.unknown", { ns: "common" }) };
}

function extractFieldErrors(
  body: unknown,
): Record<string, string> | undefined {
  if (!body || typeof body !== "object" || !("data" in body)) {
    return undefined;
  }
  const data = (body as { data?: unknown }).data;
  if (!data || typeof data !== "object" || Array.isArray(data)) {
    return undefined;
  }
  const entries = Object.entries(data).filter(
    (entry): entry is [string, string] => typeof entry[1] === "string",
  );
  return entries.length > 0 ? Object.fromEntries(entries) : undefined;
}

function withNormalizedRole(session: UserSession): UserSession {
  return { ...session, role: normalizeRole(session.role) };
}

interface AuthProviderProps {
  children: ReactNode;
}

export function AuthProvider({ children }: AuthProviderProps) {
  const [initialUser] = useState<UserSession | null>(() => {
    const session = getUserSession();
    return session ? withNormalizedRole(session) : null;
  });
  const [user, setUser] = useState<UserSession | null>(initialUser);
  const [accountGeneration, setAccountGeneration] = useState(0);
  const [isLoading, setIsLoading] = useState(false);

  const accountIdRef = useRef<string | null>(initialUser?.userId ?? null);
  const refreshTimerRef = useRef<ReturnType<typeof setTimeout> | null>(null);
  const refreshInFlightRef = useRef<Promise<boolean> | null>(null);
  const accessExpiresAtRef = useRef<number | null>(null);
  const refreshSessionRef = useRef<() => Promise<boolean>>(() =>
    Promise.resolve(false),
  );

  const clearRefreshTimer = useCallback(() => {
    if (refreshTimerRef.current !== null) {
      clearTimeout(refreshTimerRef.current);
      refreshTimerRef.current = null;
    }
  }, []);

  /**
   * The only place where the signed-in user changes. When the account changes, the cache and the
   * running requests of the previous account are dropped before the new user is rendered. Equal
   * user ids (a refreshed session of the same account) keep the cache and the pages.
   */
  const adoptUser = useCallback((session: UserSession | null): UserSession | null => {
    const normalized = session ? withNormalizedRole(session) : null;
    const previousId = accountIdRef.current;
    const nextId = normalized?.userId ?? null;
    if (nextId !== previousId) {
      accountIdRef.current = nextId;
      enterAccount(nextId);
      if (previousId !== null) {
        setAccountGeneration((generation) => generation + 1);
      }
    }
    setUser(normalized);
    return normalized;
  }, []);

  const applySession = useCallback(
    (session: UserSession, expiresInSec = DEFAULT_EXPIRES_IN_SEC) => {
      const normalized = adoptUser(session);
      accessExpiresAtRef.current = Date.now() + expiresInSec * 1000;
      return normalized;
    },
    [adoptUser],
  );

  const scheduleProactiveRefresh = useCallback(
    (expiresInSec = DEFAULT_EXPIRES_IN_SEC) => {
      clearRefreshTimer();
      const expiresAt =
        accessExpiresAtRef.current ?? Date.now() + expiresInSec * 1000;
      const delay = Math.max(expiresAt - Date.now() - REFRESH_LEAD_MS, 0);

      refreshTimerRef.current = setTimeout(() => {
        void refreshSessionRef.current();
      }, delay);
    },
    [clearRefreshTimer],
  );

  const refreshSession = useCallback(async (): Promise<boolean> => {
    if (refreshInFlightRef.current) {
      return refreshInFlightRef.current;
    }

    const promise = (async () => {
      try {
        const session = await refreshApi();
        const expiresIn = session.expiresIn ?? DEFAULT_EXPIRES_IN_SEC;
        applySession(session, expiresIn);
        scheduleProactiveRefresh(expiresIn);
        return true;
      } catch (error) {
        clearRefreshTimer();
        if (refreshEndedSession(error)) {
          clearSession();
          adoptUser(null);
          accessExpiresAtRef.current = null;
        } else {
          // Outage or lost connection: keep the session. One timer at most, no tight loop.
          refreshTimerRef.current = setTimeout(() => {
            void refreshSessionRef.current();
          }, TRANSIENT_REFRESH_RETRY_MS);
        }
        return false;
      }
    })();

    refreshInFlightRef.current = promise;
    try {
      return await promise;
    } finally {
      refreshInFlightRef.current = null;
    }
  }, [adoptUser, applySession, clearRefreshTimer, scheduleProactiveRefresh]);

  useEffect(() => {
    refreshSessionRef.current = refreshSession;
  }, [refreshSession]);

  const logout = useCallback(() => {
    clearRefreshTimer();
    clearSession();
    adoptUser(null);
    accessExpiresAtRef.current = null;
  }, [adoptUser, clearRefreshTimer]);

  const login = useCallback(
    async (body: LoginRequestBody): Promise<AuthActionResult> => {
      setIsLoading(true);
      try {
        const session = await loginApi(body);
        const expiresIn = session.expiresIn ?? DEFAULT_EXPIRES_IN_SEC;
        applySession(session, expiresIn);
        scheduleProactiveRefresh(expiresIn);
        return { ok: true };
      } catch (error) {
        return toActionError(error);
      } finally {
        setIsLoading(false);
      }
    },
    [applySession, scheduleProactiveRefresh],
  );

  const register = useCallback(
    async (body: RegisterRequestBody): Promise<AuthActionResult> => {
      setIsLoading(true);
      try {
        await registerApi(body);
        return { ok: true };
      } catch (error) {
        return toActionError(error);
      } finally {
        setIsLoading(false);
      }
    },
    [],
  );

  const changePassword = useCallback(
    async (body: ChangePasswordRequestBody): Promise<AuthActionResult> => {
      setIsLoading(true);
      try {
        await changePasswordApi(body);
        return { ok: true };
      } catch (error) {
        return toActionError(error);
      } finally {
        setIsLoading(false);
      }
    },
    [],
  );

  useEffect(() => {
    if (user) {
      const expiresIn = user.expiresIn ?? DEFAULT_EXPIRES_IN_SEC;
      if (!accessExpiresAtRef.current) {
        accessExpiresAtRef.current = Date.now() + expiresIn * 1000;
      }
      scheduleProactiveRefresh(expiresIn);
    }

    return () => {
      clearRefreshTimer();
    };
  }, [user, scheduleProactiveRefresh, clearRefreshTimer]);

  // Sync session changes from other tabs via BroadcastChannel
  useEffect(() => {
    const unsubscribe = subscribeToSync((session) => {
      if (session) {
        accessExpiresAtRef.current =
          Date.now() + (session.expiresIn ?? DEFAULT_EXPIRES_IN_SEC) * 1000;
        adoptUser(session);
        scheduleProactiveRefresh(session.expiresIn ?? DEFAULT_EXPIRES_IN_SEC);
      } else {
        clearRefreshTimer();
        adoptUser(null);
        accessExpiresAtRef.current = null;
      }
    });
    return unsubscribe;
  }, [adoptUser, clearRefreshTimer, scheduleProactiveRefresh]);

  const value = useMemo<AuthContextValue>(
    () => ({
      user,
      isAuthenticated: user !== null,
      isLoading,
      accountGeneration,
      login,
      logout,
      register,
      changePassword,
    }),
    [user, isLoading, accountGeneration, login, logout, register, changePassword],
  );

  return (
    <AuthContext.Provider value={value}>{children}</AuthContext.Provider>
  );
}
