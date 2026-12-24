/**
 * Site-wide marketing config. Prefer Vite env overrides for deploy targets.
 * Never put secrets here — only public URLs and feature flags.
 */

function readEnv(key: string): string | undefined {
  const value = import.meta.env[key];
  return typeof value === "string" && value.trim() !== "" ? value.trim() : undefined;
}

function hostFromUrl(value: string | undefined): string | undefined {
  if (!value) {
    return undefined;
  }
  try {
    return new URL(value).hostname;
  } catch {
    return undefined;
  }
}

const siteUrl = readEnv("VITE_SITE_URL") ?? "https://darb.app";
const webAppUrl = readEnv("VITE_WEB_APP_URL") ?? "https://app.darb.app";
const playStoreUrl = readEnv("VITE_PLAY_STORE_URL");
const appStoreUrl = readEnv("VITE_APP_STORE_URL");
const androidDownloadUrl = readEnv("VITE_ANDROID_DOWNLOAD_URL");
const iosDownloadUrl = readEnv("VITE_IOS_DOWNLOAD_URL");

const PRODUCTION_WEB_HOSTS = new Set(
  [
    "app.darb.app",
    "darb.app",
    "www.darb.app",
    "darb.bebpop.com",
    "www.darb.bebpop.com",
    "app.darb.bebpop.com",
    "darb-app.bebpop.com",
    "www.darb-app.bebpop.com",
    "localhost",
    "127.0.0.1",
    hostFromUrl(siteUrl),
    hostFromUrl(webAppUrl),
  ].filter((host): host is string => Boolean(host)),
);

const PRODUCTION_STORE_HOSTS = new Set([
  "play.google.com",
  "apps.apple.com",
  "localhost",
  "127.0.0.1",
  ...PRODUCTION_WEB_HOSTS,
]);

function isRelativeDownloadPath(value: string): boolean {
  return value.startsWith("/downloads/") && !value.includes("://") && !value.includes("..");
}

function isAllowedPublicUrl(
  value: string,
  allowedHosts: ReadonlySet<string>,
): boolean {
  if (isRelativeDownloadPath(value)) {
    return true;
  }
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

function allowedUrl(
  value: string | undefined,
  allowedHosts: ReadonlySet<string>,
): string | undefined {
  return value && isAllowedPublicUrl(value, allowedHosts) ? value : undefined;
}

const resolvedPlayStoreUrl = allowedUrl(playStoreUrl, PRODUCTION_STORE_HOSTS);
const resolvedAppStoreUrl = allowedUrl(appStoreUrl, PRODUCTION_STORE_HOSTS);
const resolvedAndroidDownloadUrl = allowedUrl(
  androidDownloadUrl,
  PRODUCTION_WEB_HOSTS,
);
const resolvedIosDownloadUrl = allowedUrl(iosDownloadUrl, PRODUCTION_WEB_HOSTS);

export const siteConfig = {
  name: "Darb",
  siteUrl: isAllowedPublicUrl(siteUrl, PRODUCTION_WEB_HOSTS)
    ? siteUrl.replace(/\/$/, "")
    : "https://darb.app",
  webAppUrl: isAllowedPublicUrl(webAppUrl, PRODUCTION_WEB_HOSTS)
    ? webAppUrl
    : "https://app.darb.app",
  playStoreUrl: resolvedPlayStoreUrl,
  appStoreUrl: resolvedAppStoreUrl,
  androidDownloadUrl: resolvedAndroidDownloadUrl,
  iosDownloadUrl: resolvedIosDownloadUrl,
  androidHref: resolvedPlayStoreUrl ?? resolvedAndroidDownloadUrl,
  iosHref: resolvedAppStoreUrl ?? resolvedIosDownloadUrl,
  /** When false, store CTAs show “Coming soon” instead of live deep links. */
  mobileAppsLive: Boolean(
    resolvedPlayStoreUrl ||
      resolvedAppStoreUrl ||
      resolvedAndroidDownloadUrl ||
      resolvedIosDownloadUrl,
  ),
  supportEmail: "hello@darb.app",
  locales: ["en", "ar", "de"] as const,
  defaultLocale: "en" as const,
} as const;

export function isDirectDownloadHref(href: string | undefined): boolean {
  if (!href) {
    return false;
  }
  if (isRelativeDownloadPath(href)) {
    return true;
  }
  try {
    return new URL(href).pathname.startsWith("/downloads/");
  } catch {
    return false;
  }
}

export type SiteConfig = typeof siteConfig;
