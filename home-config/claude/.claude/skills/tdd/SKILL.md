---
name: tdd
description: Write the failing test first, confirm it fails for the right reason, implement, rerun. Bug mode derives the narrowest test from a bug. Spec mode turns the user's approved test items into tests. Use when the user asks for TDD or tests first, or when a bug has an obvious cheap test path. Skip when the test path is unclear, expensive, or not requested.
disable-model-invocation: true
---

# TDD

Make the intended behavior executable before changing production code. The goal is tests that fail before the change and pass after it.

## Modes

- **Bug mode.** Input: a bug. Derive the narrowest test that would have caught it.
- **Spec mode.** Input: test items the user approved (usually from a spec Issue). Turn each item into a test, one to one. Add none, drop none.

## Steps

1. **Choose the narrowest check.** Match the test kind already used for that code path. Do not build a new harness just to satisfy this workflow.
2. **Write the failing tests first.** They encode intended behavior, not the current implementation.
3. **Run them before implementing.** Confirm each fails for the intended reason: the bug in bug mode, "not implemented" in spec mode. If one passes or fails for another reason, stop. In bug mode fix the test. In spec mode report to the user.
4. **Implement.** Make the smallest production change that satisfies the intended behavior and keeps nearby contracts.
5. **Rerun** the new tests and the existing ones.

## When a test is impractical

Do not force one when it needs broad harness setup, brittle mocks, slow end-to-end infrastructure, production-only state, vague reproduction steps, or large unrelated fixture churn. Use the closest useful check instead: a targeted script, a reproduction command, a log assertion. Prefer no new test over a bad one. A bad test mostly tests mocks, encodes implementation details, or depends on timing.

## Guardrails

- Do not change tests to match a wrong implementation. Do not weaken assertions unless the expected behavior truly changed and the reason is clear.
- In spec mode the tests and items are fixed. If a test looks wrong, do not edit it. Report why and wait for the user.
- Keep each test focused on its item. Avoid unrelated fixture churn.
- If a bug is flaky, make the test deterministic and say which signal it locks down.

## Report

- The failing-before test and its failure.
- The passing-after run and nearby checks.
- If failing-before could not be shown, why, and the closest check used.
