import { configDefaults, defineConfig } from "vitest/config";

export default defineConfig({
  test: {
    environment: "node",
    globals: true, // To omit (it,expect,describe) import lines.
    setupFiles: "./src/setupTests.ts",
    env: {
      DEBUG_PRINT_LIMIT: "100",
    },
    reporters: ["verbose"],
    exclude: [...configDefaults.exclude, "**/*.remote.test.ts"], // Run them by `pnpm test:remote`.
  },
  resolve: { tsconfigPaths: true }, // To resolve a path(@) line.
});
