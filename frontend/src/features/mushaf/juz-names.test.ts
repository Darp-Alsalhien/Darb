import { describe, expect, it } from "vitest";

import { getFormalJuzLabel } from "./juz-names.ts";

describe("getFormalJuzLabel", () => {
  it("returns formal English", () => {
    expect(getFormalJuzLabel(1, "en")).toBe("Juz 1");
    expect(getFormalJuzLabel(30, "en")).toBe("Juz 30");
  });
  it("returns formal Arabic with Eastern digits", () => {
    expect(getFormalJuzLabel(1, "ar")).toBe("الجزء ١");
    expect(getFormalJuzLabel(10, "ar")).toBe("الجزء ١٠");
  });
  it("returns formal German", () => {
    expect(getFormalJuzLabel(1, "de")).toBe("Dschuz 1");
  });
});
