---
name: pr-review
description: Review the current branch against origin/main before opening a PR. Interview the user about intent, review on six axes, split findings into "fix on the branch" and "Issue", check the fixes, then draft the PR. Continues from a previous report on the same branch. Use for "review before the PR" and "I want to open a PR". Implementation is out of scope.
argument-hint: [PR title hint (optional)]
---

# PR review

Read the change, interview the user about intent and design, report the findings, and draft a good PR. Ask choice questions with `AskUserQuestion`. Reports and Issues are in Japanese. The PR draft is in English. The review method is in `parts/review-diff.md`, the report layout in `parts/report-format.md`, and the PR body in `parts/pr-draft.md`. `Read` each part when its step comes.

## Steps

1. **Pre-check.** Follow `parts/review-diff.md` step 1.
2. **Check for a previous report.**
   ```bash
   dir="$(~/.claude/herdr/record-path.sh pr-reviews)"
   branch="$(git branch --show-current | tr '/' '-')"
   ls -t "$dir"/*_"${branch}".md 2>/dev/null
   ```
   - None: go to step 3.
   - Found: `Read` the newest. Ask "continue from the last review" or "review from the start".
   - **Continue:** the intent was settled last time, so skip step 4 and the confirmation in step 3.
     1. Check the unfixed `- [ ] fixed` findings as in step 9.
     2. Review only the commits after the saved time (taken from `YYYY-MM-DD_HHMM` in the file name), through steps 5 to 7.
     3. Leave findings already made into Issues alone. Carry only their numbers into Known Issues of step 10.
   - **From the start:** ignore the previous report.
3. **Understand the change.** Follow `parts/review-diff.md` steps 2 and 3. Show your reading and ask "is this reading right?" Wait for the answer.
4. **Interview.** Follow `interview`. Target: why each change was made, meaning its intent and its design decisions. Stop condition: you judge it deep enough and the user agrees to move on. If the user says "I don't know", offer your reading as a hypothesis.
5. **Review.** Follow `parts/review-diff.md` steps 4 to 8, with the interview answers as the intent. Never skip the six axes.
6. **Triage.** Show all findings in one table, before the report. The user answers once.

   | # | Finding | Class | Recommendation | Decision material |
   |---|---|---|---|---|
   | 1 | ... | Fatal | Fix on branch | ... |
   | 2 | ... | Needs judgment | Issue | ... |

   - Recommendation is always "fix on branch" or "Issue". Even for "needs judgment", do not leave it open.
   - Decision material names the step 8 criterion that applied, in one line.
   - The user replies only with the numbers to change (for example "2 on the branch"). No reply means accept. A Fatal finding can also be moved to "Issue".
7. **Issues.** Skip when no finding is marked "Issue".
   1. Check each such finding against the open Issues, by the judgment method in `create-issue` step 3: new, duplicate, add or update.
   2. Show one list: finding, judgment, target Issue number and title, reason. For "new", give the count and the titles. Get approval with `AskUserQuestion`. Offer a recommendation for unclear ones. The user replies only with the numbers to change.
   3. After approval, run `create-issue` once per finding, following its section "Called from another skill". A duplicate writes nothing.
   4. Record the Issue number for each finding.
   - One finding is one Issue. Findings with the same cause may share one Issue. Several findings that match one existing Issue are judged one by one, so the second and later are duplicates.
8. **Report.** Follow `parts/report-format.md`: print, save, open.
9. **Check the fixes.** Wait for the user to say the fixes are done. Check each "fix on branch" finding. Run any new finding through step 6 first. Then print and save the re-report as `parts/report-format.md` says.
10. **Draft the PR.** When no unfixed "fix on branch" finding remains, follow `parts/pr-draft.md`. Put the Issue numbers under Known Issues.

## Do not

- Create, comment on or edit an Issue without the user's confirmation.
- Create a new Issue before checking the existing ones.
- Give High to a finding that meets none of the fatal criteria.
- Skip step 4, except when continuing from a previous report.
- Skip the six axes.
- Ask several questions at once.
- Implement anything. Give feedback only.
- Create a non-draft PR without the user's confirmation.
