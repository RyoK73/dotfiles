---
name: herdr-start
description: Use to move the implementation of a reviewed spec Issue into its own herdr worktree workspace, where Claude Code starts with /work #N. Called by the work playbook issue-run, or directly with a spec Issue number. Works only inside herdr. Not for designing a feature (use work or grill-tdd) or for work in the current branch.
argument-hint: <spec Issue number>
---

# herdr-start

Create a git worktree and a herdr workspace for one spec Issue, and start Claude Code there. The `reviewed` label is the user's approval, so ask nothing.

`~/.claude/herdr/plant.sh` does the work. This skill names the branch and writes the brief.

State facts from the current code. The Issue was written at some past time and may differ from the code today.

## Pre-check

```bash
echo "$HERDR_PANE_ID"
```

If empty, tell the user "run this inside herdr" and stop.

## Steps

### Step 1: Read

1. Run `gh issue view <N> --comments`. Stop if the labels `spec` and `reviewed` are not both there.
2. Update: run `git pull --rebase origin main` before reading code.
   - On failure (uncommitted changes, etc.), tell the user the error as is and stop. Do not work around it with `--autostash`.
   - `create.sh` makes the worktree from the current branch (HEAD) and runs `git pull --rebase origin main` again just before. Uncommitted changes are not carried over.
3. Find the code areas the spec touches and `Read` them.

### Step 2: Branch name

Name the branch `issue-<N>-<slug>`. The slug is two to four English words from the title, joined with `-`. Example: `issue-12-show-usage-rate`.

### Step 3: Brief

`Write` a markdown file in the scratchpad. Before writing, re-read the code behind every fact you put in it. Use these four headings:

- Current state (from code): only facts you read, with file paths. Include the base branch name and whether there are uncommitted changes.
- Intent: the spec's goal and scope, plus constraints from the conversation.
- Differences: where the Issue or conversation disagrees with the current code. "None" if there are none.
- References: files and Issue numbers to read.

### Step 4: Run

```bash
~/.claude/herdr/plant.sh <branch> <brief-path> <issue-number>
```

Run it alone in its own Bash call. The script cleans up merged worktrees, runs `git pull --rebase origin main`, creates the worktree, pushes, saves the brief and starts Claude Code.

### Step 5: Report

Tell the user the worktree path, the workspace, and where the brief was saved.

When Claude Code starts in the new workspace for the first time, it may ask whether to trust the folder. Tell the user to choose `Yes, I trust this folder`.

## Notes

- If `plant.sh` fails, report the error as is. Do not work around it with `--force` or a manual `git worktree add`.
- Clean up with `~/.claude/herdr/cut.sh` (alias `hdc`). It does not close automatically after PR review.
