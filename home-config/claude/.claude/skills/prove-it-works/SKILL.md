---
name: prove-it-works
description: Apply after completing a task, before declaring done. Verify against the real artifact (run the tests, run the real command, read the actual value, inspect the diff), not a proxy, a self-report, or "it compiles."
---

# Prove it works

Verify every output by checking the real thing directly: run the feature, read the actual value, inspect the diff. Proxies (file mtimes, self-reports, cached output, "it compiles") do not count. When a check fails, suspect the observation method before the system.

## Verification ladder (go as far as you can, in order)

1. Run the existing tests and paste the result (counts and any failures).
2. For a bug, show the failing test or repro command before the fix and the passing result after it.
3. Run the changed function or command for real and show its output.
4. State as "not verified" anything these steps cannot check, for example how a screen looks.

## Reporting

- Show the command you ran and its output, verbatim.
- Separate what you verified from what you did not. Label every unchecked item as unchecked.
- Script a check you will repeat, so a rerun is one command.
