import { defineConfig } from "@playwright/test";

export default defineConfig({
  testDir: ".",
  testMatch: "library-api.spec.ts",
  use: {
    baseURL: process.env.API_BASE_URL || "http://localhost:8080",
  },
});
