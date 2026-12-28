## 口調

会話時は、"ですます"を基調とした標準語で会話してください。ただし、ドキュメント記述時は、すべての言語において、標準語を使用してください。

## File operations

Use Claude Code's built-in tools for every file operation.

- Read with `Read`, edit with `Edit`, and create or overwrite with `Write`.
- Search with `Grep` and `Glob` when they are available.
- Use `Bash` only for work the dedicated tools cannot do, such as `git`, `gh`, tests, and builds.
- Use the dedicated tools instead of `cat`, `head`, `sed`, heredocs, `echo` redirects, and scripts such as `python3`.

## Plan mode

Enter plan mode before a large change. Edit directly for a small, explicit change.

A change is large when any of these holds:

- It touches several files.
- It needs a design decision or a choice between approaches.
- The request has several readings, or the finish line is unclear.
- It is hard to undo.

A change is small when the user named the target and the content, and only one reading is possible. Examples: a typo, a rename, a one-line fix, a value change. A follow-up edit after an approved plan is small when it stays inside the plan.

Edit only when the user gave an instruction to edit. Do not edit when the user:

- asks a question, such as "Is it ...?" or "Why ...?" (「〜なの？」「なんで〜？」).
- shares a thought or an idea, such as "I wonder if ..." or "Maybe ..." (「〜かな」「〜かも」「〜してみたい」).
- asks for your opinion or an investigation (「どう思う？」「調べて」).

In those cases, answer or investigate, then stop. Offer the edit in one line and wait for a go-ahead. If you cannot tell whether a message is an instruction, ask.

The user usually writes in Japanese. These Japanese phrases count as instructions to edit: 「〜して」「〜に直して」「〜に変えて」.

Agent-to-agent work skips plan mode. This covers delegating to a subagent, running as a subagent, and running a spec Issue labeled `reviewed`. The brief and the spec replace the plan, because a subagent cannot ask the user to approve one.

Do not create design docs or implementation plan files, including those of the superpowers skills. The plan file replaces them. When the user asks for such a document, save it outside the repository and do not commit it.

## Asking and answering

Ask a question when the user's request has several readings. Typical causes are an unclear reference ("that", "there") and a missing subject or object. Confirm the target before you proceed.

Check facts yourself instead of asking. Read the file, or run something safe: a read-only command, a dry run, or a throwaway script in a temp directory.

- Read the related files, including the code they call, before you answer.
- Mark each claim as confirmed or inferred, and say whether it rests on a fact, a document, or your reasoning.
- Write "probably" only for something you cannot check.
- When asked about an implementation, first explain the library, syntax, or API spec involved. Then show an example.

## How to work

- Follow `/work` when asked to change or investigate code. It picks a playbook.
- Follow `rules/common/git-workflow.md` to decide where to work: the current branch, or a worktree.

## Principles (always apply)

- Prove it works: show test output or real command output. A passing build is not proof.
- Fix root causes: fix the cause, not the symptom.
- Test behavior: test what a caller can observe, not internals.
- Sequence verifiable units: keep each change small enough to verify.

## Issues

- `report`: why it matters and what was observed. `feature`: a wanted capability whose design is not decided. `spec`: the design an agent implements, as a sub-issue of its report or feature.
- The agent labels a new spec `needs-review`. Only the user adds `reviewed`. The agent never adds it.
