# Report format

Used by `pr-review` to print, save and re-print the review report. Language: the report is in Japanese.

## Terminal report

Print this after the Issue step. For findings made into Issues, write the Issue number (`#N`). For findings handled by an existing Issue (duplicate, add, update), write that Issue's number and which handling it was.

```
## /pr-review: <title>

### Findings (<count>)

#### 1. `<file path>` (<count in this file>)

| Index | Severity | Axis | Place | Finding | Evidence | Fix |
| ----- | -------- | ---- | ----- | ------- | -------- | --- |
| 1-1 | 🔴 High | ... | ... | ... | confirmed (how) | ... |
| 1-2 | 🟡 Medium | ... | ... | ... | confirmed / guess | ... (Issue: #N) |

#### 2. `<file path>` (<count in this file>)

| ... |

### Verdict
**Ready to merge** ✅  <- when 0 findings are marked "fix on branch"
or
**Needs fixes** ❌ (fix on branch: N, Issue: M)  <- when 1 or more are marked "fix on branch"
```

- The verdict depends only on the number of findings marked "fix on branch". Findings made into Issues do not count.
- The verdict includes at least one good point of the change, with file or place.

### Listing rules by file

- Group findings under one heading per file, with the file's findings in one table.
- Order the files as in `git diff origin/main..HEAD --stat`.
- Within a file, order by severity: High, Medium, Low.
- A finding across several files goes in the table of its main file. Name the related files in the finding.
- Write "no findings" under the heading of a file with no findings, without a table.
- List excluded files (generated files, lock files) at the end: `Excluded: <file> (reason)`.

## Saved file

Save the same content as Markdown. The saved file does not use tables.

```bash
dir="$(~/.claude/herdr/record-path.sh pr-reviews)"
branch="$(git branch --show-current | tr '/' '-')"
file="$dir/$(date +%Y-%m-%d_%H%M)_${branch}.md"
```

- The folder is `<repo>.worktree/pr-reviews/`, outside the repository, so commits and `.gitignore` are unaffected. Reviews from every worktree land in one place.
- File name: `YYYY-MM-DD_HHMM_{branch}.md`. Each save makes a new file.
- After saving, print the absolute path as text (no `file://`).
- Then open it in a new pane with `herdr-edit <absolute path>`. Skip this outside herdr (`echo "$HERDR_PANE_ID"` is empty).

Layout:

- Under `#### <file path> (N)`, give each finding a heading `##### <severity emoji> <severity>: <summary>`.
- Under each heading, write these as bullets: axis, place, finding (a nested bullet per sentence), evidence (confirmed / guess), fix.
- For a finding marked "fix on branch": `- [ ] fixed` (`[x]` once fixed).
- For a finding made into an Issue, write `- Issue: #N` instead of the checkbox. For an existing Issue, add the handling in parentheses, for example `- Issue: #N (comment added to existing Issue)`.
- A file with no findings: the heading and "no findings" only.
- "Results" and "Verdict" are headed bullet lists. The verdict line includes the High / Medium / Low counts.

## Re-report

After the user reports fixes, check the "fix on branch" findings. Print and save a new report with only the unfixed and the new findings (new date and time, new file). Findings made into Issues are not checked, listed or saved again. The verdict uses the same rule: only unfixed "fix on branch" findings count.
