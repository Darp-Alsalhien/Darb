// Runs the T16 axe scan only (not part of the e2e suite).
export default {
  testDir: ".",
  testMatch: "t16-axe.spec.ts",
  outputDir: "/tmp/t16-axe-results",
  workers: 1,
  timeout: 300_000,
  reporter: "line",
  use: { baseURL: process.env.BASE_URL, trace: "off", screenshot: "off" },
  projects: [{ name: "chromium", use: { browserName: "chromium" } }],
};
