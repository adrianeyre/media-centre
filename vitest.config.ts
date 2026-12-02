import { defineConfig } from "vitest/config";

// One run covers every package. The Remote's and the Player's tests run in a
// simulated browser, each configured beside it; the rest run in Node. The
// Playwright end-to-end tests in `e2e/` are run separately, by `pnpm test:e2e`.
//
// `pnpm test --coverage` measures every package's source with V8 and writes
// coverage/lcov.info, which CI sends to Codecov. CI runs the tests in shards
// (`--shard=1/4` and so on), each sending its own report; Codecov merges
// them into the commit's figure.
export default defineConfig({
  test: {
    coverage: {
      provider: "v8",
      // Matched within each project, so `src/` of every package.
      include: ["**/src/**/*.{ts,tsx}", "eslint-rules/**/*.ts"],
      exclude: ["**/*.test.{ts,tsx,js}", "**/*.d.ts", "**/testing/**", "**/fakes/**"],
      reporter: ["text-summary", "lcov"],
      reportsDirectory: "coverage",
      // A shard with a failing test still sends what it measured.
      reportOnFailure: true,
    },
    projects: [
      {
        test: { name: "node", include: ["packages/{hub,shared}/src/**/*.test.ts", "eslint-rules/**/*.test.ts"] },
      },
      "packages/remote",
      "packages/player",
    ],
  },
});
