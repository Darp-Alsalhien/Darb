import { appendFileSync } from "node:fs";

import { test as base, type BrowserContext } from "@playwright/test";

import { LIVE_PORTS } from "./env.ts";

/**
 * Blocks the live ports. Every attempt is pushed to `attempts`, so the fixture below can fail
 * the test. When REQUEST_LOG is set, the host of every http(s) request is also logged.
 */
export async function guard(context: BrowserContext, attempts: string[] = []): Promise<void> {
  await context.route(
    (url) => LIVE_PORTS.includes(url.port),
    (route) => route.abort(),
  );
  const log = process.env.REQUEST_LOG;
  context.on("request", (request) => {
    const url = new URL(request.url());
    if (!url.protocol.startsWith("http")) return;
    if (log) appendFileSync(log, `${url.host}\n`);
    if (LIVE_PORTS.includes(url.port)) attempts.push(url.host);
  });
}

export const test = base.extend({
  context: async ({ context }, use) => {
    const attempts: string[] = [];
    await guard(context, attempts);
    await use(context);
    if (attempts.length > 0) {
      const hosts = [...new Set(attempts)].join(", ");
      throw new Error(`The page contacted a live port (${attempts.length} request(s)): ${hosts}`);
    }
  },
});

export { expect, type Page } from "@playwright/test";
