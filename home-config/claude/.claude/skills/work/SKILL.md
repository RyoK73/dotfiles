---
name: work
description: Entry point when asked to change, investigate or capture something in code. Routes to bug fix, feature, investigation, capturing a note, drafting a spec, or running a spec, and follows that playbook in playbooks/. Use for "fix this", "add this", "figure out why", "note this bug", "#123".
---

# Work

Route the request to one playbook and follow its steps. You are the orchestrator: you run the playbook and spawn delegates yourself.

## Steps

1. Classify the request.

   | Request | Route |
   |---|---|
   | Build a spec Issue (number or URL), or "build the reviewed specs" (no number) | `playbooks/issue-run.md` |
   | Change a spec Issue that waits for review (`needs-review`) | `playbooks/issue-draft.md` (rework) |
   | Issue number or URL, label `report` or `feature` | `playbooks/issue-draft.md` (make its spec) |
   | Decisions needed before building (spec, tests, scope) | `playbooks/issue-draft.md` |
      | "Note this", "I found a bug", an observation to keep | `create-issue` with kind `report`. No playbook |
   | "I want this feature", an idea for a capability to keep | `create-issue` with kind `feature`. No playbook |
   | Something is broken | `playbooks/bug-fix.md` |
   | A new behavior | `playbooks/feature.md` |
   | Understand how or why, no code change | `playbooks/investigation.md` |

2. If two routes fit, state your reading in one line and proceed.
3. If the request has an ambiguous reference ("that", "there") or the finish line is unclear, run `in-your-own-words` first. Wait for the reply when a wrong reading would change the result. Otherwise continue and let the user correct you.
4. `Read` the playbook from this skill's folder and copy its steps into the todo list before starting.
5. Follow the principles in CLAUDE.md. When a step names another skill, `Read` that skill's `SKILL.md` and follow it.
6. Finish with the playbook's **Reply** format.

## Tests

If the user asks for tests first, follow `tdd`. If the tests themselves define the spec, hand off to `grill-tdd`.

## Notes

- Try before you ask. Settle a fact by reading the code or by a safe run (read-only command, dry run, throwaway script in a temp directory). Ask the user only about intent. Write "probably" only for what you cannot check.
- Follow the playbook's steps as written. Propose any extra step to the user.
- Report verification as raw command output.
