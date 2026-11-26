#!/usr/bin/env node
/**
 * Build per-page Uthmani ayah JSON from Tanzil Project sources (commercial-safe).
 *
 * Attribution — Creative Commons Attribution 3.0 (CC BY 3.0):
 *   Tanzil Project — https://tanzil.net
 *   Uthmani text: dotquran/corpus (verbatim Tanzil CC BY 3.0)
 *   Page boundaries: https://tanzil.net/res/text/metadata/quran-data.xml
 *
 * Juz numbers are taken from the first half (A) of each page in madinah-604.json
 * (layout map only; text is not from KFGQPC/Tarteel assets).
 *
 * Output (see frontend/.gitignore):
 *   frontend/public/mushaf/tanzil/pages/{n}.json
 *
 * Usage:
 *   node scripts/fetch-tanzil-quran.mjs              # pages 1-3 (quick dev)
 *   node scripts/fetch-tanzil-quran.mjs --pages=1,2,3
 *   node scripts/fetch-tanzil-quran.mjs --all
 *   npm run fetch:quran-pages
 */
import { mkdirSync, readFileSync, writeFileSync } from "node:fs";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";

const __dirname = dirname(fileURLToPath(import.meta.url));
const OUT_DIR = join(__dirname, "..", "public", "mushaf", "tanzil", "pages");
const MADINAH_PATH = join(
  __dirname,
  "..",
  "src",
  "features",
  "mushaf",
  "data",
  "madinah-604.json",
);
const QURAN_JSON_URL =
  "https://raw.githubusercontent.com/dotquran/corpus/main/processed/uthmani/quran-uthmani.json";
const METADATA_XML_URL =
  "https://tanzil.net/res/text/metadata/quran-data.xml";

const TOTAL_PAGES = 604;
const DEFAULT_PAGES = [1, 2, 3];
const CONCURRENCY = 5;

const PAGE_TAG_RE =
  /<page\s+index="(\d+)"\s+sura="(\d+)"\s+aya="(\d+)"\s*\/>/g;

function printAttribution() {
  console.log(`
Attribution / licenses (CC BY 3.0)
  Tanzil Project: https://tanzil.net
  Uthmani text source: ${QURAN_JSON_URL}
  Page metadata: ${METADATA_XML_URL}
`);
}

function parseArgs(argv) {
  let pages = null;
  for (const arg of argv) {
    if (arg === "--all") {
      pages = Array.from({ length: TOTAL_PAGES }, (_, i) => i + 1);
      continue;
    }
    if (arg.startsWith("--pages=")) {
      const raw = arg.slice("--pages=".length);
      pages = raw
        .split(",")
        .map((s) => s.trim())
        .filter(Boolean)
        .map((s) => Number.parseInt(s, 10))
        .filter((n) => Number.isFinite(n) && n >= 1 && n <= TOTAL_PAGES);
      continue;
    }
    if (arg === "--help" || arg === "-h") {
      console.log(`Usage:
  node scripts/fetch-tanzil-quran.mjs [--pages=1,2,3] [--all]

Default: pages ${DEFAULT_PAGES.join(", ")} (quick dev).
Concurrency: ${CONCURRENCY} parallel writes.
`);
      printAttribution();
      process.exit(0);
    }
  }
  if (!pages || pages.length === 0) {
    pages = [...DEFAULT_PAGES];
  }
  return [...new Set(pages)].sort((a, b) => a - b);
}

function cmpAyah(sura, aya, sura2, aya2) {
  if (sura !== sura2) return sura - sura2;
  return aya - aya2;
}

function parsePageBoundaries(xmlText) {
  const pages = [];
  for (const match of xmlText.matchAll(PAGE_TAG_RE)) {
    pages.push({
      index: Number.parseInt(match[1], 10),
      sura: Number.parseInt(match[2], 10),
      aya: Number.parseInt(match[3], 10),
    });
  }
  pages.sort((a, b) => a.index - b.index);
  if (pages.length === 0) {
    throw new Error("No <page> markers found in Tanzil metadata XML");
  }
  return pages;
}

function buildJuzByPage() {
  const madinah = JSON.parse(readFileSync(MADINAH_PATH, "utf8"));
  const juzByPage = new Map();
  for (const half of madinah.halves) {
    if (half.half === "A") {
      juzByPage.set(half.page, half.juz);
    }
  }
  return juzByPage;
}

function buildSurahsFromJson(json) {
  const surahs = json.surahs;
  if (!Array.isArray(surahs)) {
    throw new Error("Expected quran-uthmani.json to contain a surahs array");
  }
  return surahs;
}

function collectAyahsForPage(surahs, startSura, startAya, endSura, endAya) {
  const bySurah = new Map();
  for (const surah of surahs) {
    const surahNum = surah.number;
    for (const ayah of surah.ayahs) {
      const ayahNum = ayah.number;
      const isSurahOpeningBismillah =
        ayahNum === 0 && surahNum === startSura && startAya === 1;
      if (
        ayahNum === 0 &&
        !isSurahOpeningBismillah
      ) {
        continue;
      }
      if (
        !isSurahOpeningBismillah &&
        cmpAyah(surahNum, ayahNum, startSura, startAya) < 0
      ) {
        continue;
      }
      if (cmpAyah(surahNum, ayahNum, endSura, endAya) >= 0) continue;
      if (!bySurah.has(surahNum)) bySurah.set(surahNum, []);
      bySurah.get(surahNum).push({ ayahNum, text: ayah.text });
    }
  }
  return [...bySurah.keys()]
    .sort((a, b) => a - b)
    .map((surahNum) => ({ surahNum, ayahs: bySurah.get(surahNum) }));
}

function buildAllPagePayloads(surahs, pageBounds, juzByPage) {
  const payloads = new Map();
  const lastSurah = surahs[surahs.length - 1];
  const terminalEnd = {
    sura: lastSurah.number + 1,
    aya: 1,
  };

  for (let i = 0; i < pageBounds.length; i++) {
    const page = pageBounds[i];
    const next = pageBounds[i + 1];
    const end = next
      ? { sura: next.sura, aya: next.aya }
      : { sura: terminalEnd.sura, aya: terminalEnd.aya };

    const juz = juzByPage.get(page.index);
    if (juz == null) {
      throw new Error(`No juz (half A) for page ${page.index} in madinah-604.json`);
    }

    payloads.set(page.index, {
      pageNumber: page.index,
      juz,
      surahs: collectAyahsForPage(
        surahs,
        page.sura,
        page.aya,
        end.sura,
        end.aya,
      ),
    });
  }
  return payloads;
}

async function fetchText(url) {
  const res = await fetch(url);
  if (!res.ok) {
    throw new Error(`HTTP ${res.status} for ${url}`);
  }
  return res.text();
}

async function runPool(items, limit, worker) {
  const errors = [];
  let index = 0;
  async function runner() {
    while (index < items.length) {
      const item = items[index++];
      try {
        await worker(item);
      } catch (err) {
        errors.push(err);
      }
    }
  }
  const runners = Array.from({ length: Math.min(limit, items.length) }, () =>
    runner(),
  );
  await Promise.all(runners);
  return errors;
}

async function main() {
  const pagesToWrite = parseArgs(process.argv.slice(2));
  mkdirSync(OUT_DIR, { recursive: true });
  printAttribution();
  console.log(
    `Downloading Tanzil sources and building ${pagesToWrite.length} page file(s) -> ${OUT_DIR} (${CONCURRENCY} parallel)...`,
  );

  const [jsonText, xmlText] = await Promise.all([
    fetchText(QURAN_JSON_URL),
    fetchText(METADATA_XML_URL),
  ]);

  const quranJson = JSON.parse(jsonText.replace(/^\uFEFF/, ""));
  const surahs = buildSurahsFromJson(quranJson);
  const pageBounds = parsePageBoundaries(xmlText);
  const juzByPage = buildJuzByPage();
  const allPayloads = buildAllPagePayloads(surahs, pageBounds, juzByPage);

  const written = [];
  const errors = await runPool(pagesToWrite, CONCURRENCY, async (pageNum) => {
    const payload = allPayloads.get(pageNum);
    if (!payload) {
      throw new Error(`No page boundary for page ${pageNum} in Tanzil metadata`);
    }
    const outPath = join(OUT_DIR, `${pageNum}.json`);
    writeFileSync(outPath, JSON.stringify(payload), "utf8");
    written.push(outPath);
    console.log(`  wrote ${outPath}`);
  });

  if (errors.length > 0) {
    for (const err of errors) {
      console.error(err);
    }
    process.exit(1);
  }

  console.log(`Done. ${written.length} file(s) written.`);
}

main().catch((err) => {
  console.error(err);
  process.exit(1);
});
