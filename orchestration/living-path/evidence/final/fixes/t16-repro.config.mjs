// Runs the T16 reproduction spec only (not part of the e2e suite).
export default {
  testDir: ".",
  testMatch: "t16-repro.spec.ts",
  outputDir: "/tmp/t16-repro-results",
  workers: 1,
  timeout: 180_000,
  reporter: "line",
  use: { baseURL: process.env.BASE_URL, trace: "off", screenshot: "off" },
  projects: [{ name: "chromium", use: { browserName: "chromium" } }],
};
