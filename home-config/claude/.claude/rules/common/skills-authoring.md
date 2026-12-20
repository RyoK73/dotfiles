---
paths:
  - ".claude/skills/**"
  - "skills/**"
---

# Guide for agents editing this skill set

Its owner verifies work with tests and real command output. Do not widen that scope (screenshots, browser driving, formal verification) unless the owner asks.

## What each part is for

| Part      | Where                             | Role                                                         | Examples                                 |
| --------- | --------------------------------- | ------------------------------------------------------------ | ---------------------------------------- |
| Skill     | `skills/<name>/SKILL.md`          | How to do a kind of work (a building block)                  | tdd, prove-it-works, how                 |
| Playbook  | `skills/work/playbooks/<name>.md` | The order of steps for a kind of task                        | bug-fix, feature, investigation          |
| Principle | a few lines in CLAUDE.md          | A rule of judgment that always applies                       | prove it works                           |
| Part      | `skills/<skill>/parts/<name>.md`  | A piece of one skill's method that another skill also reads  | pr-review/parts/review-diff.md           |
| Agent     | `agents/<name>.md`                | A fixed delegate defined by its permissions, not by its task | worker (can edit), inspector (read only) |
| Brief     | inside a playbook                 | The job, allowed paths and report format for one delegation  | issue-run briefs A, B, C                 |

- Put "how to do it" in a skill, "in what order" in a playbook, and "where to stop and check" in a principle.
- Never write the same content in two places. To reuse another part, name it or point to its path.
- Playbooks and parts are not registered as skills. They cost nothing until read. `work` reads playbooks with `Read`. Other skills and briefs read parts by path. Promote a part to its own skill only when the user wants to call it directly.
- Agents differ only by permission. The task lives in the brief the orchestrator writes, as pstack does with worker.md plus a kickoff. Don't create one agent per task kind. Move a brief into its own file only when a second playbook reuses it.
- Shared text lives once. The interview method is in `interview`. The test-first loop is in `tdd`. The spec layout is in `create-issue/templates/spec.md`. The diff review method is in `pr-review/parts/review-diff.md`. The PR body is in `pr-review/parts/pr-draft.md`. How another skill calls `create-issue` is in `create-issue`. Point to them. Don't copy them.
- The rule "separate what you confirmed from what you inferred" is in CLAUDE.md. A skill keeps only its own consequence of it (for example pr-review: a guess is Low or below).

## File format

- A skill is exactly one level deep: `skills/<name>/SKILL.md`. Don't nest skills in skills. Group by name prefix instead. Supporting files (`playbooks/`, `templates/`, `parts/`) sit inside their skill's folder.
- Frontmatter must have `name` (same as the folder) and `description`.
- Start the `description` with when to use the skill. Also say when not to use it, to cut false triggers.
- Add `disable-model-invocation: true` to a skill the user only calls by `/name`.
- Keep each SKILL.md short, roughly 10 to 40 lines. Long files stop being read.
- Write steps as a numbered list. End with a **Reply:** line when the output has a fixed shape.

## Editing rules

- When in doubt, delete. Keep only prose that changes a decision.
- Tell the agent to do the thing and skip the reason. Explain only when the rule is confusing without one.
- Point at structural sources (types, READMEs, config) instead of restating them.
- Write skill text through `unslop`.
- A workflow you keep repeating that no skill captures is a candidate for a new skill. Propose it.

## How to change a skill

1. **Propose first.** Tell the user what happened, what you would change, and in which file. Wait for approval. A direct edit the user asked for can proceed.
2. **One intent per change.** Don't edit several skills at once.
3. **Don't edit a skill mid-task.** If a skill misfires, finish the task and fix the skill as a separate change.
4. **Test the change on the same task.** Run the same request before and after, then compare the outputs. Hiding which output is which makes the comparison fairer. Read the outputs yourself before accepting a verdict.
5. **Validate before you finish.** Run the checklist below.

## Validation checklist

- [ ] Frontmatter has `name` and `description`
- [ ] `name` matches the folder name
- [ ] Every referenced file (playbooks, etc.) exists
- [ ] Every referenced skill name exists
- [ ] The same content is not written anywhere else
- [ ] The part does not overlap another part's role
- [ ] No `unslop` patterns remain

## Don't

- Widen the verification scope without the owner asking.
- Add a skill that only restates what the model already does by default.
- Leave enforceable rules as prose. If a lint, test, or type can enforce it, hand it to `correct`.
- Grow the set for its own sake. A few lines in CLAUDE.md beat a new principle skill.

## How the set grows

- Add a skill or a check when the same correction happens twice. Not after one.
- At the end of a session, run `/reflect` to feed learnings back into skills. Run `/correct` to turn a repeated repo mistake into structure.
- Before adding anything, check whether an existing skill already covers it.
