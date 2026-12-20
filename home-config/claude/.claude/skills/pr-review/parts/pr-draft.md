# PR draft

Write the title and body of a draft PR, get approval, then create it. Used by `pr-review` and by the `work` playbook `issue-run`.

## Format

- Write in **English**.
- Use the imperative and start with a verb ("Add", "Create", "Set up"). No noun-phrase lists.
- Be concise. One sentence each. Skip obvious changes that need no explanation.
- Each section is one to a few sentences plus bullets. No long paragraphs.
- Design Decisions / Notes holds only decisions that can be read from the implemented code, and points that affect future changes.
  - Write: what changed decisively from the earlier behavior or design, assumptions future changes must keep (coordinate system, stored content, spec limits), behavior that looks like a bug but is intended.
  - Do not write: rejected options and why (they do not appear in the code), or opinions like "this could be refactored" or "this could be done later".
  - From the intent interview, reflect only what meets the above. Do not write what came up in the interview but is not in the code.
- Review Focus keeps only the review findings a reviewer should still watch after merge. Do not write minor findings that were already resolved.
- List findings made into Issues under Known Issues / Out of Scope, with `#N`.
- If you were given a spec Issue number, end the body with `Closes #N`.

```markdown
## Summary

{1-2 sentences: what this PR does}

## Background / Motivation

{why the change is needed: the problem and context, briefly}

## Changes

{concrete bullets, optionally grouped by file}

- Add {target}: {summary}
- Create {target}: {summary}

## Design Decisions / Notes

{decisions readable from the code, and points that affect future changes. No rejected options}

- {what changed from before, or the assumption of this code and why}
- {a point future changes must keep}

## Review Focus

{only what the reviewer should watch, from the six axes}

- **{axis}**: {content}

## Known Issues / Out of Scope

{what was not done and why. List Issues with #N}

- #{N}: {summary of the finding}
```

## Create

Show the title and body, and create the PR after the user approves. In an `issue-run`, the spec Issue's `ready-for-ai` label is the approval.

```bash
gh pr create --title "{title}" --body-file {body file} --draft
```

- Always `--draft`. The user can publish it later.
- Use `$ARGUMENTS` as a hint for the title when it is given.
- The title is also imperative, in English, verb first. Example: "Add Supabase DB migration for sketches table".
- Never create a non-draft PR without the user's confirmation.

## Completion report

```
## PR draft done

- PR: #{number} {title}
- URL: {URL}
- State: Draft (change it to "Ready for Review" when ready)

Open points:
- {remaining issues, if any}
```
