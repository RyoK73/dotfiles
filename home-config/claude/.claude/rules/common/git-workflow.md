---
title: "Where to work: main or a worktree"
---

Work in the directory and branch you are in. Create a worktree only when the user asks for one.

| Situation                                                            | What to do                                                                                                                      |
| -------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------- |
| The user gave no instruction about where to work                     | Work in the current directory and branch. On `main`, commit to `main`.                                                          |
| The user asks for a worktree, or calls `/herdr-start`                | Use `/herdr-start`. It runs `~/.claude/herdr/plant.sh`, the only path that creates a worktree.                                  |
| `/work #N` runs a spec Issue                                         | Work in the worktree that `/herdr-start` made for the Issue. On `main`, stop and tell the user to start with `/herdr-start #N`. |
| The change looks large (several files, or a separate review is wise) | Suggest `/herdr-start` in one line before you start. Do not act on the suggestion yourself.                                     |

- Do not create a plain branch. A branch always comes with a worktree.
- Do not call `EnterWorktree`, `git worktree add`, `git switch -c`, `git checkout -b`, `herdr worktree create`, or an Agent with `isolation: "worktree"`. The hook `hooks/deny-worktree-branch.sh` denies them. (Reason: the user decides the work place. A guess by the agent leaves stray worktrees and branches.)
- Clean up worktrees with `~/.claude/herdr/cut.sh`. Do not remove them by hand.
