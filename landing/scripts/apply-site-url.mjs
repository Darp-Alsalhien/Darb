import { readdir, readFile, writeFile } from "node:fs/promises";
import path from "node:path";

const distDir = path.resolve("dist");
// `||`, not `??`: an empty variable means "use the default", as in src/config/site.ts.
const siteUrl = (process.env.VITE_SITE_URL?.trim() || "https://darb.app").replace(/\/$/, "");
const webAppUrl = (process.env.VITE_WEB_APP_URL?.trim() || "https://app.darb.app").replace(/\/$/, "");
const fromSite = "https://darb.app";
const fromApp = "https://app.darb.app";

async function walk(dir) {
  const entries = await readdir(dir, { withFileTypes: true });
  const files = [];
  for (const entry of entries) {
    const full = path.join(dir, entry.name);
    if (entry.isDirectory()) {
      files.push(...(await walk(full)));
    } else {
      files.push(full);
    }
  }
  return files;
}

const files = await walk(distDir);
const textExt = new Set([".html", ".txt", ".xml", ".json", ".webmanifest"]);

for (const file of files) {
  if (!textExt.has(path.extname(file))) {
    continue;
  }
  const original = await readFile(file, "utf8");
  const next = original.replaceAll(fromSite, siteUrl).replaceAll(fromApp, webAppUrl);
  if (next !== original) {
    await writeFile(file, next);
  }
}

console.log(`Applied site URL ${siteUrl} and web app URL ${webAppUrl}`);
