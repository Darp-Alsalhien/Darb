#!/usr/bin/env node
/**
 * @deprecated Use scripts/fetch-tanzil-quran.mjs instead.
 *
 * TarteelAI/quran-assets (KFGQPC glyph layout) is no longer used.
 * The Darb frontend builds per-page JSON from Tanzil Project sources.
 */
console.error(`
DEPRECATED: fetch-quran-assets.mjs has been removed.

Use the Tanzil-based fetch script instead:
  node scripts/fetch-tanzil-quran.mjs [--pages=1,2,3 | --all]
  npm run fetch:quran-pages

See frontend/ATTRIBUTIONS.md for license details.
`);
process.exit(1);
