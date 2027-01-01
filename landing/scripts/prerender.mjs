/**
 * Writes static HTML for /en, /ar and /de after `vite build`: language, direction,
 * head tags, JSON-LD and the page itself, rendered by src/entry-server.tsx with the
 * SVG path. The app hydrates it. URLs stay on the default hosts so
 * apply-site-url.mjs can rewrite them.
 */
import { mkdir, readdir, readFile, writeFile } from "node:fs/promises";
import path from "node:path";
import { pathToFileURL } from "node:url";
import { loadEnv } from "vite";

const SITE = "https://darb.app";
const LOCALES = ["en", "ar", "de"];
const OG_LOCALES = { en: "en_US", ar: "ar_AR", de: "de_DE" };

const env = loadEnv("production", process.cwd());
const distDir = path.resolve("dist");

const escape = (value) =>
  String(value)
    .replaceAll("&", "&amp;")
    .replaceAll("<", "&lt;")
    .replaceAll(">", "&gt;")
    .replaceAll('"', "&quot;");

/** `suffix` is "" for the home page and "/impressum" or "/privacy" for a legal page. */
function head(locale, t, suffix = "") {
  const url = `${SITE}/${locale}${suffix}`;
  const image = `${SITE}/og-cover.png`;
  const meta = suffix ? t.legal[suffix.slice(1)] : t.meta;
  const title = escape(meta.title);
  const description = escape(meta.description);
  const android = env.VITE_PLAY_STORE_URL || env.VITE_ANDROID_DOWNLOAD_URL;
  const jsonLd = {
    "@context": "https://schema.org",
    "@graph": [
      {
        "@type": "Organization",
        "@id": `${SITE}/#organization`,
        name: "Darb",
        url: `${SITE}/`,
        logo: `${SITE}/favicon.svg`,
      },
      {
        "@type": "WebSite",
        "@id": `${SITE}/#website`,
        url: `${SITE}/`,
        name: "Darb",
        publisher: { "@id": `${SITE}/#organization` },
        inLanguage: LOCALES,
      },
      {
        "@type": "WebPage",
        "@id": `${url}#webpage`,
        url,
        name: meta.title,
        description: meta.description,
        inLanguage: locale,
        isPartOf: { "@id": `${SITE}/#website` },
        about: { "@id": `${SITE}/#software` },
        primaryImageOfPage: image,
      },
      {
        "@type": "SoftwareApplication",
        "@id": `${SITE}/#software`,
        name: "Darb",
        applicationCategory: "EducationalApplication",
        operatingSystem: "Web, Android, iOS",
        url: `${SITE}/`,
        description: t.hero.subhead,
        ...(android ? { downloadUrl: new URL(android, SITE).href } : {}),
        publisher: { "@id": `${SITE}/#organization` },
      },
    ],
  };

  return [
    `<title>${title}</title>`,
    `<meta name="description" content="${description}" />`,
    `<link rel="canonical" href="${url}" />`,
    ...LOCALES.map((code) => `<link rel="alternate" hreflang="${code}" href="${SITE}/${code}${suffix}" />`),
    `<link rel="alternate" hreflang="x-default" href="${SITE}/en${suffix}" />`,
    `<meta property="og:type" content="website" />`,
    `<meta property="og:site_name" content="Darb" />`,
    `<meta property="og:locale" content="${OG_LOCALES[locale]}" />`,
    `<meta property="og:title" content="${title}" />`,
    `<meta property="og:description" content="${description}" />`,
    `<meta property="og:url" content="${url}" />`,
    `<meta property="og:image" content="${image}" />`,
    `<meta property="og:image:type" content="image/png" />`,
    `<meta property="og:image:width" content="1200" />`,
    `<meta property="og:image:height" content="630" />`,
    `<meta name="twitter:card" content="summary_large_image" />`,
    `<meta name="twitter:title" content="${title}" />`,
    `<meta name="twitter:description" content="${description}" />`,
    `<meta name="twitter:image" content="${image}" />`,
    `<script type="application/ld+json">${JSON.stringify(jsonLd).replaceAll("<", "\\u003c")}</script>`,
  ].join("\n    ");
}

const template = await readFile(path.join(distDir, "index.html"), "utf8");
for (const marker of ['<html lang="en" dir="ltr">', "<!--app-head-->", "<!--app-html-->"]) {
  if (!template.includes(marker)) throw new Error(`prerender: missing ${marker}`);
}

const ssr = await import(pathToFileURL(path.resolve("node_modules/.tmp/ssr/entry-server.js")).href);
const { render } = ssr;
// Legal pages are built only when their operator data is complete (src/config/legal.ts).
const legalPages = ssr.enabledLegalPages();
const assets = await readdir(path.join(distDir, "assets"));

for (const locale of LOCALES) {
  const t = JSON.parse(await readFile(path.resolve(`src/i18n/locales/${locale}.json`), "utf8"));
  // Fetch this language's texts together with the app, not after it.
  const chunk = assets.find((name) => new RegExp(`^${locale}-[\\w-]+\\.js$`).test(name));
  if (!chunk) throw new Error(`prerender: no text chunk for ${locale}`);
  const pages = [
    { suffix: "", page: undefined },
    ...legalPages.map((page) => ({ suffix: `/${page}`, page })),
  ];
  for (const { suffix, page } of pages) {
    const body = await render(locale, t, page);
    const html = template
      .replace('<html lang="en" dir="ltr">', `<html lang="${locale}" dir="${locale === "ar" ? "rtl" : "ltr"}">`)
      .replace("<!--app-head-->", () => `${head(locale, t, suffix)}\n    <link rel="modulepreload" href="/assets/${chunk}" />`)
      .replace("<!--app-html-->", () => body);
    await mkdir(path.join(distDir, locale, suffix), { recursive: true });
    await writeFile(path.join(distDir, locale, suffix, "index.html"), html);
    // The site root answers with English; its canonical points to /en.
    if (locale === "en" && !suffix) await writeFile(path.join(distDir, "index.html"), html);
  }
}

// Sitemap: the legal pages are listed only when they are built.
if (legalPages.length > 0) {
  const sitemapPath = path.join(distDir, "sitemap.xml");
  const sitemap = await readFile(sitemapPath, "utf8");
  const entries = LOCALES.flatMap((locale) =>
    legalPages.map(
      (page) =>
        `  <url>\n    <loc>${SITE}/${locale}/${page}</loc>\n    <priority>0.3</priority>\n  </url>\n`,
    ),
  ).join("");
  if (!sitemap.includes("</urlset>")) throw new Error("prerender: sitemap.xml has no </urlset>");
  await writeFile(sitemapPath, sitemap.replace("</urlset>", `${entries}</urlset>`));
}

console.log(`Prerendered ${LOCALES.join(", ")}${legalPages.length ? `; legal: ${legalPages.join(", ")}` : "; no legal pages (operator data empty)"}`);
