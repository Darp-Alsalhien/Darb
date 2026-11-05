import assert from "node:assert/strict";
import { readFileSync } from "node:fs";
import { test } from "node:test";

type JsonObject = { readonly [key: string]: string | JsonObject };

const LOCALE_URLS = {
  en: new URL("../../../i18n/locales/app-en.json", import.meta.url),
  ar: new URL("../../../i18n/locales/app-ar.json", import.meta.url),
  de: new URL("../../../i18n/locales/app-de.json", import.meta.url),
} as const;

type Locale = keyof typeof LOCALE_URLS;

const REQUIRED_KEYS = [
  "boardTitle",
  "boardHint",
  "startLabel",
  "legend.fog",
  "legend.sprout",
  "legend.stamp",
  "legend.gate",
  "juzLabel",
  "juzAria",
  "state.fog",
  "state.progress",
  "state.gate",
  "youAreHere",
  "nextStop",
  "classmatesHere",
  "morePeers",
  "streetHint",
  "backToBoard",
  "breadcrumbAria",
  "pageLabel",
  "passportTitle",
  "passportSurahs",
  "halfA",
  "halfB",
  "halfRecorded",
  "halfPending",
  "halvesRecorded",
  "pageState.fog",
  "pageState.sprout",
  "pageState.stamped",
  "classmatesOnPage",
  "close",
  "filterLabel",
  "myCircle",
  "wholeMosque",
  "studentsHere",
  "showAll",
  "you",
  "notStarted",
  "levelLabel",
  "surahStartsHere",
  "studentDialog.title",
  "studentDialog.subtitle",
  "studentDialog.noCircles",
  "studentDialog.reached",
  "studentDialog.pagesComplete",
  "studentDialog.lastSession",
  "studentDialog.noSessions",
  "studentDialog.achievements",
  "studentDialog.noAchievements",
  "studentDialog.recent",
  "studentDialog.noRecent",
  "stylePanel.title",
  "stylePanel.description",
  "stylePanel.current",
];

function flattenLeaves(node: JsonObject, prefix = ""): Map<string, string> {
  const leaves = new Map<string, string>();
  for (const [key, value] of Object.entries(node)) {
    const path = prefix ? `${prefix}.${key}` : key;
    if (typeof value === "string") {
      leaves.set(path, value);
      continue;
    }
    for (const [leafPath, leafValue] of flattenLeaves(value, path)) {
      leaves.set(leafPath, leafValue);
    }
  }
  return leaves;
}

function loadJourneyLeaves(locale: Locale): Map<string, string> {
  const catalog = JSON.parse(readFileSync(LOCALE_URLS[locale], "utf8")) as {
    journey: JsonObject;
  };
  return flattenLeaves(catalog.journey);
}

const leavesByLocale: Record<Locale, Map<string, string>> = {
  en: loadJourneyLeaves("en"),
  ar: loadJourneyLeaves("ar"),
  de: loadJourneyLeaves("de"),
};

test("journey key paths are identical across en, ar and de", () => {
  const enPaths = [...leavesByLocale.en.keys()].sort();
  assert.deepEqual([...leavesByLocale.ar.keys()].sort(), enPaths);
  assert.deepEqual([...leavesByLocale.de.keys()].sort(), enPaths);
});

test("every required journey key exists in all locales", () => {
  for (const locale of Object.keys(leavesByLocale) as Locale[]) {
    for (const path of REQUIRED_KEYS) {
      assert.ok(
        leavesByLocale[locale].has(path),
        `${locale} is missing journey.${path}`,
      );
    }
  }
});

test("boardTitle and juzAria are translated, not copied from English", () => {
  for (const path of ["boardTitle", "juzAria"]) {
    const english = leavesByLocale.en.get(path);
    assert.notEqual(leavesByLocale.ar.get(path), english, `ar journey.${path}`);
    assert.notEqual(leavesByLocale.de.get(path), english, `de journey.${path}`);
  }
});
