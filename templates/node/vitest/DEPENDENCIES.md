## Dependencies for node/vitest

Install the packages.

```bash
pnpm add -D vitest vite-tsconfig-paths
```

Add `vitest/globals` to `types` in `tsconfig.json`.

```json
{
  "compilerOptions": {
    "types": ["vitest/globals"]
  }
}
```

Add the scripts to `package.json`.

```json
{
  "scripts": {
    "test": "vitest",
    "test:remote": "vitest run --config vitest.remote.config.mts"
  }
}
```
