/**
 * Site-wide marketing config. Prefer Vite env overrides for deploy targets.
 * Never put secrets here — only public URLs and feature flags.
 */

function readEnv(key: string): string | undefined {
  const value = import.meta.env[key];
  return typeof value === "string" && value.trim() !== "" ? value.trim() : undefined;
}

const PRODUCTION_WEB_HOSTS = new Set([
  "app.darb.app",
  "darb.app",
  "www.darb.app",
  "localhost",
  "127.0.0.1",
]);

const PRODUCTION_STORE_HOSTS = new Set([
  "play.google.com",
  "apps.apple.com",
  "localhost",
  "127.0.0.1",
]);

function isAllowedPublicUrl(
  value: string,
  allowedHosts: ReadonlySet<string>,
): boolean {
  try {
    const url = new URL(value);
    const isDev = import.meta.env.DEV;
    if (isDev) {
      return url.protocol === "https:" || url.protocol === "http:";
    }
    if (url.protocol !== "https:") {
      return false;
    }
    return allowedHosts.has(url.hostname);
  } catch {
    return false;
  }
}

const siteUrl = readEnv("VITE_SITE_URL") ?? "https://darb.app";
const webAppUrl = readEnv("VITE_WEB_APP_URL") ?? "https://app.darb.app";
const playStoreUrl = readEnv("VITE_PLAY_STORE_URL");
const appStoreUrl = readEnv("VITE_APP_STORE_URL");

export const siteConfig = {
  name: "Darb",
  siteUrl: isAllowedPublicUrl(siteUrl, PRODUCTION_WEB_HOSTS)
    ? siteUrl.replace(/\/$/, "")
    : "https://darb.app",
  webAppUrl: isAllowedPublicUrl(webAppUrl, PRODUCTION_WEB_HOSTS)
    ? webAppUrl
    : "https://app.darb.app",
  playStoreUrl:
    playStoreUrl && isAllowedPublicUrl(playStoreUrl, PRODUCTION_STORE_HOSTS)
      ? playStoreUrl
      : undefined,
  appStoreUrl:
    appStoreUrl && isAllowedPublicUrl(appStoreUrl, PRODUCTION_STORE_HOSTS)
      ? appStoreUrl
      : undefined,
  /** When false, store CTAs show “Coming soon” instead of live deep links. */
  mobileAppsLive: Boolean(
    (playStoreUrl &&
      isAllowedPublicUrl(playStoreUrl, PRODUCTION_STORE_HOSTS)) ||
      (appStoreUrl && isAllowedPublicUrl(appStoreUrl, PRODUCTION_STORE_HOSTS)),
  ),
  supportEmail: "hello@darb.app",
  locales: ["en", "ar", "de"] as const,
  defaultLocale: "en" as const,
} as const;

export type SiteConfig = typeof siteConfig;
