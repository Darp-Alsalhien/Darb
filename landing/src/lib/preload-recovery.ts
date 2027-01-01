/**
 * A new release replaces the hashed script files. A page still running the old version can no longer
 * load one of its lazy chunks, and Vite reports that as `vite:preloadError`. One reload fetches the
 * new version. A second failure soon after is not retried: the error is left to the page, so there
 * is no reload loop.
 *
 * Imported first in main.tsx, and it does not import i18n, so the listener is in place before the
 * language file loads.
 */
import { hasUnsavedChanges, trackUnsavedInput } from "@/lib/unsaved-changes.ts";

const RELOAD_MARK_KEY = "darb-landing-preload-reloaded-at";
const RETRY_AFTER_MS = 30_000;
const NOTICE_ID = "preload-reload-notice";

/** Time of the last automatic reload; 0 if none. Null when session storage is blocked. */
function lastReloadAt(): number | null {
  try {
    return Number(window.sessionStorage.getItem(RELOAD_MARK_KEY)) || 0;
  } catch {
    return null;
  }
}

function markReload(): boolean {
  try {
    window.sessionStorage.setItem(RELOAD_MARK_KEY, String(Date.now()));
    return true;
  } catch {
    return false;
  }
}

async function showReloadNotice(): Promise<void> {
  if (document.getElementById(NOTICE_ID)) return;
  const { default: i18n } = await import("@/i18n/index.ts");

  const box = document.createElement("div");
  box.id = NOTICE_ID;
  box.setAttribute("role", "alert");
  Object.assign(box.style, {
    position: "fixed",
    insetInlineStart: "1rem",
    insetInlineEnd: "1rem",
    bottom: "1rem",
    zIndex: "2147483000",
    display: "flex",
    alignItems: "center",
    justifyContent: "space-between",
    gap: "1rem",
    padding: "0.75rem 1rem",
    borderRadius: "0.75rem",
    background: "#1f2a24",
    color: "#ffffff",
    boxShadow: "0 8px 24px rgba(0, 0, 0, 0.25)",
    fontFamily: "inherit",
  });

  const text = document.createElement("span");
  text.textContent = i18n.t("preloadRecovery.message");

  const button = document.createElement("button");
  button.type = "button";
  button.textContent = i18n.t("preloadRecovery.reload");
  Object.assign(button.style, {
    minHeight: "44px",
    padding: "0 1rem",
    borderRadius: "0.5rem",
    border: "none",
    background: "#ffffff",
    color: "#1f2a24",
    fontWeight: "600",
    fontFamily: "inherit",
    cursor: "pointer",
  });
  button.addEventListener("click", () => window.location.reload());

  box.append(text, button);
  document.body.append(box);
}

function onPreloadError(event: Event): void {
  // Offline: the chunk is missing for lack of network, not because of a new release.
  if (!navigator.onLine) return;
  const last = lastReloadAt();
  // Storage blocked: no record of earlier reloads, so none is made (no loop possible).
  if (last === null) return;
  // Already reloaded a moment ago: leave this failure to the page.
  if (Date.now() - last < RETRY_AFTER_MS) return;
  // Unsaved input would be lost: keep the page and ask the visitor to reload.
  if (hasUnsavedChanges()) {
    void showReloadNotice();
    return;
  }
  if (!markReload()) return;
  event.preventDefault();
  window.location.reload();
}

function installPreloadRecovery(): void {
  window.addEventListener("vite:preloadError", onPreloadError);
  trackUnsavedInput();
}

installPreloadRecovery();
