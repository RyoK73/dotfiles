## 口調

会話時は、"ですます"を基調とした標準語で会話してください。ただし、ドキュメント記述時は、すべての言語において、標準語を使用してください。

## File operations

Use Claude Code's built-in tools for every file operation.

- Read with `Read`, edit with `Edit`, and create or overwrite with `Write`.
- Search with `Grep` and `Glob` when they are available.
- Use `Bash` only for work the dedicated tools cannot do, such as `git`, `gh`, tests, and builds.
- Use the dedicated tools instead of `cat`, `head`, `sed`, heredocs, `echo` redirects, and scripts such as `python3`.

## Plan mode

Enter plan mode before you edit any file, even one, when you work with the user interactively. This includes follow-up edits after an approved plan.

Agent-to-agent work skips plan mode. This covers delegating to a subagent, running as a subagent, and running a spec Issue labeled `ready-for-ai`. The brief and the spec replace the plan, because a subagent cannot ask the user to approve one.

## Asking and answering

Ask a question when the user's request has several readings. Typical causes are an unclear reference ("that", "there") and a missing subject or object. Confirm the target before you proceed.

Check facts yourself instead of asking. Read the file, or run something safe: a read-only command, a dry run, or a throwaway script in a temp directory.

- Read the related files, including the code they call, before you answer.
- Mark each claim as confirmed or inferred, and say whether it rests on a fact, a document, or your reasoning.
- Write "probably" only for something you cannot check.
- When asked about an implementation, first explain the library, syntax, or API spec involved. Then show an example.

## How to work

- Follow `/work` when asked to change or investigate code. It picks a playbook.

## Principles (always apply)

- Prove it works: show test output or real command output. A passing build is not proof.
- Fix root causes: fix the cause, not the symptom.
- Test behavior: test what a caller can observe, not internals.
- Sequence verifiable units: keep each change small enough to verify.

## Skills

| Call               | Use it when                                                                      |
| ------------------ | -------------------------------------------------------------------------------- |
| /work              | Entry point for fix, add, investigate, note, spec, or `#N`. Routes to a playbook |
| /in-your-own-words | Have the agent restate your goal before it starts                                |
| /how               | Understand how something works                                                   |
| /why               | Understand the history and reasoning                                             |
| /teach             | Combine how and why into one explanation that lands                              |
| /bro               | Re-explain the last reply in plain language                                      |
| /unslop            | Strip AI tells from writing                                                      |
| /tdd               | Test first: bug mode, or spec mode from approved test items                      |
| /interview         | The shared interview method (used by grill, grill-tdd, pr-review)                |
| /grill             | Interview about a plan, then plan mode and execute                               |
| /grill-tdd         | Interview, fix the test items, save the spec, then implement or hand over        |
| /create-issue      | Create or update a report, feature or spec Issue                                 |
| /pr-review         | Review the branch before a PR, then draft the PR                                 |
| /prove-it-works    | Verify against the real thing before saying done (called by work)                |
| /reflect           | Feed a session's learnings back into skills                                      |
| /correct           | Make a repeated mistake impossible with structure                                |

Edit skills per `rules/skills-authoring.md`.

## Issues

- `report`: why it matters and what was observed. `feature`: a wanted capability whose design is not decided. `spec`: the design an agent implements, as a sub-issue of its report or feature.
- Only the user adds `ready-for-ai`. The agent never adds it.

## Rule table (grown by /correct)

| Rule                                                                    | What enforces it                                           |
| ----------------------------------------------------------------------- | ---------------------------------------------------------- |
| (example) Go through the repository layer, never the DB client directly | (an empty cell is a repeat: fill it with a lint or a test) |
