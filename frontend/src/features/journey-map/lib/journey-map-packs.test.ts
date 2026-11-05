import assert from "node:assert/strict";
import { describe, it } from "node:test";

import {
  DEFAULT_JOURNEY_MAP_PACK,
  JOURNEY_MAP_PACK_IDS,
  JOURNEY_MAP_PACKS,
  JOURNEY_PACK_VAR_NAMES,
  mergeJourneyMapPackIntoSettings,
  parseJourneyMapPackFromMosqueSettings,
  parseJourneyMapPackId,
  type JourneyMapPack,
} from "./journey-map-packs.ts";

const MIN_TEXT_CONTRAST = 4.5;
const MIN_GRAPHIC_CONTRAST = 3;
const HEX_COLOUR_PATTERN = /^#[0-9a-f]{6}$/i;

function channelLuminance(channel: number): number {
  const srgb = channel / 255;
  return srgb <= 0.03928 ? srgb / 12.92 : ((srgb + 0.055) / 1.055) ** 2.4;
}

/** WCAG 2 relative luminance of a #rrggbb colour. */
function relativeLuminance(hexColour: string): number {
  assert.match(hexColour, HEX_COLOUR_PATTERN);
  const value = Number.parseInt(hexColour.slice(1), 16);
  const red = channelLuminance((value >> 16) & 0xff);
  const green = channelLuminance((value >> 8) & 0xff);
  const blue = channelLuminance(value & 0xff);
  return 0.2126 * red + 0.7152 * green + 0.0722 * blue;
}

/** WCAG 2 contrast ratio, from 1 to 21. */
function contrastRatio(foregroundHex: string, backgroundHex: string): number {
  const luminances = [relativeLuminance(foregroundHex), relativeLuminance(backgroundHex)];
  const lighter = Math.max(...luminances);
  const darker = Math.min(...luminances);
  return (lighter + 0.05) / (darker + 0.05);
}

function packFor(id: (typeof JOURNEY_MAP_PACK_IDS)[number]): JourneyMapPack {
  return JOURNEY_MAP_PACKS[id];
}

describe("parseJourneyMapPackId", () => {
  it("defaults unknown pack ids to defensive", () => {
    assert.equal(parseJourneyMapPackId(undefined), DEFAULT_JOURNEY_MAP_PACK);
    assert.equal(parseJourneyMapPackId("nope"), "defensive");
    assert.equal(parseJourneyMapPackId("garden"), "garden");
  });
});

describe("parseJourneyMapPackFromMosqueSettings", () => {
  it("reads the pack from mosque settings JSON", () => {
    assert.equal(parseJourneyMapPackFromMosqueSettings(null), "defensive");
    assert.equal(
      parseJourneyMapPackFromMosqueSettings(
        JSON.stringify({ inviteCode: "x", journeyMapPack: "mountain" }),
      ),
      "mountain",
    );
  });

  it("falls back to defensive when settings are not valid JSON", () => {
    assert.equal(parseJourneyMapPackFromMosqueSettings("{not json"), "defensive");
  });
});

describe("mergeJourneyMapPackIntoSettings", () => {
  it("sets the pack and preserves other settings keys", () => {
    const merged = mergeJourneyMapPackIntoSettings(
      JSON.stringify({ inviteCode: "abc", other: 1 }),
      "constellation",
    );
    const settings = JSON.parse(merged) as Record<string, unknown>;
    assert.equal(settings.inviteCode, "abc");
    assert.equal(settings.other, 1);
    assert.equal(settings.journeyMapPack, "constellation");
  });

  it("starts from empty settings when the existing JSON is malformed", () => {
    const merged = mergeJourneyMapPackIntoSettings("{not json", "garden");
    assert.deepEqual(JSON.parse(merged), { journeyMapPack: "garden" });
  });
});

describe("JOURNEY_MAP_PACKS", () => {
  it("exposes one pack per id", () => {
    assert.deepEqual(Object.keys(JOURNEY_MAP_PACKS).sort(), [...JOURNEY_MAP_PACK_IDS].sort());
    for (const id of JOURNEY_MAP_PACK_IDS) {
      assert.equal(packFor(id).id, id);
    }
  });

  it("gives each world its own backdrop kind", () => {
    const backdropByPack = Object.fromEntries(
      JOURNEY_MAP_PACK_IDS.map((id) => [id, packFor(id).backdrop]),
    );
    assert.deepEqual(backdropByPack, {
      defensive: "walls",
      garden: "leaves",
      constellation: "stars",
      mountain: "ridges",
    });
  });

  for (const id of JOURNEY_MAP_PACK_IDS) {
    describe(`${id} palette`, () => {
      it("defines every journey CSS variable as a hex colour", () => {
        const pack = packFor(id);
        for (const name of JOURNEY_PACK_VAR_NAMES) {
          assert.ok(name in pack.cssVars, `missing ${name}`);
          assert.match(pack.cssVars[name] ?? "", HEX_COLOUR_PATTERN);
        }
      });

      it("defines no variables beyond the journey set", () => {
        assert.deepEqual(
          Object.keys(packFor(id).cssVars).sort(),
          [...JOURNEY_PACK_VAR_NAMES].sort(),
        );
      });

      it("keeps ink readable on the background", () => {
        const { cssVars } = packFor(id);
        const ratio = contrastRatio(cssVars["--journey-ink"] ?? "", cssVars["--journey-bg"] ?? "");
        assert.ok(ratio >= MIN_TEXT_CONTRAST, `ratio ${ratio.toFixed(2)}`);
      });

      it("keeps card ink readable on the card", () => {
        const { cssVars } = packFor(id);
        const ratio = contrastRatio(
          cssVars["--journey-card-ink"] ?? "",
          cssVars["--journey-card"] ?? "",
        );
        assert.ok(ratio >= MIN_TEXT_CONTRAST, `ratio ${ratio.toFixed(2)}`);
      });

      it("keeps card ink readable on the journey fill", () => {
        const { cssVars } = packFor(id);
        const ratio = contrastRatio(
          cssVars["--journey-card-ink"] ?? "",
          cssVars["--journey-fill"] ?? "",
        );
        assert.ok(ratio >= MIN_TEXT_CONTRAST, `ratio ${ratio.toFixed(2)}`);
      });

      it("keeps sprout, stamp and gate glyphs readable on the card", () => {
        const { cssVars } = packFor(id);
        for (const glyph of ["--journey-sprout", "--journey-stamp", "--journey-gate"]) {
          const ratio = contrastRatio(cssVars[glyph] ?? "", cssVars["--journey-card"] ?? "");
          assert.ok(ratio >= MIN_GRAPHIC_CONTRAST, `${glyph} ratio ${ratio.toFixed(2)}`);
        }
      });

      it("keeps sprout and gate glyphs readable on the journey fill", () => {
        const { cssVars } = packFor(id);
        for (const glyph of ["--journey-sprout", "--journey-gate"]) {
          const ratio = contrastRatio(cssVars[glyph] ?? "", cssVars["--journey-fill"] ?? "");
          assert.ok(ratio >= MIN_GRAPHIC_CONTRAST, `${glyph} ratio ${ratio.toFixed(2)}`);
        }
      });
    });
  }
});
