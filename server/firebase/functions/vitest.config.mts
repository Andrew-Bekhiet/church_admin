import { defineConfig } from "vitest/config";

const FIVE_MINUTES_MS = 5 * 60_000;

export default defineConfig({
  test: {
    include: ["test/**/*.test.ts"],
    setupFiles: ["test/support/network.ts"],
    // Every file writes to the same Hasura, and some assert on whole tables.
    fileParallelism: false,
    // A first sync walks every row the earlier files left.
    testTimeout: FIVE_MINUTES_MS,
    hookTimeout: FIVE_MINUTES_MS,
    silent: "passed-only",
  },
});
