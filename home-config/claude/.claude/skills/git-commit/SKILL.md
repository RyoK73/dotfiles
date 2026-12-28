---
name: git-commit
description: Use to commit. Draft an English commit message from the staged changes, following the `~/.gitmessage` template (Why and What kept separate), and commit after approval. If nothing is staged, pick the target from the conversation, or ask, then stage it. For changes with several purposes or types, propose splitting into several commits. Pass `wip` for a work-in-progress commit. Pass any other text as additional context, such as the reason for the change, what to include in the message, or how to split the commits. Pass `auto` as the first word to commit without approval, only from the work playbook issue-run. Pushing is out of scope.
argument-hint: [auto] [wip | context]
---

# git-commit

Read the staged changes, draft a commit message that follows `~/.gitmessage`, and commit after the user approves (`auto` skips the approval). Never push.

Staging: if something is staged, keep the user's staging as is. Do not run `git add`, `git reset` or `git apply --cached`. The one exception is a split the argument asks for (step 2). Only when nothing is staged does this skill choose the target and stage it (step 1).

## Argument

If the first word is `auto`, remove it, apply the rules below to the rest, and follow [Auto mode](#auto-mode).

If the whole argument is `wip`, this is a work-in-progress commit (step 3).

Any other argument is additional context from the user. It can hold the reason for the change, what the message must include, how to split the commits, or a mix of these. Apply each part where it belongs:

| Part of the context | Where it applies                                    |
| ------------------- | --------------------------------------------------- |
| Which changes       | The target, when nothing is staged (step 1)         |
| How to split        | Step 2. It wins over the split criteria there       |
| Reason              | `Why:` (step 3)                                     |
| Content to include  | `What:` or `Why:`, wherever `~/.gitmessage` puts it |

Keep the user's meaning and write it in English. Do not replace it with your own guess. If it conflicts with the diff, say so in the draft.

## Steps

### 1. Check the staged changes

```
git diff --cached
```

**If something is staged:**

- Commit only that.
- Do not base the message on unstaged or untracked changes, and do not stage them.

**If nothing is staged:**

Run `git status --short` and decide the target in this order.

1. **The argument or the conversation tells you:** use what the argument names, otherwise the changes made in the conversation (files created or edited).
2. **Neither tells you, or the target is unclear:** show the list of changes, ask which to commit, and wait for the answer.

Once decided, stage by path.

```
git add -- <path>...
```

- Do not use `git add -A`, `git add .` or `git add -u`. They pull in files outside the target.
- Do not include changes unrelated to the conversation (earlier uncommitted changes, for example).
- If one file mixes target and unrelated changes, ask the user whether to include the whole file or split it by hunk (step 5).
- Show the list of staged files together with the draft from step 3.
- If there are no changes at all, say "コミットする変更がありません" and stop.

### 2. Decide whether to split

Check whether the staged changes mix unrelated content. If they do, add a line to the step 3 draft: "無関係な変更が混ざっているようです". The user decides whether to split.

- Leave the changes the user staged as they are. To split them, the user restages and calls this skill again, or says how to split in the argument.
- When the argument says how to split, follow it, and restage within the staged files after approval (step 5). First run `git diff --name-only`. If a staged file also has unstaged changes, restaging by path would commit them, so ask the user before drafting.
- Unstage a file this skill staged with `git restore --staged -- <path>` when the user asks.

**Criteria for one commit or several, across several files**

Even when the purpose is connected, decide with these criteria. When they conflict, the lower number wins.

1. **Does each commit stand alone?**
   Make each commit a unit where build, types and tests pass.
   - Put a test in the same commit as the code it verifies.
   - Put generated files (a PNG, for example) in the same commit as their source (an SVG, for example).
   - Put the depended-on commit first.
   - Put documentation in a commit after the implementation. Do not commit documentation that describes an implementation as done before it exists.
2. **Unit of revert.**
   Split by "where would I want to revert from?". Put changes with side effects when reverted (`project_id`, migrations, environment variables) in their own commit.
3. **Reason (Why) and type.**
   If you can write two Whys, split. Do not combine different types (`feat` / `docs` / `chore`). One Why and one type: combine.

**One file with several purposes:**
Do not force a split. Ask the user. If they approve, split the file by hunk (step 5). Every other file is staged by path.

**When to propose a split:**

- The argument says how to split: build the split proposal as it says.
- The user prepared the staged changes and gave no split instruction: do not split. Only add a line to the step 3 draft: "分割したほうがよさそうです".
- Nothing was staged and this skill stages the target: build a split proposal with the criteria above.

### 3. Draft the message

`Read` `~/.gitmessage` and follow its format.

For a `wip` commit:

- Set the type to `wip`.
- In the body, list the tasks in progress as bullets (follow the type definitions in `~/.gitmessage`).

Otherwise, use the reason and the content from the argument. If the argument gives no reason, infer the Why from the diff and the conversation.

### 4. Show the draft and get approval

Show the draft and wait for the user's free-text reply.

- Approval ("OK", "ok", "はい", "LGTM", "お願いします", and so on): go to step 5. If the reply is not clearly approval, do not commit. Ask again.
- Anything else is a correction. Apply it, show the draft again, and repeat until approved.
- Instructions about the staging target ("drop this file") are corrections too. Adjust staging only for files this skill staged (or files under a split the argument asked for), then show the draft again.

**When splitting:**

Show, in execution order, each commit's file list and message draft as one list. For a file split by hunk, show which hunks go into each commit. Get one approval for the whole list. If the user corrects it, show the list again.

### 5. Commit

Pass the message on stdin with a heredoc. Do not open an editor.

```
git commit -F - <<'EOF'
<approved message>
EOF
```

After committing, report the result of `git log -1 --stat`.

**When splitting:**

In the approved order, repeat for each commit. Change staging only for files this skill staged, or for files under a split the argument asked for.

1. Empty the stage with `git reset -q`, then stage only that commit's files with `git add -- <path>...`. Stage a file split by hunk with its patch instead.
2. Commit with the heredoc above.

**When a file is split by hunk:**

Do not use `git add -p`. Stage each part with a patch.

1. Before the first `git reset`, save the staged changes: `git diff --cached --binary > <temp dir>/staged.patch`.
2. For each commit, `Write` a patch to the temp dir with the file header and only that commit's hunks. Take them from `staged.patch`, or from `git diff -- <path>` if the file is not staged.
3. Run `git apply --cached --recount --check <patch>`, then the same command without `--check`.
4. Compare `git diff --cached` with the approved hunks before committing.
5. If a patch fails or the diff does not match, stop and report. If the user staged the changes, offer to restore them with `git reset -q` and `git apply --cached <temp dir>/staged.patch`.

When all are done, report once with `git log -N --stat` (N is the number of commits), instead of per commit.
By default, do not check out each commit alone and run tests. State "各コミット単独の検証は未実施" in the report.

### 6. If the commit fails

If a pre-commit hook or similar fails, report the error. If the cause can be fixed automatically, such as formatting, propose the fix and get the user's approval.

- Restage after the fix. The user restages the changes the user staged. This skill restages its own changes with `git add -- <path>`, or with a rebuilt patch for a file split by hunk.
- Never use `--no-verify`.

### 7. Next flow

If the user replies "Go Next" or "次", return to step 1, re-read the next staged changes and run the flow again.

## Auto mode

Do not wait for the user. These rules win over the steps above.

| Situation                                              | What to do                                                                     |
| ------------------------------------------------------ | ------------------------------------------------------------------------------ |
| The target is unclear                                  | Stop and report to the caller                                                  |
| The changes have several purposes, within one file too | Split by the step 2 criteria. Split a file by hunk (step 5)                    |
| A patch fails or the diff does not match               | Stop and report                                                                |
| A pre-commit hook fails                                | Apply an automatic fix such as formatting and retry. Otherwise stop and report |

Skip step 4. Report the commits as in step 5.

## Notes

- Work in the directory you were called in. See `rules/common/git-workflow.md` for worktrees and branches.
