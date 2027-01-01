/** Ports of the live deployment on the shared server. Tests must never reach them. */
export const LIVE_PORTS = ["8089", "8090", "8091", "15432"];

function requireApiUrl(): string {
  const url = process.env.API_URL;
  if (!url) {
    throw new Error(
      "API_URL is not set. These tests create accounts, so point them at a throwaway backend, e.g. API_URL=http://localhost:18089",
    );
  }
  if (LIVE_PORTS.includes(new URL(url).port)) {
    throw new Error(`Refusing API_URL=${url}: that port belongs to the live site.`);
  }
  return url.replace(/\/$/, "");
}

export const API_URL = requireApiUrl();
