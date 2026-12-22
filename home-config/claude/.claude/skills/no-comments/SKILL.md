---
name: no-comments
description: Use to delete needless comments from a diff before review and to fix the code that relied on them. Not for writing comments or prose.
disable-model-invocation: true
---

# No comments

Have a `worker` delete the comments, so the author does not judge them.

Scope: the caller's files or diff. Default: comments added since `main`, including the working tree.

## Steps

1. Stage new files and save a snapshot with `git stash create`. If it prints nothing, use `HEAD`.
2. Spawn a `worker` with the brief below. Do not explain the comments to it.
3. Check the diff against the snapshot. Revert any change outside comments. Restore a deleted comment only when you can name the line in `rules/common/comment.md` that allows it.
4. For each `MUST KILL`, change the code so it reads without the comment. If the fix needs a design decision:
   - In an interactive session, ask the user.
   - As a delegate or in an unattended run, do not decide. Restore the comment and report the decision as open, with the options.
5. Verify per `prove-it-works`.

## Brief

Read `~/.claude/rules/common/comment.md`. Delete every comment in scope that it does not allow. Edit comments only. When in doubt, delete. Mark `MUST KILL` on each symbol that is unclear without its comment.

Report each deleted comment with `file:line`, and each `MUST KILL` with one line.

**Reply:** deleted count, restored comments with the reason, code fixes, open items.
