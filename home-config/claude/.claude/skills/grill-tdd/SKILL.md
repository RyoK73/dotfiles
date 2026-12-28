---
name: grill-tdd
description: Before building a feature, interview the user about the design, then fix the test items (the spec) for the high-risk parts together. Save the result as a spec record, then implement test-first or hand over. Use for "decide the spec before implementing" and "fix the test items". Use grill when no test items or record are needed.
argument-hint: [feature, or path to a brief]
---

# Grill with tests

## 1. Design

Follow `interview`. Target: the design of the feature and its file layout. Stop condition: a confirmed summary with the high/low risk list.

## 2. Test items

For the high-risk parts only. The test items are a spec the user decides. Do not fill them in by guessing.

- Write the items as a table of input or condition and expected result. Hold the test code for later.
- Include normal cases, boundaries, and error cases.
- Present the whole list at once for review. This is the one exception to "one question at a time".
- Ask when an expected result is unclear.
- The approved list is the confirmed spec.
- Low-risk parts get no test items. Say so at the end of the list.

## 3. Save the record

Fill `~/.claude/skills/create-issue/templates/spec.md` with the decisions and the approved test items.

- Working from an Issue (or the user wants one): create the spec Issue with `create-issue` (kind: spec), labeled `needs-review`. Do not add `reviewed`. Only the user adds it.
- Otherwise: save it as a local file under `$(~/.claude/herdr/record-path.sh grill-me)` named `YYYY-MM-DD-<slug>.md`, and show the absolute path.

## 4. Choose how to implement

Ask the user:

- Claude implements now: plan mode, then follow `tdd` in spec mode with the approved items.
- The user implements.
- Stop here. The spec Issue waits for `reviewed` and a later `/work #N`.
