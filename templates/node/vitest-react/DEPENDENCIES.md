## Dependencies for node/vitest-react

Install the packages.

```bash
pnpm add -D vitest @vitejs/plugin-react jsdom vite-tsconfig-paths \
  @testing-library/dom @testing-library/jest-dom \
  @testing-library/react @testing-library/user-event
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
