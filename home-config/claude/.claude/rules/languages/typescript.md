---
title: "TypeScript"
paths:
  - "**/*.ts"
  - "**/*.tsx"
---

## Types and data structures

- Return an expected failure as a `Result` union (`{ ok: true; value: T } | { ok: false; error: E }`). Throw only for an unexpected failure.
- Derive a type from its source with `Pick`, `Omit`, `ReturnType`, or `Awaited`. Do not redeclare the same shape.
- Declare a fixed list of values with `as const`, and derive its union type from the list.
