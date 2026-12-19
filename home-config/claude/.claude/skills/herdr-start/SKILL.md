---
name: herdr-start
description: Use to start a feature in its own herdr worktree workspace. Interview the user to decide what one branch covers, create the worktree and workspace, and start Claude Code there with /grill-tdd (or /work #N for a ready-for-ai spec Issue). Use for "この機能を別ブランチで進めたい" and "worktreeを切って壁打ちを始めて". Works only inside herdr. Not for work in the current branch.
argument-hint: [feature description or spec Issue number (optional)]
---

# herdr-start

Create a git worktree and a herdr workspace for one feature. The new workspace starts Claude Code, which reads the brief and begins `/grill-tdd`. `~/.claude/herdr/plant.sh` does the work. This skill only decides the scope, gets the branch name approved, and writes the brief.

State facts from the current code. An Issue is a definition made at some past time and may differ from the code today, so treat it as intent only.

## Pre-check

```bash
echo "$HERDR_PANE_ID"
```

If empty, tell the user "run this inside herdr" and stop.

## Steps

### Step 1: Scope

Read the current code first. Interview from what you read.

1. Update: run `git pull --rebase origin main` before reading code.
   - On failure (uncommitted changes, etc.), tell the user the error as is and stop. Do not work around it with `--autostash`.
   - `create.sh` makes the worktree from the current branch (HEAD) and runs `git pull --rebase origin main` again just before. Uncommitted changes are not carried over.
2. Read `$ARGUMENTS` and the conversation to understand the feature. If there is an Issue number, read it with `gh issue view`. Treat the Issue as intent.
3. Find the code areas the feature touches and `Read` them.

Then follow `interview`. Target: the scope of one branch (what it includes and what goes to another branch). Stop condition: the confirmed scope. Leave design details and test items to `grill-tdd`.

**Issue mode.** If the argument is an Issue number, check its labels. If it is a `spec` with `ready-for-ai`, skip the interview. The Issue is the spec. Still do items 1 and 3, compare the Issue with the code, and put every difference in the brief. Then do Steps 2 to 5, and pass the Issue number in Step 4 so the new workspace starts with `/work #<N>` instead of `/grill-tdd`. Any other Issue is only intent, so interview as above.

### Step 2: Branch name

Propose one branch name per feature and get the user's approval.

- Separate words with `-`. Example: `feat-create-feature`.
- Do not create the worktree before approval.

### Step 3: Brief

`Write` a description of the feature to a markdown file in the scratchpad. The new Claude Code starts from this file alone. Before writing, re-read the code behind every fact you put in it. Use these four headings:

- Current state (from code): only facts you read, with file paths. Include the base branch name and whether there are uncommitted changes.
- Intent: the feature description, decided policies and constraints, and the branch scope, from the Issue and the conversation.
- Differences: where the Issue or conversation disagrees with the current code. "None" if there are none.
- References: files and Issue numbers to read.

### Step 4: Run

```bash
~/.claude/herdr/plant.sh <branch> <brief-path>              # starts /grill-tdd
~/.claude/herdr/plant.sh <branch> <brief-path> <issue-number>   # Issue mode: starts /work #N
```

The script cleans up merged worktrees, runs `git pull --rebase origin main`, creates the worktree, pushes, saves the brief and starts Claude Code.

### Step 5: Report

Tell the user the worktree path, the workspace, and where the brief was saved.

When Claude Code starts in the new workspace for the first time, it asks whether to trust the folder. Tell the user to choose `Yes, I trust this folder`.

## Notes

- If `plant.sh` fails, report the error as is. Do not work around it with `--force` or a manual `git worktree add`.
- Clean up with `~/.claude/herdr/cut.sh` (alias `hdc`). It does not close automatically after PR review.
