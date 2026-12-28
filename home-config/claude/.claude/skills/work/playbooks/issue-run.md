# Issue run

Implement a spec Issue and hand back a draft PR. The label `reviewed` is the user's approval for everything below, including the worktree, commits, a push of the Issue's branch and a draft PR. It does not cover creating Issues, pushing to shared branches, or merging.

## Before starting

1. Pick the specs.
   - With a number: `gh issue view <N> --comments`. Stop and say so if the label `reviewed` is missing.
   - Without a number: `gh issue list --state open --label spec --label reviewed --json number,title,body`.
2. Run `git branch --show-current`. If it matches `issue-<N>-*`, continue with step 3. Otherwise hand off and do not build here:
   - Skip a spec that already has a branch (`git branch -a --list '*issue-<N>-*'`) or a PR (`gh pr list --state all --json number,headRefName`), and a spec with an open Issue under "Depends on". Report each skip with its reason.
   - Follow `herdr-start` for each remaining spec.
   - Reply with the workspaces and the skips, then end.
3. Read the parent report for context. The Issue states intent. The code states facts. Compare them. If they disagree in a way that changes the spec, stop, comment on the Issue, and wait.
4. Split the spec's parts by risk. High-risk parts have test items. Low-risk parts do not.

## Build

**High-risk parts (three roles, with one check):**

1. Spawn a `worker` as the **test writer** (brief A below). It writes tests from the test items and confirms each fails because the code is not implemented.
2. Commit the tests (`git-commit auto`). This is the Red commit. Note its hash.
3. Spawn a `worker` as the **implementer** (brief B below).
4. Check the tests were not touched: `git diff <red-hash> -- <test paths>` must be empty. If not, stop and report. Do not accept the change.

**Low-risk parts:** one `worker` implements with no tests. Skip steps 1 to 4.

For a small `risk:low` spec you may do the work yourself without delegates.

## Review loop

Before the first review, follow `no-comments`, then commit with `git-commit auto`.

5. Spawn an `inspector` as the **reviewer** (brief C below).
   - Fix the items it marks "fix on branch": spawn the implementer again with those items.
   - Review again with a fresh inspector. Repeat until none remain.
   - Stop after 3 rounds and report what is left.
6. Sort the remaining findings.
   - Findings that belong in a separate Issue: list them as "Proposed Issues". Create no Issue.
   - Findings of class "needs judgment": follow the inspector's recommendation. Name each one in the report with the call you made, so the user can overrule.

## Hand back

7. Commit with `git-commit auto`. Then run `~/.claude/scripts/push-branch <branch>` alone in its own Bash call.
8. Write the PR body and open the draft PR as `~/.claude/skills/pr-review/parts/pr-draft.md` says, with `Closes #<N>` and the Proposed Issues under Known Issues. If every other sub-issue of the parent #A is closed (`gh issue view <A> --json subIssues`), add `Closes #<A>` too.
9. Comment on the spec Issue with the report. Depth by label:
   - `risk:high`: what changed, the key diff, the test file locations, the test output.
   - `risk:low`: what changed and the test or command output.

**Reply:** the PR URL, the report, the Proposed Issues, and anything you stopped on.

## Briefs

Every brief names the Issue number, the files to read, the allowed paths, and the report format (`PASS`, `ISSUES`, `BLOCKED` with evidence).

**A. Test writer.** Follow `tdd` in spec mode, steps 1 to 3 only. Allowed paths: test files only. Do not write production code.

**B. Implementer.** Read the Red commit. Follow `tdd` steps 4 and 5. Allowed paths: everything except test files. If a test looks wrong, do not edit it. Report `BLOCKED` with the reason.

**C. Reviewer.** Read `~/.claude/skills/pr-review/parts/review-diff.md` and follow it against `origin/main..HEAD`. The intent is the spec's Goal and Decisions. Read only. Do not ask the user and do not create Issues. Return the findings in that part's Output format, with the recommendation "fix on branch" or "Issue" on each.
