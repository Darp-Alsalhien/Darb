import {
  ApiError,
  apiFetch,
  refreshFailureError,
  refreshSessionTokens,
} from "../../../lib/api-client.ts";
import i18n from "../../../i18n/index.ts";
import type { ApiResponse, AuthResponse } from "../types/index.ts";
import type { ChangePasswordRequestBody } from "../schemas/change-password.schema.ts";
import type { LoginRequestBody } from "../schemas/login.schema.ts";
import type { RegisterRequestBody } from "../schemas/register.schema.ts";
import {
  getRefreshToken,
  setSessionFromAuthResponse,
} from "../session/storage.ts";

export async function register(body: RegisterRequestBody): Promise<void> {
  await apiFetch<void>("/api/v1/auth/register", {
    method: "POST",
    body: JSON.stringify(body),
  });
}

export async function login(body: LoginRequestBody): Promise<AuthResponse> {
  const response = await apiFetch<ApiResponse<AuthResponse>>(
    "/api/v1/auth/login",
    {
      method: "POST",
      body: JSON.stringify(body),
    },
  );

  if (!response.success || !response.data) {
    throw new Error(response.message || i18n.t("errors.unexpected", { ns: "auth" }));
  }

  return setSessionFromAuthResponse(response.data);
}

/** Refreshes the session through the shared refresh path (one request across all tabs). */
export async function refresh(
  refreshToken?: string,
): Promise<AuthResponse> {
  const outcome = await refreshSessionTokens(refreshToken ?? getRefreshToken());
  if (outcome.kind === "refreshed" || outcome.kind === "reused") {
    return outcome.session;
  }
  if (outcome.kind === "ended") {
    throw new ApiError(401, i18n.t("errors.refreshTokenInvalid", { ns: "auth" }));
  }
  throw refreshFailureError(outcome.status);
}

export async function changePassword(
  body: ChangePasswordRequestBody,
): Promise<void> {
  await apiFetch<ApiResponse<void>>("/api/v1/auth/change-password", {
    method: "POST",
    auth: true,
    body: JSON.stringify(body),
  });
}
